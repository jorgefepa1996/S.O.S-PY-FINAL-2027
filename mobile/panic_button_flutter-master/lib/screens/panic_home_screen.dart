import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../services/evidence_capture_service.dart';
import '../services/evidence_upload_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/emergency_header.dart';
import '../widgets/status_card.dart';
import '../widgets/command_center_drawer.dart';
import '../widgets/glass_toast.dart';
import '../widgets/security_pin_modal.dart';
import '../services/location_service.dart';
import '../services/home_controller.dart';
import '../services/notification_service.dart';
import 'emergency_active_screen.dart';
import 'history_screen.dart';
import '../services/storage_service.dart';
import 'dart:ui';

class PanicHomeScreen extends StatefulWidget {
  const PanicHomeScreen({super.key});

  @override
  State<PanicHomeScreen> createState() => _PanicHomeScreenState();
}

class _PanicHomeScreenState extends State<PanicHomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  final _controllerLogic = HomeController();
  final _locationService = LocationService();
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_recoverAndPromptPendingEvidence());
    _controllerLogic.onEmergencyStarted = (emergencyId) async {
      await EvidenceCaptureService.instance.start(emergencyId, _storage.evidenceMode);
    };
    _controllerLogic.onStateChanged = () {
      if (mounted) {
        setState(() {});
        if (_controllerLogic.currentEmergencyId == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) EvidenceUploadService.promptPending(context); });
        }
      }
    };
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _startNotificationListener();
  }

  void _startNotificationListener() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection('notifications')
        .where('to', isEqualTo: user.uid)
        .where('timestamp', isGreaterThan: Timestamp.now())
        .snapshots()
        .listen((snapshot) {
          for (var change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final data = change.doc.data();
              if (data != null) {
                NotificationService().showNotification(
                  id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                  title: data['title'] ?? 'ALERTA',
                  body: data['body'] ?? 'Emergencia detectada',
                );

                if (mounted) {
                  GlassToast.show(
                    context,
                    data['body'] ?? '¡ALERTA DE CONTACTO!',
                    color: AppTheme.red600,
                    icon: Icons.emergency_share_rounded,
                  );
                }
              }
            }
          }
        });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && EvidenceCaptureService.instance.state.value.recording) {
      unawaited(EvidenceCaptureService.instance.stop(reason: 'app_backgrounded'));
    } else if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) EvidenceUploadService.promptPending(context); });
    }
  }

  Future<void> _recoverAndPromptPendingEvidence() async {
    await EvidenceCaptureService.instance.recoverInterruptedCapture();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) EvidenceUploadService.promptPending(context); });
  }

  Future<void> _stopEvidenceFromHome() async {
    final record = await EvidenceCaptureService.instance.stop(reason:'user_stop');
    if (record != null && mounted) await EvidenceUploadService.askAndUpload(context, record);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handlePanic() async {
    try {
      final bool wasAlreadyActivated = _controllerLogic.isActivated;
      final serverConfirmed = await _controllerLogic.handlePanic(
        triggerType: 'manual_long_press',
      );

      if (!wasAlreadyActivated && _controllerLogic.isActivated) {
        if (mounted) {
          if (serverConfirmed) {
            _showFeedback(true);
          } else {
            GlassToast.show(
              context,
              'SOS guardado en el teléfono. Pendiente de confirmación del 911.',
              color: AppTheme.red600,
              icon: Icons.hourglass_top_rounded,
            );
            _controllerLogic.onDeliveryConfirmed = (emergencyId) {
              if (!mounted || emergencyId != _controllerLogic.currentEmergencyId) return;
              GlassToast.show(
                context,
                'El 911 confirmó la recepción de tu emergencia.',
                color: AppTheme.red600,
                icon: Icons.verified_rounded,
              );
            };
            if (_controllerLogic.isDeliveryConfirmed &&
                _controllerLogic.currentEmergencyId != null) {
              final callback = _controllerLogic.onDeliveryConfirmed;
              _controllerLogic.onDeliveryConfirmed = null;
              callback?.call(_controllerLogic.currentEmergencyId!);
            }
          }
        }
        if (mounted) {
          try {
            final position = await _locationService.determinePosition();
            if (mounted && _controllerLogic.currentEmergencyId != null) {
              await _navigateToEmergencyMap(
                _controllerLogic.currentEmergencyId!,
                position,
              );
            }
          } catch (_) {
            if (mounted) {
              GlassToast.show(
                context,
                'El SOS sigue registrado. La ubicación todavía no está disponible.',
                color: AppTheme.red600,
                icon: Icons.location_off_rounded,
              );
            }
          }
        }
      } else if (wasAlreadyActivated) {
        if (mounted) {
          GlassToast.show(
            context,
            serverConfirmed
                ? 'El servidor registró tu solicitud de refuerzo.'
                : 'La emergencia sigue activa. El refuerzo está pendiente de confirmación.',
            color: serverConfirmed ? AppTheme.cyan400 : AppTheme.fuchsia500,
            icon: serverConfirmed
                ? Icons.verified_rounded
                : Icons.hourglass_top_rounded,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        GlassToast.show(
          context,
          'No se pudo completar la operación. El estado SOS local se conserva para revisión.',
          color: AppTheme.red600,
          icon: Icons.error_outline,
        );
      }
    }
  }

  Future<void> _navigateToEmergencyMap(
    String emergencyId,
    Position position,
  ) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EmergencyActiveScreen(
          emergencyId: emergencyId,
          initialPosition: position,
        ),
      ),
    );

    if (result == true) {
      // Si volvió con true, significa que ya se desactivó desde adentro
      _controllerLogic.onStateChanged?.call();
    }
  }

  void _deactivateEmergency() async {
    SecurityPinModal.show(
      context,
      onAuthenticated: () async {
        final evidence = await EvidenceCaptureService.instance.stop(reason:'emergency_closed');
        if (evidence != null && mounted) await EvidenceUploadService.askAndUpload(context, evidence);
        final success = await _controllerLogic.deactivateEmergency();
        if (success && mounted) {
          _showFeedback(false);
        }
      },
    );
  }

  void _showFeedback(bool activated) {
    GlassToast.show(
      context,
      activated ? '¡EL 911 CONFIRMÓ LA RECEPCIÓN DEL SOS!' : 'Emergencia desactivada',
      color: activated ? AppTheme.red600 : AppTheme.slate700,
      icon: activated
          ? Icons.emergency_share_rounded
          : Icons.check_circle_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      drawer: const CommandCenterDrawer(),
      body: CommandCenterBackground(
        child: Column(
          children: [
            const EmergencyHeader(),
            const StatusCard(),
            ValueListenableBuilder<EvidenceCaptureState>(
              valueListenable: EvidenceCaptureService.instance.state,
              builder: (context, evidence, _) {
                if (!evidence.recording && evidence.error == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14), border: Border.all(color: evidence.recording ? AppTheme.cyan400 : AppTheme.red600)),
                  child: Row(children: [
                    Icon(evidence.recording ? Icons.fiber_manual_record : Icons.warning_amber_rounded, color: evidence.recording ? AppTheme.red600 : Colors.orangeAccent),
                    const SizedBox(width: 8),
                    Expanded(child: Text(evidence.recording ? 'EVIDENCIA ${evidence.mode.toUpperCase()} ACTIVA' : (evidence.error ?? 'Captura no disponible'), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                    if(evidence.recording) IconButton(onPressed:_stopEvidenceFromHome,icon:const Icon(Icons.stop_circle,color:AppTheme.cyan400))
                    else if(_controllerLogic.currentEmergencyId!=null && _storage.evidenceMode!='none') TextButton(onPressed:()=>EvidenceCaptureService.instance.start(_controllerLogic.currentEmergencyId!,_storage.evidenceMode),child:const Text('REINTENTAR',style:TextStyle(color:AppTheme.cyan400,fontSize:10))),
                  ]),
                );
              },
            ),
            const SizedBox(height: 10),
            ScaleTransition(
              scale: _pulseAnimation,
              child: GestureDetector(
                onLongPress: _handlePanic,
                onTap: () async {
                  if (_controllerLogic.isActivated &&
                      _controllerLogic.currentEmergencyId != null) {
                    _showActiveOptions();
                  } else {
                    GlassToast.show(
                      context,
                      "Mantén presionado para activar el pánico",
                      icon: Icons.touch_app_outlined,
                    );
                  }
                },
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            transform: _controllerLogic.isActivated
                                ? GradientRotation(
                                    _controller.value * 2 * 3.14159,
                                  )
                                : null,
                            colors: _controllerLogic.isActivated
                                ? [AppTheme.fuchsia500, AppTheme.red600]
                                : [
                                    AppTheme.blue600.withValues(alpha: 0.15),
                                    AppTheme.cyan400.withValues(alpha: 0.05),
                                  ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _controllerLogic.isActivated
                                ? Colors.white24
                                : AppTheme.blue400.withValues(alpha: 0.2),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_controllerLogic.isActivated
                                      ? AppTheme.fuchsia500
                                      : AppTheme.blue400)
                                  .withValues(alpha: 
                                _controllerLogic.isActivated ? 0.6 : 0.1,
                              ),
                              blurRadius: _controllerLogic.isActivated ? 60 : 20,
                              spreadRadius: _controllerLogic.isActivated ? 20 : 2,
                            ),
                            if (_controllerLogic.isActivated)
                              BoxShadow(
                                color: AppTheme.red600.withValues(alpha: 0.4),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _controllerLogic.isActivated
                                    ? Icons.notifications_active_rounded
                                    : Icons.fingerprint_rounded,
                                size: 64,
                                color: _controllerLogic.isActivated
                                    ? Colors.white
                                    : AppTheme.cyan400.withValues(alpha: 0.8),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _controllerLogic.isActivated
                                    ? 'ALERTA'
                                    : 'SISTEMA',
                                style: TextStyle(
                                  color: _controllerLogic.isActivated
                                      ? Colors.white
                                      : AppTheme.blue400.withValues(alpha: 0.6),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4,
                                ),
                              ),
                              if (!_controllerLogic.isActivated)
                                Text(
                                  'PROTEGIDO',
                                  style: TextStyle(
                                    color: AppTheme.blue400.withValues(alpha: 0.3),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _controllerLogic.isActivated
                  ? 'TOCA PARA DESACTIVAR • MANTÉN PARA REFUERZO'
                  : 'MANTÉN PRESIONADO PARA ACTIVAR',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _controllerLogic.isActivated
                    ? AppTheme.red600
                    : Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ACCIONES RÁPIDAS',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          QuickActionButton(
                            icon: Icons.map_outlined,
                            title: 'Ver Mapa Activo',
                            subtitle: 'Ver ubicaciones de emergencia',
                            onTap: () async {
                              if (_controllerLogic.isActivated &&
                                  _controllerLogic.currentEmergencyId != null) {
                                Position position = await _locationService.determinePosition();
                                if (mounted) {
                                  _navigateToEmergencyMap(
                                    _controllerLogic.currentEmergencyId!,
                                    position,
                                  );
                                }
                              } else {
                                GlassToast.show(
                                  context,
                                  "No hay una emergencia activa para monitorear",
                                  icon: Icons.map_outlined,
                                );
                              }
                            },
                          ),
                          QuickActionButton(
                            icon: Icons.history,
                            title: 'Historial de Alertas',
                            subtitle: 'Revisar incidentes pasados',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HistoryScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActiveOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.slate900,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white10),
        ),
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'EMERGENCIA ACTIVA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '¿Qué acción deseas realizar?',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 40),
            QuickActionButton(
              icon: Icons.map_rounded,
              title: 'Ir al Mapa de Rastreo',
              subtitle: 'Ver ubicación y estado real',
              onTap: () async {
                Navigator.pop(context);
                final position = await _locationService.determinePosition();
                _navigateToEmergencyMap(_controllerLogic.currentEmergencyId!, position);
              },
            ),
            QuickActionButton(
              icon: Icons.verified_user_rounded,
              title: 'Desactivar Alerta',
              subtitle: 'Requiere biometría o código PIN',
              color: AppTheme.red600,
              onTap: () {
                Navigator.pop(context);
                _deactivateEmergency();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppTheme.blue400, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ],
        ),
      ),
    );
  }
}
