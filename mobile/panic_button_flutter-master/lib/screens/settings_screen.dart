import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import 'profile_screen.dart';
import 'dashboard_config_screen.dart';
import 'security_code_screen.dart';
import 'about_screen.dart';
import 'evidence_settings_screen.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Estados mock para UI
  bool _vibration = true;
  bool _locationSharing = true;
  bool _medicalData = true;
  bool _biometric = false;
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CONFIGURACIÓN'),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              _buildSectionHeader('MODO DE RESPUESTA'),
              _buildSettingTile(
                icon: Icons.vibration_rounded,
                title: 'Vibración',
                subtitle: 'Vibrar al activar pánico',
                value: _vibration,
                onChanged: (v) => setState(() => _vibration = v),
                iconColor: Colors.orangeAccent,
              ),
              _buildSettingTile(
                icon: Icons.location_on_rounded,
                title: 'Compartir Ubicación',
                subtitle: 'Enviar GPS al Centro de Comando',
                value: _locationSharing,
                onChanged: (v) => setState(() => _locationSharing = v),
                iconColor: Colors.greenAccent,
              ),
              _buildNavigationTile(
                icon: Icons.cell_tower_rounded,
                title: 'Conexión con el panel de control',
                subtitle: 'Configurar URL y Token de enlace',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardConfigScreen(),
                  ),
                ),
                iconColor: Colors.purpleAccent,
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('PERFILES Y DATOS'),
              _buildNavigationTile(
                icon: Icons.perm_camera_mic_outlined,
                title: 'Evidencias de emergencia',
                subtitle: 'Elegir audio, video o ambos antes de una alerta',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EvidenceSettingsScreen())),
                iconColor: AppTheme.cyan400,
              ),
              _buildNavigationTile(
                icon: Icons.person_outline_rounded,
                title: 'Perfil del Ciudadano',
                subtitle: 'Información personal y médica',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                ),
                iconColor: AppTheme.blue400,
              ),
              _buildSettingTile(
                icon: Icons.medical_information_outlined,
                title: 'Enviar Datos Médicos',
                subtitle: 'Incluir perfil de salud en alertas',
                value: _medicalData,
                onChanged: (v) => setState(() => _medicalData = v),
                iconColor: AppTheme.red600,
              ),

              _buildSettingTile(
                icon: Icons.fingerprint_rounded,
                title: 'Bloqueo Biométrico',
                subtitle: 'Proteger App con huella/rostro',
                value: _biometric,
                onChanged: (v) => setState(() => _biometric = v),
                iconColor: Colors.purpleAccent,
              ),
              _buildNavigationTile(
                icon: Icons.lock_outline_rounded,
                title: 'Código de Seguridad',
                subtitle: 'Pin para desactivar alertas',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SecurityCodeScreen(),
                  ),
                ),
                iconColor: AppTheme.red600,
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('SOPORTE Y APP'),
              _buildSettingTile(
                icon: Icons.notifications_none_rounded,
                title: 'Notificaciones',
                subtitle: 'Alertas del sistema de comando',
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
                iconColor: Colors.amberAccent,
              ),
              _buildNavigationTile(
                icon: Icons.info_outline_rounded,
                title: 'Acerca de',
                subtitle: 'Versión 1.0.0 - Centro de Coordinación Móvil',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AboutScreen(),
                  ),
                ),
                iconColor: Colors.white30,
              ),

              const SizedBox(height: 40),
              _buildDangerZone(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white24,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppTheme.cyan400,
        ),
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: Colors.white.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ZONA DE PELIGRO'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.red900.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.red900.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              const Text(
                'Restablecer Aplicación',
                style: TextStyle(
                  color: AppTheme.red600,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Se eliminarán todos tus perfiles, contactos y configuraciones locales.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.red900),
                  foregroundColor: AppTheme.red600,
                ),
                child: const Text('BORRAR TODOS LOS DATOS'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
