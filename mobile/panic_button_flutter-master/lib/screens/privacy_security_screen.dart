import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('PRIVACIDAD Y SEGURIDAD'),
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
              _buildSection(
                'PROTECCIÓN DE DATOS',
                'Tu privacidad es nuestra prioridad.',
                [
                  _buildItem(
                    Icons.location_on_rounded,
                    'Ubicación en Tiempo Real',
                    'La app obtiene y transmite ubicación para una emergencia activa, según los permisos del dispositivo. La dirección puede resolverse mediante el geocodificador nativo de Android/iOS; el proveedor y sus condiciones dependen de la plataforma.',
                  ),
                  _buildItem(
                    Icons.history_rounded,
                    'Historial Local',
                    'El historial y los datos de perfil pueden mantenerse en el almacenamiento local y sincronizarse con Firebase/servidor. El almacenamiento local actual no debe considerarse cifrado de extremo a extremo; la protección en nube depende de reglas y configuración institucional.',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                'SEGURIDAD DEL DISPOSITIVO',
                'Medidas para proteger tu cuenta.',
                [
                  _buildItem(
                    Icons.fingerprint_rounded,
                    'Biometría Local',
                    'La biometría del sistema operativo puede desbloquear una sesión local. Esta app ciudadana no enrola ni envía plantillas de rostro, huella o voz al servidor.',
                  ),
                  _buildItem(
                    Icons.lock_rounded,
                    'Cifrado de Extremo a Extremo',
                    'Cuando se configura un endpoint HTTPS autorizado, la comunicación viaja protegida por TLS/WSS. Esto cifra el transporte, pero no equivale a cifrado de extremo a extremo; el servidor autorizado procesa los mensajes.',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                'PERMISOS DEL SISTEMA',
                'Por qué solicitamos ciertos accesos.',
                [
                  _buildItem(
                    Icons.camera_alt_rounded,
                    'Cámara y Multimedia',
                    'La captura de audio/video es opcional y se configura previamente. Puede iniciarse al activar SOS mientras la app permanece en primer plano; Android puede detenerla al pasar a segundo plano. La carga al servidor requiere consentimiento explícito.',
                  ),
                  _buildItem(
                    Icons.notifications_active_rounded,
                    'Notificaciones Críticas',
                    'Necesarias para recibir confirmaciones y mensajes del centro de comando incluso con la app cerrada.',
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String subtitle, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.cyan400,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        ...items,
      ],
    );
  }

  Widget _buildItem(IconData icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.cyan400.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.cyan400, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
