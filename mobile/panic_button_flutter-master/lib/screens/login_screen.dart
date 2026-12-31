import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'profile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _ciController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  final _auth = AuthService();
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    // Escuchar cambios en CI para actualizar botón biométrico
    _ciController.addListener(() {
      if (mounted) setState(() {});
    });

    // La biometría solo desbloquea una sesión Firebase ya persistida.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_storage.useBiometrics) _handleBiometric();
    });
  }

  @override
  void dispose() {
    _ciController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_ciController.text.isEmpty || _passController.text.isEmpty) {
      GlassToast.show(
        context,
        "Ingresa CI y Contraseña",
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _auth.login(_ciController.text, _passController.text);
      if (mounted) _checkProfileAndNavigate();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String errorMessage = "Error de acceso: Verifica tus credenciales";
        if (e.code == 'user-not-found') {
          errorMessage = "Usuario no registrado";
        } else if (e.code == 'wrong-password')
          errorMessage = "Contraseña incorrecta";
        else if (e.code == 'invalid-email')
          errorMessage = "Identificador inválido";
        else if (e.code == 'user-disabled')
          errorMessage = "Usuario deshabilitado";

        GlassToast.show(
          context,
          errorMessage,
          color: AppTheme.red600,
          icon: Icons.lock_outline,
        );
      }
    } catch (e) {
      if (mounted) {
        GlassToast.show(
          context,
          "Error inesperado al ingresar",
          color: AppTheme.red600,
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleBiometric() async {
    if (!_storage.useBiometrics || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      final resumed = await _auth.resumeSessionAfterBiometric();
      if (resumed && mounted) {
        _checkProfileAndNavigate();
      } else if (mounted) {
        GlassToast.show(
          context,
          'No hay una sesión activa. Ingresa tu CI y contraseña.',
          icon: Icons.lock_outline,
        );
      }
    } catch (_) {
      if (mounted) {
        GlassToast.show(
          context,
          'No se pudo desbloquear la sesión. Inicia sesión con tu contraseña.',
          color: AppTheme.red600,
          icon: Icons.lock_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    if (_storage.isSimulationMode) {
      GlassToast.show(
        context,
        'La recuperación por correo está desactivada en modo demostración.',
        icon: Icons.info_outline,
      );
      return;
    }
    final TextEditingController ciResetController =
        TextEditingController(text: _ciController.text);
    final TextEditingController emailResetController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppTheme.slate900.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10),
          ),
          title: const Text(
            'RECUPERAR CONTRASEÑA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Para validar tu identidad, ingresa tu Cédula y el Correo Electrónico asociado a tu cuenta.',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 20),
              _buildSimpleInput("Cédula de Identidad", ciResetController),
              const SizedBox(height: 12),
              _buildSimpleInput("Correo Electrónico", emailResetController),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.blue600,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (ciResetController.text.isEmpty ||
                    emailResetController.text.isEmpty) {
                  GlassToast.show(context, "Completa ambos campos");
                  return;
                }
                Navigator.pop(context);
                _sendResetLink(ciResetController.text, emailResetController.text);
              },
              child: const Text('ENVIAR VÍNCULO'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendResetLink(String dni, String email) async {
    setState(() => _isLoading = true);
    try {
      await _auth.sendPasswordResetEmail(dni: dni, email: email);
      if (mounted) {
        GlassToast.show(
          context,
          "Correo de recuperación enviado",
          color: Colors.green,
          icon: Icons.mark_email_read_outlined,
        );
      }
    } catch (e) {
      if (mounted) {
        String msg = "Error al enviar correo";
        if (e is FirebaseAuthException && e.code == 'user-not-found') {
          msg = "La Cédula y el Correo no coinciden";
        }
        GlassToast.show(
          context,
          msg,
          color: AppTheme.red600,
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSimpleInput(String hint, TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Future<void> _toggleDemoMode() async {
    if (_isLoading) return;
    if (_storage.isSimulationMode) {
      await _auth.logout();
      await _storage.setSimulationMode(false);
      if (mounted) {
        setState(() {});
        GlassToast.show(context, 'Modo institucional seleccionado.');
      }
      return;
    }
    await _storage.setSimulationMode(true);
    if (mounted) {
      setState(() {});
      GlassToast.show(
        context,
        'MODO DEMOSTRACIÓN activado. Usa datos ficticios.',
        icon: Icons.science_outlined,
      );
    }
  }

  void _checkProfileAndNavigate() {
    // Si el perfil está vacío, forzar completación
    if (_storage.userProfile == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(isMandatory: true),
        ),
      );
    } else {
      // El modo demo nunca inicia servicios de fondo ni captura SOS real.
      if (!_storage.isSimulationMode) {
        FlutterBackgroundService().startService();
      }

      // Navegar a Home y abrir Perfil encima para corroborar datos
      Navigator.pushReplacementNamed(context, '/home');
      Navigator.pushNamed(context, '/profile');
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
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Icono
                  Image.asset(
                    'assets/logo_v3.png',
                    height: 100,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.security_rounded,
                      size: 80,
                      color: AppTheme.cyan400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'EMERGENCY RESPONSE',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const Text(
                    'SYSTEM',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      height: 0.8,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'App de Seguridad Móvil',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Campos
                  _buildInput(
                    "Cédula de Identidad",
                    _ciController,
                    Icons.badge_outlined,
                  ),
                  const SizedBox(height: 16),

                  ValueListenableBuilder(
                    valueListenable: _ciController,
                    builder: (context, value, child) {
                      final bool isMatch = _storage.useBiometrics;

                      return Column(
                        children: [
                          _buildInput(
                            "Contraseña",
                            _passController,
                            Icons.lock_outline,
                            obscure: _obscurePassword,
                            isPassword: true,
                            onTap: null,
                          ),

                          // Olvidé mi contraseña (ahora dentro del builder para mantener el layout)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  _isLoading ? null : _handleForgotPassword,
                              child: Text(
                                'Olvide mi contraseña',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Biometría
                          GestureDetector(
                            onTap: null,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: isMatch ? 1.0 : 0.15,
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.fingerprint_rounded,
                                    size: 48,
                                    color: isMatch
                                        ? AppTheme.cyan400
                                        : Colors.white.withValues(alpha: 0.5),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    isMatch
                                        ? 'DESBLOQUEAR CON BIOMETRÍA'
                                        : 'BIOMETRÍA NO DISPONIBLE',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Botón Login
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.blue600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isLoading ? null : _handleLogin,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'INGRESAR',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _toggleDemoMode,
                      icon: Icon(
                        _storage.isSimulationMode
                            ? Icons.verified_user_outlined
                            : Icons.science_outlined,
                      ),
                      label: Text(
                        _storage.isSimulationMode
                            ? 'SALIR DEL MODO DEMOSTRACIÓN'
                            : 'ENTRAR EN MODO DEMOSTRACIÓN',
                        textAlign: TextAlign.center,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _storage.isSimulationMode
                            ? Colors.amberAccent
                            : AppTheme.cyan400,
                        side: BorderSide(
                          color: _storage.isSimulationMode
                              ? Colors.amberAccent
                              : AppTheme.cyan400,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_storage.isSimulationMode) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'MODO DEMOSTRACIÓN ACTIVO · Usa únicamente datos ficticios. No se envían emergencias ni correos reales.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Registro
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '¿No tienes una cuenta?',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 13,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          'REGÍSTRATE',
                          style: TextStyle(
                            color: AppTheme.cyan400,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(
    String hint,
    TextEditingController controller,
    IconData icon, {
    bool obscure = false,
    bool isPassword = false,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        readOnly: onTap != null,
        onTap: onTap,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
          prefixIcon: Icon(icon, color: AppTheme.cyan400, size: 20),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
        ),
      ),
    );
  }
}
