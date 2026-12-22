import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../services/config_service.dart';
import '../widgets/glass_toast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../services/evidence_upload_service.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  final bool isMandatory;
  const ProfileScreen({super.key, this.isMandatory = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _docController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _medicalNotesController = TextEditingController();

  bool _useBiometrics = false;

  String _selectedBloodType = 'No especificado';
  bool _sendMedicalInfo = false;
  String? _imagePath;
  final _picker = ImagePicker();
  final _storage = StorageService();
  final _auth = AuthService();
  List<Map<String, dynamic>> _evidenceFiles = [];
  bool _evidenceLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadEvidenceFiles();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _docController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _medicalNotesController.dispose();
    super.dispose();
  }

  void _loadProfile() {
    final profileJson = _storage.userProfile;
    if (profileJson != null) {
      try {
        final data = jsonDecode(profileJson);
        setState(() {
          _nameController.text = data['fullName'] ?? '';
          _docController.text = data['dni'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _medicalNotesController.text = data['medicalNotes'] ?? '';
          // Los consentimientos históricos sin versión se consideran no otorgados.
          _sendMedicalInfo = data['shareMedicalConsentVersion'] == 1 && data['shareMedical'] == true;
          _selectedBloodType = _sendMedicalInfo
              ? (data['bloodType'] ?? 'No especificado')
              : 'No especificado';
          _imagePath = data['imagePath'];
        });
      } catch (e) {
        print('Error loading profile: $e');
      }
    } else {
      // Valores por defecto si no hay nada guardado
      // No precargar identidades ficticias: el ciudadano completa sus propios datos.
      _nameController.clear();
      _docController.clear();
      _phoneController.clear();
      _medicalNotesController.clear();
    }

    // Cargar email desde Firebase Auth
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _emailController.text = user.email ?? '';
      });
    }

    setState(() {
      _useBiometrics = _storage.useBiometrics;
    });
  }

  void _loadEvidenceFiles() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final files = _storage.evidenceFiles.where((item) => uid != null && item['userUid'] == uid).toList().reversed.toList();
    if (mounted) setState(() => _evidenceFiles = files);
  }

  Future<void> _sendEvidence(Map<String, dynamic> evidence) async {
    setState(() => _evidenceLoading = true);
    await EvidenceUploadService.askAndUpload(context, evidence);
    _loadEvidenceFiles();
    if (mounted) setState(() => _evidenceLoading = false);
  }

  String _evidenceStatusLabel(Map<String, dynamic> item) {
    switch (item['status']) {
      case 'uploaded': return 'Enviada al centro de monitoreo';
      case 'upload_failed': return 'No enviada · conservada en el teléfono';
      case 'interrupted': return 'Grabación interrumpida · archivo local';
      default: return item['uploadConsent'] == 'declined' ? 'Solo en este teléfono' : 'Guardada localmente · pendiente de decisión';
    }
  }

  Widget _buildEvidenceSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionHeader('MIS EVIDENCIAS DE EMERGENCIA', Icons.perm_camera_mic_outlined),
      if (_evidenceLoading) const Padding(padding:EdgeInsets.all(8),child:LinearProgressIndicator()),
      if (_evidenceFiles.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical:12), child: Text('Todavía no hay evidencias guardadas en este perfil.', style: TextStyle(color:Colors.white.withOpacity(.55),fontSize:12))),
      ..._evidenceFiles.map((item) {
        final mode = item['mode']?.toString() ?? 'evidencia';
        final size = ((item['sizeBytes'] as num?)?.toDouble() ?? 0) / (1024 * 1024);
        final canSend = item['uploadConsent'] == 'ask' || item['uploadConsent'] == 'declined' || item['status'] == 'upload_failed';
        return Container(
          margin: const EdgeInsets.only(bottom:10), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color:Colors.white.withOpacity(.04),borderRadius:BorderRadius.circular(14),border:Border.all(color:Colors.white12)),
          child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Icon(mode=='audio'?Icons.mic:Icons.videocam,color:AppTheme.cyan400),const SizedBox(width:8),Expanded(child:Text(mode.toUpperCase(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))),Text('${size.toStringAsFixed(1)} MB',style:const TextStyle(color:Colors.white60,fontSize:11))]),
            const SizedBox(height:6),
            Text('Emergencia: ${item['emergencyId'] ?? 'No identificada'}',style:const TextStyle(color:Colors.white70,fontSize:11)),
            Text('Inicio: ${item['startedAt'] ?? 'Sin fecha'}',style:const TextStyle(color:Colors.white54,fontSize:10)),
            Text(_evidenceStatusLabel(item),style:TextStyle(color:item['status']=='uploaded'?Colors.greenAccent:Colors.orangeAccent,fontSize:11)),
            if(canSend) Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:_evidenceLoading?null:()=>_sendEvidence(item),icon:const Icon(Icons.cloud_upload_outlined),label:Text(item['status']=='upload_failed'?'Reintentar envío':'Decidir envío'))),
          ]),
        );
      }),
    ]);
  }

  Future<void> _saveProfile() async {
    final data = {
      'fullName': _nameController.text,
      'dni': _docController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'bloodType': _selectedBloodType,
      'medicalNotes': _medicalNotesController.text.trim(),
      'shareMedical': _sendMedicalInfo,
      'shareMedicalConsentVersion': 1,
      'shareMedicalConsentAt': DateTime.now().toUtc().toIso8601String(),
      'imagePath': _imagePath,
    };

    // Activar el desbloqueo biométrico solo si existe una sesión Firebase
    // y el titular confirma ahora la biometría del dispositivo. Nunca se
    // almacenan CI ni contraseñas para este fin.
    if (_useBiometrics) {
      if (FirebaseAuth.instance.currentUser == null) {
        await _storage.setUseBiometrics(false);
        if (mounted) {
          setState(() => _useBiometrics = false);
          GlassToast.show(context, 'Inicia sesión antes de activar la biometría');
        }
        return;
      }
      final confirmed = await _auth.authenticateBiometric();
      if (!confirmed) {
        await _storage.setUseBiometrics(false);
        if (mounted) {
          setState(() => _useBiometrics = false);
          GlassToast.show(context, 'No se pudo confirmar la biometría');
        }
        return;
      }
      await _storage.setUseBiometrics(true);
    } else {
      await _storage.clearBiometricCredentials();
    }

    await _storage.saveUserProfile(jsonEncode(data));

    // Sincronizar con Firestore con MERGE para no borrar campos como 'uid' o 'contacts'
    if (ConfigService().firebaseEnabled) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final firestoreData = Map<String, dynamic>.from(data);
          if (!_sendMedicalInfo) {
            // Retirar del perfil remoto los datos médicos si el usuario
            // desactiva el permiso de almacenamiento/sincronización.
            firestoreData['bloodType'] = FieldValue.delete();
            firestoreData['medicalNotes'] = FieldValue.delete();
          }
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set(firestoreData, SetOptions(merge: true));
        }
      } catch (e) {
        print("Error syncing to Firestore: $e");
      }
    } else {
      print("🤝 [MODO OFFLINE] Omitiendo sincronización de perfil con Firestore");
    }

    if (mounted) {
      GlassToast.show(
        context,
        'Perfil actualizado correctamente',
        color: Colors.green,
        icon: Icons.person_pin_rounded,
      );

      if (widget.isMandatory) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // En cualquier caso, volver a Home tras actualizar
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isMandatory,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'MI PERFIL DIGITAL',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: CommandCenterBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.isMandatory) _buildOnboardingMessage(),
              _buildAvatarSection(),
              const SizedBox(height: 32),
              _buildSectionHeader('INFORMACIÓN PERSONAL', Icons.person_outline),
              _buildGlassInput('Nombre Completo', _nameController),
              _buildGlassInput('Documento de Identidad', _docController, enabled: false),
              _buildGlassInput('Correo Electrónico', _emailController, enabled: false),
              _buildGlassInput('Teléfono de Contacto', _phoneController),
              const SizedBox(height: 32),
              _buildSectionHeader(
                'PERFIL MÉDICO',
                Icons.medical_services_outlined,
              ),
              _buildBloodTypeSelector(),
              _buildGlassInput(
                'Alergias / Condiciones (si corresponde)',
                _medicalNotesController,
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              _buildPrivacyToggle(
                'Guardar datos médicos en el perfil (Opcional)',
                'Si lo activás, se sincronizan con tu perfil privado; no se envían al centro en esta versión.',
                _sendMedicalInfo,
                (v) => setState(() => _sendMedicalInfo = v),
              ),
              _buildPrivacyToggle(
                'Usar Acceso Biométrico',
                'Permite ingresar con tu huella digital',
                _useBiometrics,
                (v) => setState(() => _useBiometrics = v),
              ),
              const SizedBox(height: 28),
              _buildEvidenceSection(),
              const SizedBox(height: 40),
              _buildSaveButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blue600.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.cyan400.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppTheme.cyan400,
            size: 32,
          ),
          const SizedBox(height: 12),
          const Text(
            '¡BIENVENIDO AL SISTEMA!',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Completá tus datos reales. La alerta SOS comparte una identidad mínima para identificar el incidente. Los datos médicos permanecen separados y no se envían al centro en esta versión.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.blue600, AppTheme.cyan400],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.slate900,
                    backgroundImage: _imagePath != null
                        ? FileImage(File(_imagePath!))
                        : null,
                    child: _imagePath == null
                        ? const Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.cyan400,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'MI IDENTIDAD DIGITAL',
            style: TextStyle(
              color: AppTheme.cyan400,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.cyan400.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.cyan400, size: 16),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassInput(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(enabled ? 0.05 : 0.02),
            Colors.white.withOpacity(enabled ? 0.02 : 0.01),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(enabled ? 0.1 : 0.05),
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        enabled: enabled,
        style: TextStyle(
          color: Colors.white.withOpacity(enabled ? 1.0 : 0.4),
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.white.withOpacity(enabled ? 0.3 : 0.15),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.all(20),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildBloodTypeSelector() {
    final types = ['No especificado', 'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'TIPO DE SANGRE',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: types.length,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              final isSelected = _selectedBloodType == types[index];
              return GestureDetector(
                onTap: () => setState(() => _selectedBloodType = types[index]),
                child: Container(
                  width: types[index] == 'No especificado' ? 126 : 60,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.blue600.withOpacity(0.3)
                        : Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.cyan400
                          : Colors.white.withOpacity(0.05),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      types[index],
                      style: TextStyle(
                        color: isSelected ? AppTheme.cyan400 : Colors.white30,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPrivacyToggle(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.cyan400,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppTheme.blue600, AppTheme.blue600],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.blue600.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _saveProfile,
        child: Text(
          widget.isMandatory ? 'FINALIZAR Y CONTINUAR' : 'ACTUALIZAR PERFIL',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
