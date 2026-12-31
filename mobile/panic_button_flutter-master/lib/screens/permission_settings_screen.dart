import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../theme.dart';
import '../services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui';
import '../services/config_service.dart';

class PermissionSettingsScreen extends StatefulWidget {
  const PermissionSettingsScreen({super.key});

  @override
  State<PermissionSettingsScreen> createState() => _PermissionSettingsScreenState();
}

class _PermissionSettingsScreenState extends State<PermissionSettingsScreen> 
    with WidgetsBindingObserver {
  final _permissionService = PermissionService();
  final _config = ConfigService();
  
  Map<String, PermissionStatus> _statuses = {};
  bool _batteryOk = false;
  bool _gpsEnabled = false;
  bool _accessibilityEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadStatuses();
    }
  }


  Future<void> _loadStatuses() async {
    setState(() => _isLoading = true);
    final s = await _permissionService.checkAllPermissions();
    final b = await _permissionService.isBatteryOptimizationIgnored();
    final g = await _permissionService.isLocationServiceEnabled();
    final a = await _permissionService.isAccessibilityServiceEnabled();
    
    if (mounted) {
      setState(() {
        _statuses = s;
        _batteryOk = b;
        _gpsEnabled = g;
        _accessibilityEnabled = a;
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.slate950,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Estado del Sistema',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.blue600.withOpacity(0.05),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          RefreshIndicator(
            onRefresh: _loadStatuses,
            color: AppTheme.blue400,
            backgroundColor: AppTheme.slate900,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildIntroSection(),
                const SizedBox(height: 32),
                  _buildNetworkSection(), // Modified
                  const SizedBox(height: 24), // Modified
                  _buildSectionTitle('PANEL DE SEGURIDAD'), // Modified
                const SizedBox(height: 32),
                _buildStatusSection(),
                const SizedBox(height: 40),
                _buildBatteryOptimizationGuide(),
              ],
            ),
          ),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.blue400),
            ),
        ],
      ),
    );
  }

  Widget _buildIntroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONFIGURACIÓN DE SEGURIDAD',
          style: TextStyle(
            color: AppTheme.blue400.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Asegura que tu dispositivo esté listo para emergencias.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // Added helper method for section titles
  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppTheme.blue400.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // Added helper method for glass container, as it's used in the new _buildNetworkSection
  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildNetworkSection() {
    return _buildGlassContainer(
      child: SwitchListTile(
        value: _config.firebaseEnabled,
        onChanged: (val) async {
          setState(() {
            _config.setFirebaseEnabled(val);
          });
        },
        title: const Text(
          'Conectividad Firebase',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          _config.firebaseEnabled 
            ? 'Online - Sincronizando con la nube' 
            : 'Offline - Modo ahorro de cuota activo',
          style: TextStyle(color: _config.firebaseEnabled ? Colors.greenAccent : Colors.white60, fontSize: 12),
        ),
        secondary: Icon(
          _config.firebaseEnabled ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
          color: _config.firebaseEnabled ? Colors.greenAccent : Colors.white38,
        ),
        activeThumbColor: Colors.greenAccent,
      ),
    );
  }

  Widget _buildStatusSection() {
    return Column(
      children: [
        _buildPermissionItem(
          icon: Icons.location_on_rounded,
          title: 'Permisos de GPS',
          subtitle: 'Necesario para localizarte en tiempo real.',
          isOk: _gpsEnabled && (_statuses['location']?.isGranted ?? false),
          onTap: () async {
            await _permissionService.requestLocationPermission();
            _loadStatuses();
          },
        ),
        if (defaultTargetPlatform == TargetPlatform.android)
          _buildPermissionItem(
            icon: Icons.my_location_rounded,
            title: 'Ubicación en segundo plano',
            subtitle: 'Permite actualizaciones de posición durante una emergencia activa con la app fuera de pantalla. Android puede exigir habilitar "Permitir siempre" desde Ajustes.',
            isOk: _statuses['backgroundLocation']?.isGranted ?? false,
            onTap: () async {
              final status = await _permissionService.requestBackgroundLocationPermission();
              if (!status.isGranted && mounted) {
                await openAppSettings();
              }
              await _loadStatuses();
            },
          ),
        const SizedBox(height: 16),
        _buildPermissionItem(
          icon: Icons.battery_saver_rounded,
          title: 'Optimización de Batería',
          subtitle: 'Evita que el sistema cierre la app en segundo plano.',
          isOk: _batteryOk,
          onTap: () async {
            await _permissionService.requestBatteryOptimization();
            // Dar un tiempo a que el sistema procese el cambio
            Future.delayed(const Duration(seconds: 2), _loadStatuses);
          },
        ),
        const SizedBox(height: 16),
        _buildPermissionItem(
          icon: Icons.notifications_active_rounded,
          title: 'Notificaciones',
          subtitle: 'Para alertas críticas de la central.',
          isOk: _statuses['notification']?.isGranted ?? false,
          onTap: () async {
            await openAppSettings();
            _loadStatuses();
          },
        ),
        const SizedBox(height: 16),
        if (defaultTargetPlatform == TargetPlatform.android)
          _buildPermissionItem(
            icon: Icons.volume_up_rounded,
            title: 'Atajo físico de volumen',
            subtitle: 'Atajo Vol+ y Vol−. Se conserva el volumen normal; Android puede mostrar su indicador de volumen.',
            isOk: _accessibilityEnabled,
            onTap: () async {
              await _permissionService.requestAccessibilityPermission();
              Future.delayed(const Duration(seconds: 2), _loadStatuses);
            },
          )
        else
          ListTile(
            leading: const Icon(Icons.info_outline_rounded, color: Colors.white54),
            title: const Text('Atajo físico', style: TextStyle(color: Colors.white)),
            subtitle: const Text(
              'La activación por teclas de volumen no está disponible en iOS. Usá el botón SOS de la aplicación.',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPermissionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isOk,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOk ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isOk ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isOk ? Colors.greenAccent : Colors.redAccent,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 12,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isOk ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isOk ? 'OK' : 'CORREGIR',
            style: TextStyle(
              color: isOk ? Colors.greenAccent : Colors.redAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBatteryOptimizationGuide() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.blue600.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.blue400.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppTheme.blue400, size: 20),
              SizedBox(width: 12),
              Text(
                'NOTA PARA SAMSUNG / ANDROID 14',
                style: TextStyle(
                  color: AppTheme.blue400,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Para que el botón de pánico funcione correctamente incluso con la pantalla apagada:',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          _buildGuideStep('1', 'Ve a los ajustes de batería de la app.'),
          _buildGuideStep('2', 'Cambia de "Optimizado" a "No restringido".'),
          _buildGuideStep('3', 'El modo "Optimizado" puede cerrar la app para ahorrar energía, lo cual no es ideal para una app de emergencia.'),
        ],
      ),
    );
  }

  Widget _buildGuideStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number. ',
            style: const TextStyle(
              color: AppTheme.blue400,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
