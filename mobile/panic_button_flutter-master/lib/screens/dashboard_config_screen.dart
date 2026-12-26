import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/storage_service.dart';
import '../services/connectivity_service.dart';
import '../widgets/glass_toast.dart';

class DashboardConfigScreen extends StatefulWidget {
  const DashboardConfigScreen({super.key});

  @override
  State<DashboardConfigScreen> createState() => _DashboardConfigScreenState();
}

class _DashboardConfigScreenState extends State<DashboardConfigScreen> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _fallbackUrlController = TextEditingController();
  final _storage = StorageService();
  bool _isTesting = false;
  bool _isTestingFallback = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = _storage.dashboardUrl;
    _fallbackUrlController.text = _storage.localDashboardUrl;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _fallbackUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    try {
      await _storage.saveDashboardConfig(_urlController.text);
      await _storage.saveLocalDashboardUrl(_fallbackUrlController.text);

      // Re-conectar únicamente al endpoint autorizado en este build.
      ConnectivityService().connect();

      if (mounted) {
        GlassToast.show(
          context,
          'Servidor autorizado guardado y conexión reiniciada',
          color: Colors.green,
          icon: Icons.check_circle_rounded,
        );
        Navigator.pop(context);
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        GlassToast.show(
          context,
          error.message?.toString() ?? 'La URL no está autorizada.',
          color: Colors.red,
          icon: Icons.lock_outline_rounded,
        );
      }
    }
  }

  Future<void> _handleTest({bool isFallback = false}) async {
    final controller = isFallback ? _fallbackUrlController : _urlController;
    
    if (controller.text.isEmpty) {
      GlassToast.show(context, 'Ingresa una URL primero', color: Colors.orange);
      return;
    }

    setState(() {
      if (isFallback) {
        _isTestingFallback = true;
      } else {
        _isTesting = true;
      }
    });

    final success = await ConnectivityService().testConnection(
      controller.text,
      isFallback: isFallback,
    );

    if (mounted) {
      setState(() {
        if (isFallback) {
          _isTestingFallback = false;
        } else {
          _isTesting = false;
        }
      });
      GlassToast.show(
        context,
        success ? '¡Conexión exitosa!' : 'No se pudo conectar al servidor',
        color: success ? Colors.green : Colors.red,
        icon: success ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CONFIGURACIÓN DASHBOARD'),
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildInfoSection(),
                  const SizedBox(height: 32),
                  _buildInputLabel('URL DEL SERVIDOR'),
                  _buildGlassInput(
                    _urlController,
                    'https://host-https-aprobado',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Por seguridad, esta app solo acepta el servidor HTTPS incluido como autorizado en la compilación. No se envían tokens Firebase a direcciones introducidas libremente.',
                    style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  _buildTestButton(),
                  const SizedBox(height: 32),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 24),
                  _buildInputLabel('SERVIDOR LOCAL (FALLBACK IP - PORT 3002)'),
                  _buildGlassInput(
                    _fallbackUrlController,
                    'Ej: http://192.168.100.61:3002',
                  ),
                  const SizedBox(height: 16),
                  _buildTestButton(isFallback: true),
                  const SizedBox(height: 48),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blue600.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.blue400.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_sync_outlined,
            color: AppTheme.cyan400,
            size: 40,
          ),
          const SizedBox(height: 12),
          const Text(
            'Conectividad Central',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Configura el punto de enlace con el Centro de Comando para sincronizar alertas y perfiles en tiempo real.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildGlassInput(
    TextEditingController controller,
    String hint, {
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.1),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.all(20),
          border: InputBorder.none,
        ),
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
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _handleSave,
        child: const Text(
          'GUARDAR CONFIGURACIÓN',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildTestButton({bool isFallback = false}) {
    final testing = isFallback ? _isTestingFallback : _isTesting;
    return Center(
      child: TextButton.icon(
        onPressed: testing ? null : () => _handleTest(isFallback: isFallback),
        icon: testing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.cyan400,
                ),
              )
            : const Icon(Icons.bolt_rounded, color: AppTheme.cyan400),
        label: Text(
          testing ? 'PROBANDO...' : 'PROBAR CONEXIÓN',
          style: TextStyle(
            color: testing ? Colors.white24 : AppTheme.cyan400,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
