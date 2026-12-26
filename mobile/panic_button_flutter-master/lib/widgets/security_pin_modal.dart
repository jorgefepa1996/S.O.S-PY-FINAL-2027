import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import '../services/biometric_service.dart';
import '../widgets/glass_toast.dart';

class SecurityPinModal extends StatefulWidget {
  final VoidCallback onAuthenticated;
  final String title;
  final String subtitle;

  const SecurityPinModal({
    super.key,
    required this.onAuthenticated,
    this.title = 'CÓDIGO DE SEGURIDAD',
    this.subtitle = 'Introduce tu PIN para desactivar la alerta operativa.',
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAuthenticated,
    String? title,
    String? subtitle,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'PIN',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return SecurityPinModal(
          onAuthenticated: onAuthenticated,
          title: title ?? 'CÓDIGO DE SEGURIDAD',
          subtitle: subtitle ?? 'Introduce tu PIN para desactivar la alerta operativa.',
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<SecurityPinModal> createState() => _SecurityPinModalState();
}

class _SecurityPinModalState extends State<SecurityPinModal> {
  final _pinController = TextEditingController();
  final _storage = StorageService();
  final _biometrics = BiometricService();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (_storage.useBiometrics) {
      // Intentar biometría automáticamente al abrir
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleBiometricAuth(autoTrigger: true);
      });
    }
  }

  Future<void> _handleBiometricAuth({bool autoTrigger = false}) async {
    if (_storage.useBiometrics) {
      final success = await _biometrics.authenticate();
      if (success) {
        if (mounted) {
          Navigator.pop(context);
          widget.onAuthenticated();
        }
      } else if (!autoTrigger) {
        if (mounted) {
          GlassToast.show(
            context,
            'Error de autenticación biométrica',
            color: AppTheme.red600,
            icon: Icons.fingerprint_outlined,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Align(
          alignment: const Alignment(0, 0.4),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 20,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppTheme.slate900.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.red600.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: AppTheme.red600,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _pinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      autofocus: true,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        letterSpacing: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      onSubmitted: (value) {
                        if (value.length == 6 && value == _storage.securityCode) {
                          Navigator.pop(context);
                          widget.onAuthenticated();
                        } else {
                          _onIncorrentPin();
                        }
                      },
                      decoration: const InputDecoration(
                        counterText: '',
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white10),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppTheme.red600, width: 2),
                        ),
                      ),
                    ),
                    if (_storage.useBiometrics) ...[
                      const SizedBox(height: 32),
                      IconButton(
                        onPressed: () => _handleBiometricAuth(autoTrigger: false),
                        icon: const Icon(
                          Icons.fingerprint_rounded,
                          color: AppTheme.cyan400,
                          size: 56,
                        ),
                      ),
                      const Text(
                        'BIOMETRÍA DISPONIBLE',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                    const SizedBox(height: 40),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'CANCELAR',
                              style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.red600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              if (_pinController.text.length == 6 && _pinController.text == _storage.securityCode) {
                                Navigator.pop(context);
                                widget.onAuthenticated();
                              } else {
                                _onIncorrentPin();
                              }
                            },
                            child: const Text('CONFIRMAR', style: TextStyle(fontWeight: FontWeight.bold)),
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
      ),
    );
  }

  void _onIncorrentPin() {
    GlassToast.show(
      context,
      'PIN INCORRECTO',
      color: AppTheme.red600,
      icon: Icons.lock_clock_rounded,
    );
    _pinController.clear();
  }
}
