import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _ciController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  bool _isLoading = false;
  bool _isSearchingCi = false;
  bool _isCitizenFound = false;
  bool _obscurePass = true;
  final _auth = AuthService();

  @override
  void dispose() {
    _ciController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _lookupCI() async {
    final ci = _ciController.text.trim();
    if (ci.isEmpty) return;

    setState(() {
      _isSearchingCi = true;
      _isCitizenFound = false;
    });

    try {
      final data = await _auth.lookupCitizen(ci);
      if (data != null && mounted) {
        setState(() {
          _nameController.text = data['fullName'] ?? '';
          _isCitizenFound = true;
        });
        GlassToast.show(
          context,
          "Datos encontrados con éxito",
          icon: Icons.person_search_rounded,
          color: AppTheme.blue600,
        );
      } else if (mounted) {
        GlassToast.show(
          context,
          "No se encontraron datos. Ingrese manualmente.",
          icon: Icons.person_off_rounded,
          color: Colors.orange,
        );
      }
    } catch (e) {
      if (mounted) {
        GlassToast.show(
          context,
          "Error al consultar CI",
          icon: Icons.error_outline,
          color: AppTheme.red600,
        );
      }
    } finally {
      if (mounted) setState(() => _isSearchingCi = false);
    }
  }

  Future<void> _pickContact() async {
    try {
      if (await Permission.contacts.request().isGranted) {
        final contactId = await FlutterContacts.native.showPicker();
        if (contactId != null) {
          final contact = await FlutterContacts.get(
            contactId,
            properties: ContactProperties.allProperties,
          );
          if (contact != null) {
            setState(() {
              _emergencyNameController.text = contact.displayName ?? '';
              _emergencyPhoneController.text = contact.phones.isNotEmpty
                  ? contact.phones.first.number
                  : '';
            });
            if (mounted) {
              GlassToast.show(
                context,
                "Contacto seleccionado",
                icon: Icons.person_add_alt_1_rounded,
              );
            }
          }
        }
      } else {
        if (mounted) {
          GlassToast.show(
            context,
            "Permiso de contactos denegado",
            color: AppTheme.red600,
            icon: Icons.contact_page_outlined,
          );
        }
      }
    } catch (e) {
      debugPrint("Error picking contact: $e");
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _auth.register(
        ci: _ciController.text,
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        emergencyName: _emergencyNameController.text,
        emergencyPhone: _emergencyPhoneController.text,
        password: _passController.text,
      );

      if (mounted) {
        GlassToast.show(
          context,
          "¡Registro exitoso!",
          color: Colors.green,
          icon: Icons.check_circle_outline,
        );
        // Usamos una pequeña pausa para asegurar que el toast se vea y la persistencia se asiente
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/home', (route) => false);
          }
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String errorMessage = "Error al registrar";
        if (e.code == 'email-already-in-use') {
          errorMessage = "El correo ya está en uso";
        } else if (e.code == 'weak-password')
          errorMessage = "La contraseña es muy débil";
        else if (e.code == 'invalid-email')
          errorMessage = "El correo no es válido";
        else if (e.code == 'configuration-not-found')
          errorMessage = "Error interno: Configuración de Firebase incompleta";

        GlassToast.show(
          context,
          "$errorMessage (${e.code})",
          color: AppTheme.red600,
          icon: Icons.error_outline,
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = "Error inesperado: ${e.toString()}";
        if (e == 'dni-already-in-use') {
          errorMessage = "Esta Cédula ya se encuentra registrada";
        }

        GlassToast.show(
          context,
          errorMessage,
          color: AppTheme.red600,
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommandCenterBackground(
        isAnimated: false,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Cabecera
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const Text(
                          'REGISTRO DE CIUDADANO',
                          style: TextStyle(
                            color: AppTheme.cyan400,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Datos Personales
                    _buildSectionTitle("INFORMACIÓN PERSONAL"),
                    _buildInput(
                      "Cédula de Identidad",
                      _ciController,
                      Icons.badge_outlined,
                      (v) => v!.isEmpty ? "Campo requerido" : null,
                      suffix: _isSearchingCi
                          ? Container(
                              width: 20,
                              height: 20,
                              padding: const EdgeInsets.all(12),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.cyan400,
                              ),
                            )
                          : IconButton(
                              icon: Icon(
                                _isCitizenFound
                                    ? Icons.check_circle_rounded
                                    : Icons.search_rounded,
                                color: _isCitizenFound
                                    ? Colors.green
                                    : AppTheme.cyan400,
                              ),
                              onPressed: _lookupCI,
                            ),
                    ),
                    _buildInput(
                      "Nombre Completo",
                      _nameController,
                      Icons.person_outline,
                      (v) => v!.isEmpty ? "Campo requerido" : null,
                      readOnly: _isCitizenFound,
                    ),
                    _buildInput(
                      "Correo Electrónico",
                      _emailController,
                      Icons.email_outlined,
                      (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "El correo es obligatorio";
                        }
                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );
                        if (!emailRegex.hasMatch(v)) {
                          return "Formato de correo inválido";
                        }
                        return null;
                      },
                      keyboard: TextInputType.emailAddress,
                    ),
                    _buildInput(
                      "Teléfono",
                      _phoneController,
                      Icons.phone_android_outlined,
                      (v) => v!.isEmpty ? "Campo requerido" : null,
                      keyboard: TextInputType.phone,
                    ),

                    const SizedBox(height: 24),

                    // Contacto de Emergencia
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle("CONTACTO DE EMERGENCIA"),
                        TextButton.icon(
                          onPressed: _pickContact,
                          icon: const Icon(
                            Icons.import_contacts_rounded,
                            size: 16,
                            color: AppTheme.blue400,
                          ),
                          label: const Text(
                            "IMPORTAR",
                            style: TextStyle(
                              color: AppTheme.blue400,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _buildInput(
                      "Nombre de Contacto",
                      _emergencyNameController,
                      Icons.contact_emergency_outlined,
                      (v) => v!.isEmpty ? "Campo requerido" : null,
                    ),
                    _buildInput(
                      "Teléfono de Contacto",
                      _emergencyPhoneController,
                      Icons.phone_callback_rounded,
                      (v) => v!.isEmpty ? "Campo requerido" : null,
                      keyboard: TextInputType.phone,
                    ),

                    const SizedBox(height: 24),

                    // Seguridad
                    _buildSectionTitle("SEGURIDAD"),
                    _buildInput(
                      "Contraseña",
                      _passController,
                      Icons.lock_outline,
                      (v) =>
                          (v?.length ?? 0) < 6 ? "Mínimo 6 caracteres" : null,
                      obscure: _obscurePass,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: Colors.white30,
                          size: 18,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                    _buildInput(
                      "Confirmar Contraseña",
                      _confirmPassController,
                      Icons.lock_reset_rounded,
                      (v) => v != _passController.text
                          ? "Las contraseñas no coinciden"
                          : null,
                      obscure: _obscurePass,
                    ),

                    const SizedBox(height: 48),

                    // Botón Registro
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.blue600,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: AppTheme.blue600.withValues(alpha: 0.4),
                        ),
                        onPressed: _isLoading ? null : _handleRegister,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'REGISTRARSE AHORA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 12),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildInput(
    String hint,
    TextEditingController controller,
    IconData icon,
    String? Function(String?)? validator, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
    Widget? suffix,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        validator: validator,
        readOnly: readOnly,
        style: TextStyle(
          color: readOnly ? Colors.white60 : Colors.white,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.2),
            fontSize: 14,
          ),
          prefixIcon: Icon(icon, color: AppTheme.cyan400, size: 20),
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.cyan400, width: 1),
          ),
          errorStyle: const TextStyle(color: AppTheme.red600, fontSize: 11),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }
}
