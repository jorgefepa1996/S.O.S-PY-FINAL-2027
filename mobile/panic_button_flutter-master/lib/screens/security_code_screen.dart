import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/storage_service.dart';
import '../services/biometric_service.dart';
import '../widgets/glass_toast.dart';

class SecurityCodeScreen extends StatefulWidget {
  const SecurityCodeScreen({super.key});

  @override
  State<SecurityCodeScreen> createState() => _SecurityCodeScreenState();
}

class _SecurityCodeScreenState extends State<SecurityCodeScreen> {
  final TextEditingController _currentCodeController = TextEditingController();
  final TextEditingController _newCodeController = TextEditingController();
  final TextEditingController _confirmCodeController = TextEditingController();

  final _storage = StorageService();
  final _biometrics = BiometricService();
  late String _storedCode;
  bool _useBiometrics = false;
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _storedCode = _storage.securityCode;
    _useBiometrics = _storage.useBiometrics;
    _checkBiometrics();
  }

  @override
  void dispose() {
    _currentCodeController.dispose();
    _newCodeController.dispose();
    _confirmCodeController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometrics() async {
    final available = await _biometrics.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _isBiometricAvailable = available;
      });
    }
  }

  Future<void> _handleSave() async {
    // 1. Validar si existe código previo
    if (_storedCode.isNotEmpty && _currentCodeController.text != _storedCode) {
      _showError('El código actual es incorrecto');
      return;
    }

    // 2. Validar nuevo código
    if (_newCodeController.text.length != 6 || int.tryParse(_newCodeController.text) == null) {
      _showError('El PIN debe tener exactamente 6 dígitos numéricos');
      return;
    }

    if (_newCodeController.text != _confirmCodeController.text) {
      _showError('Los códigos nuevos no coinciden');
      return;
    }

    // 3. Guardar
    await _storage.saveSecurityCode(_newCodeController.text);

    if (mounted) {
      GlassToast.show(
        context,
        'Código actualizado correctamente',
        color: Colors.green,
        icon: Icons.check_circle_outline,
      );
      Navigator.pop(context);
    }
  }

  void _showError(String message) {
    GlassToast.show(
      context,
      message,
      color: AppTheme.red600,
      icon: Icons.error_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CÓDIGO DE SEGURIDAD'),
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
            padding: const EdgeInsets.all(24),
            children: [
              _buildInfoCard(),
              const SizedBox(height: 32),
              if (_storedCode.isNotEmpty) ...[
                _buildSectionLabel('VERIFICAR CÓDIGO ACTUAL'),
                _buildPinInput(
                  _currentCodeController,
                  'Introduce el código actual',
                ),
                const SizedBox(height: 32),
              ],
              _buildSectionLabel('CONFIGURAR NUEVO CÓDIGO'),
              _buildPinInput(_newCodeController, 'Nuevo PIN (6 dígitos)'),
              const SizedBox(height: 16),
              _buildPinInput(_confirmCodeController, 'Confirmar nuevo código'),
              const SizedBox(height: 32),
              _buildBiometricToggle(),
              const SizedBox(height: 40),
              _buildSaveButton(),
              const SizedBox(height: 24),
              _buildTipSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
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
            Icons.lock_person_outlined,
            color: AppTheme.cyan400,
            size: 40,
          ),
          const SizedBox(height: 12),
          const Text(
            'Seguridad de Desactivación',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Este código es obligatorio para cancelar una alerta de pánico activa. Evita que terceros desactiven tu alarma.',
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

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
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

  Widget _buildPinInput(TextEditingController controller, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: controller,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          letterSpacing: 12,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.1),
            fontSize: 14,
            letterSpacing: 0,
          ),
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildBiometricToggle() {
    if (!_isBiometricAvailable) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: SwitchListTile(
        title: const Text(
          'USAR BIOMETRÍA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text(
          'Desactiva emergencias con huella o rostro',
          style: TextStyle(color: Colors.white38, fontSize: 11),
        ),
        activeThumbColor: AppTheme.cyan400,
        value: _useBiometrics,
        onChanged: (value) async {
          setState(() => _useBiometrics = value);
          await _storage.setUseBiometrics(value);
        },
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
        onPressed: _handleSave,
        child: const Text(
          'ACTUALIZAR CÓDIGO',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
    );
  }

  Widget _buildTipSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.amberAccent,
                size: 16,
              ),
              SizedBox(width: 8),
              Text(
                'CONSEJO',
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Usa un PIN que puedas recordar bajo estrés, pero evita combinaciones obvias como 123456 o 000000.',
            style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}
).hasMatch(_newCodeController.text)) {
      _showError('El PIN debe tener exactamente 6 dígitos');
      return;
    }

    if (_newCodeController.text != _confirmCodeController.text) {
      _showError('Los códigos nuevos no coinciden');
      return;
    }

    // 3. Guardar
    await _storage.saveSecurityCode(_newCodeController.text);

    if (mounted) {
      GlassToast.show(
        context,
        'Código actualizado correctamente',
        color: Colors.green,
        icon: Icons.check_circle_outline,
      );
      Navigator.pop(context);
    }
  }

  void _showError(String message) {
    GlassToast.show(
      context,
      message,
      color: AppTheme.red600,
      icon: Icons.error_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CÓDIGO DE SEGURIDAD'),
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
            padding: const EdgeInsets.all(24),
            children: [
              _buildInfoCard(),
              const SizedBox(height: 32),
              if (_storedCode.isNotEmpty) ...[
                _buildSectionLabel('VERIFICAR CÓDIGO ACTUAL'),
                _buildPinInput(
                  _currentCodeController,
                  'Introduce el código actual',
                ),
                const SizedBox(height: 32),
              ],
              _buildSectionLabel('CONFIGURAR NUEVO CÓDIGO'),
              _buildPinInput(_newCodeController, 'Nuevo PIN (6 dígitos)'),
              const SizedBox(height: 16),
              _buildPinInput(_confirmCodeController, 'Confirmar nuevo código'),
              const SizedBox(height: 32),
              _buildBiometricToggle(),
              const SizedBox(height: 40),
              _buildSaveButton(),
              const SizedBox(height: 24),
              _buildTipSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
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
            Icons.lock_person_outlined,
            color: AppTheme.cyan400,
            size: 40,
          ),
          const SizedBox(height: 12),
          const Text(
            'Seguridad de Desactivación',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Este código es obligatorio para cancelar una alerta de pánico activa. Evita que terceros desactiven tu alarma.',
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

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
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

  Widget _buildPinInput(TextEditingController controller, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: controller,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          letterSpacing: 20,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.1),
            fontSize: 14,
            letterSpacing: 0,
          ),
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildBiometricToggle() {
    if (!_isBiometricAvailable) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: SwitchListTile(
        title: const Text(
          'USAR BIOMETRÍA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text(
          'Desactiva emergencias con huella o rostro',
          style: TextStyle(color: Colors.white38, fontSize: 11),
        ),
        activeThumbColor: AppTheme.cyan400,
        value: _useBiometrics,
        onChanged: (value) async {
          setState(() => _useBiometrics = value);
          await _storage.setUseBiometrics(value);
        },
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
        onPressed: _handleSave,
        child: const Text(
          'ACTUALIZAR CÓDIGO',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
    );
  }

  Widget _buildTipSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.amberAccent,
                size: 16,
              ),
              SizedBox(width: 8),
              Text(
                'CONSEJO',
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Usa un código que puedas recordar bajo estrés, pero evita combinaciones obvias como 1234 o 0000.',
            style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}
