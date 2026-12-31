import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/evidence_capture_service.dart';
import '../services/evidence_upload_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'dart:ui';
import '../theme.dart';
import '../services/connectivity_service.dart';
import '../services/storage_service.dart';
import '../services/home_controller.dart';
import '../widgets/glass_toast.dart';
import '../widgets/pulse_marker.dart';
import '../widgets/security_pin_modal.dart';

import 'package:vibration/vibration.dart';

class EmergencyActiveScreen extends StatefulWidget {
  final String emergencyId;
  final Position initialPosition;

  const EmergencyActiveScreen({
    super.key,
    required this.emergencyId,
    required this.initialPosition,
  });

  @override
  State<EmergencyActiveScreen> createState() => _EmergencyActiveScreenState();
}

class _EmergencyActiveScreenState extends State<EmergencyActiveScreen> {
  late Position _currentPosition;
  late final MapController _mapController;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<Map<String, dynamic>>? _statusSubscription;
  final _connectivity = ConnectivityService();
  final _storage = StorageService();
  final _homeController = HomeController(); // Usar singleton
  String _currentStatus = 'ENVIANDO ALERTA...';
  String? _operatorMessage;

  bool get _isDemo => widget.emergencyId == 'demo_mode';
  
  // Optimización: Cronómetro con ValueNotifier para evitar setState(rebuild) total
  late DateTime _activationTime;
  late Timer _timer;
  final ValueNotifier<String> _elapsedTimeNotifier = ValueNotifier<String>('00:00');

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.initialPosition;
    _mapController = MapController();
    
    // Recuperar tiempo de activación persistente para evitar reseteos al re-entrar al mapa
    final savedStartTime = _storage.emergencyStartTime;
    if (savedStartTime != null) {
      _activationTime = DateTime.fromMillisecondsSinceEpoch(savedStartTime);
    } else {
      _activationTime = DateTime.now();
      // Si por alguna razón no estaba guardado, lo guardamos ahora
      _storage.setEmergencyStartTime(_activationTime.millisecondsSinceEpoch);
    }
    
    // Iniciar cronómetro
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final diff = DateTime.now().difference(_activationTime);
        final mins = diff.inMinutes.toString().padLeft(2, '0');
        final secs = (diff.inSeconds % 60).toString().padLeft(2, '0');
        _elapsedTimeNotifier.value = '$mins:$secs';
      }
    });

    if (_isDemo) {
      setState(() {
        _currentStatus = 'MODO DEMO ACTIVADO';
      });
    }

    // Escuchar actualizaciones de posición para mover el mapa
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((Position position) {
          if (mounted) {
            setState(() {
              _currentPosition = position;
            });
            
            // Emitir actualización de ubicación al centro de mando (foreground)
            if (!_isDemo) {
              _connectivity.emit('location_update', {
                'emergencyId': widget.emergencyId,
                'location': {
                  'latitude': position.latitude,
                  'longitude': position.longitude,
                  'accuracy': position.accuracy,
                  'source': 'gps',
                  'capturedAt': position.timestamp.toUtc().toIso8601String(),
                  'timestamp': position.timestamp.toIso8601String(),
                },
              });
            }

            _mapController.move(
              LatLng(position.latitude, position.longitude),
              _mapController.camera.zoom,
            );
          }
        });

    // Escuchar cambios de estado
    _statusSubscription = _connectivity.statusStream.listen((data) {
      if (mounted && data['emergencyId'] == widget.emergencyId) {
        _currentStatus = data['status']?.toUpperCase() ?? 'ENVIANDO ALERTA...';

        setState(() {
          if (data['message'] != null) {
            _operatorMessage = data['message'];
          }
        });

        // La solicitud de finalización ahora se maneja globalmente en HomeController

        // Hacer vibrar el dispositivo para alertas del centro de comando
        Vibration.hasVibrator().then((hasVibrator) {
          if (hasVibrator == true) {
            Vibration.vibrate(
              pattern: [0, 500, 200, 500],
            ); // Patrón de doble vibración
          }
        });

        GlassToast.show(
          context,
          'MENSAJE DEL COMANDO: $_currentStatus',
          color: AppTheme.blue600,
          icon: Icons.info_outline,
        );
      }
    });
  }

  // _showFinalizationConfirmDialog eliminado: ahora es global en HomeController

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _statusSubscription?.cancel();
    _timer.cancel();
    _mapController.dispose();
    _elapsedTimeNotifier.dispose();
    super.dispose();
  }

  void _centerMap() {
    _mapController.move(
      LatLng(_currentPosition.latitude, _currentPosition.longitude),
      16,
    );
  }

  void _showDeactivationModal() {
    SecurityPinModal.show(
      context,
      onAuthenticated: _deactivateEmergency,
    );
  }



  Future<void> _stopEvidence() async {
    final result = await EvidenceCaptureService.instance.stop(reason: 'user_stop');
    if (!mounted) return;
    final error = EvidenceCaptureService.instance.state.value.error;
    if (result != null) await EvidenceUploadService.askAndUpload(context, result);
    GlassToast.show(context, result != null ? 'EVIDENCIA GUARDADA EN ESTE TELÉFONO' : (error ?? 'No había una grabación activa'), color: result != null ? AppTheme.cyan400 : AppTheme.red600, icon: result != null ? Icons.verified_rounded : Icons.warning_rounded);
  }

  void _deactivateEmergency() async {
    if (_isDemo) {
      Navigator.pop(context, true);
      return;
    }
    
    // Primero pedir el desenlace. Si el usuario cancela el diálogo, la
    // emergencia y cualquier captura activa siguen funcionando.
    final selectedType = await _homeController.showUserClosureDialog();
    if (selectedType == null || !mounted) return;

    final success = await _homeController.deactivateEmergency(
      type: selectedType,
      onEvidenceStopped: (evidence) async {
        if (evidence != null && mounted) {
          await EvidenceUploadService.askAndUpload(context, evidence);
        }
      },
    );

    if (success && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // 0. Fondo Dinámico (Blobs)
          Positioned(
            top: 100,
            right: -50,
            child: _AnimatedGlow(color: AppTheme.red600.withValues(alpha: 0.1)),
          ),
          Positioned(
            bottom: 200,
            left: -50,
            child: _AnimatedGlow(color: AppTheme.fuchsia500.withValues(alpha: 0.1)),
          ),
          
          // 1. El Mapa (Fondo)
          RepaintBoundary(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(
                  widget.initialPosition.latitude,
                  widget.initialPosition.longitude,
                ),
                initialZoom: 18,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: RetinaMode.isHighDensity(context),
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        _currentPosition.latitude,
                        _currentPosition.longitude,
                      ),
                      width: 80,
                      height: 80,
                      child: PulseMarker(color: AppTheme.red600),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Overlay de Gradiente (Sutil Blur)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 150,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.slate950.withValues(alpha: 0.8),
                    AppTheme.slate950.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // 3. Info de Emergencia (Header)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppTheme.fuchsia500,
                                  AppTheme.pink600,
                                  AppTheme.red600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.fuchsia500.withValues(
                                    alpha: 0.4,
                                  ),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: _ShimmerWidget(
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'EMERGENCIA ACTIVA',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      StreamBuilder<bool>(
                        stream: _connectivity.connectionStream,
                        initialData: _connectivity.isConnected,
                        builder: (context, snapshot) {
                          final connected = snapshot.data ?? false;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: connected
                                    ? AppTheme.cyan400
                                    : AppTheme.red600,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: connected
                                        ? AppTheme.cyan400
                                        : AppTheme.red600,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  connected ? 'SYNC OK' : 'OFFLINE',
                                  style: TextStyle(
                                    color: connected
                                        ? AppTheme.cyan400
                                        : AppTheme.red600,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TRANSMITIENDO...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      ValueListenableBuilder<String>(
                        valueListenable: _elapsedTimeNotifier,
                        builder: (context, value, child) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Text(
                              value,
                              style: const TextStyle(
                                color: AppTheme.cyan400,
                                fontFamily: 'Courier',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  Text(
                    'ID de Alerta: ${widget.emergencyId}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                  ValueListenableBuilder<EvidenceCaptureState>(
                    valueListenable: EvidenceCaptureService.instance.state,
                    builder: (context, evidence, _) {
                      if (!evidence.recording && evidence.error == null) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12), border: Border.all(color: evidence.recording ? AppTheme.cyan400 : AppTheme.red600)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [Icon(evidence.recording ? Icons.fiber_manual_record : Icons.warning_amber_rounded, color: evidence.recording ? AppTheme.red600 : AppTheme.orange500, size: 16), const SizedBox(width: 8), Expanded(child: Text(evidence.recording ? 'EVIDENCIA ${evidence.mode.toUpperCase()} EN GRABACIÓN' : 'CAPTURA NO DISPONIBLE', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                            if(evidence.recording) TextButton(onPressed:_stopEvidence,child:const Text('DETENER',style:TextStyle(color:AppTheme.cyan400,fontWeight:FontWeight.bold)))
                            else if(_storage.evidenceMode!='none') TextButton(onPressed:()=>EvidenceCaptureService.instance.start(widget.emergencyId,_storage.evidenceMode),child:const Text('REINTENTAR',style:TextStyle(color:AppTheme.cyan400,fontWeight:FontWeight.bold)))
                          ]),
                          if(evidence.cameraController!=null && evidence.cameraController!.value.isInitialized) Padding(padding:const EdgeInsets.only(top:8),child:SizedBox(height:110,width:160,child:ClipRRect(borderRadius:BorderRadius.circular(8),child:CameraPreview(evidence.cameraController!)))),
                          if(evidence.error!=null) Text(evidence.error!,style:const TextStyle(color:Colors.orangeAccent,fontSize:11)),
                        ]),
                      );
                    },
                  ),
                  if (_operatorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.cyan400.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppTheme.cyan400.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.forum_rounded,
                            color: AppTheme.cyan400,
                            size: 16,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _operatorMessage!,
                              style: const TextStyle(
                                color: AppTheme.cyan400,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 4. Panel Inferior (Acciones)
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Botón Centrar
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FloatingActionButton.small(
                    onPressed: _centerMap,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white24),
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.security,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'ESTADO DEL SISTEMA',
                                      style: TextStyle(
                                        color: Colors.white38,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _currentStatus,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981), // Emerald Green
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  _connectivity.emit(
                                    'mobile_reinforcements_request',
                                    {
                                      'emergencyId': widget.emergencyId,
                                      'message':
                                          'S.O.S - SOLICITANDO REFUERZOS EN EL LUGAR',
                                    },
                                  );
                                  GlassToast.show(
                                    context,
                                    'Solicitud de Refuerzos Enviada',
                                    color: AppTheme.blue600,
                                    icon: Icons.local_police_rounded,
                                  );
                                },
                                child: const Center(
                                  child: Text(
                                    'REFORZAR ALERTA',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.fuchsia500, AppTheme.red600],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.fuchsia500.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _showDeactivationModal,
                                child: const Center(
                                  child: Text(
                                    'DESACTIVAR ALERTA',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _AnimatedGlow extends StatefulWidget {
  final Color color;
  const _AnimatedGlow({required this.color});

  @override
  State<_AnimatedGlow> createState() => _AnimatedGlowState();
}

class _AnimatedGlowState extends State<_AnimatedGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 300 + (50 * _controller.value),
          height: 300 + (50 * _controller.value),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.05 + (0.05 * _controller.value)),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
            child: Container(color: Colors.transparent),
          ),
        );
      },
    );
  }
}

class _ShimmerWidget extends StatefulWidget {
  final Widget child;
  const _ShimmerWidget({required this.child});

  @override
  State<_ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<_ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Colors.white,
                Colors.white54,
                Colors.white,
              ],
              stops: [
                _controller.value - 0.2,
                _controller.value,
                _controller.value + 0.2,
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}
