import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/home_controller.dart';
import '../services/connectivity_service.dart';
import '../widgets/glass_toast.dart';
import '../widgets/pulse_marker.dart';

class TrackingSettingsScreen extends StatefulWidget {
  const TrackingSettingsScreen({super.key});

  @override
  State<TrackingSettingsScreen> createState() => _TrackingSettingsScreenState();
}

class _TrackingSettingsScreenState extends State<TrackingSettingsScreen> {
  Position? _currentPosition;
  late final MapController _mapController;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription? _statusSubscription;
  bool _isLoading = true;

  final _homeController = HomeController();
  final _connectivity = ConnectivityService();

  String _currentStatus = 'SISTEMA OPERATIVO';
  String _statusMessage = 'ENVIANDO ALERTA...';
  bool _isEmergencyActive = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _isEmergencyActive = _homeController.isActivated;
    if (_isEmergencyActive) {
      _currentStatus = 'SISTEMA';
      _statusMessage = 'ENVIANDO ALERTA...';
    }
    _initLocation();
    _initEmergencyListener();
  }

  void _initEmergencyListener() {
    _statusSubscription = _connectivity.statusStream.listen((data) {
      if (mounted) {
        setState(() {
          _isEmergencyActive = _homeController.isActivated;
          _currentStatus = 'SISTEMA';
          _statusMessage = data['message'] ?? 'ENVIANDO ALERTA...';
        });

        GlassToast.show(
          context,
          'ESTADO: $_currentStatus',
          color: _isEmergencyActive ? AppTheme.red600 : AppTheme.cyan400,
          icon: _isEmergencyActive
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline,
        );
      }
    });
  }

  Future<void> _initLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
        });
      }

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
            }
          });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _statusSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _centerMap() {
    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        16,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Mapa
          if (_currentPosition != null)
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                ),
                initialZoom: 15,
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
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      radius: 100,
                      useRadiusInMeter: true,
                      color:
                          (_isEmergencyActive
                                  ? AppTheme.red600
                                  : AppTheme.cyan400)
                              .withOpacity(0.1),
                      borderColor:
                          (_isEmergencyActive
                                  ? AppTheme.red600
                                  : AppTheme.cyan400)
                              .withOpacity(0.3),
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      width: 80,
                      height: 80,
                      child: PulseMarker(
                        color: _isEmergencyActive
                            ? AppTheme.red600
                            : AppTheme.cyan400,
                      ),
                    ),
                  ],
                ),
              ],
            )
          else
            CommandCenterBackground(
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator(color: AppTheme.cyan400)
                    : const Text(
                        'UBICACIÓN NO DISPONIBLE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

          // 2. Overlay de Gradiente Superior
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
                    AppTheme.slate950.withOpacity(0.8),
                    AppTheme.slate950.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          // 3. Header Dinámico (Unificado)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: _isEmergencyActive
                    ? Column(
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
                                ],
                              ),
                              _buildStatusIndicator(),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'TRANSMITIENDO UBICACIÓN...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'MAPA EN VIVO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          _buildStatusIndicator(),
                        ],
                      ),
              ),
            ),
          ),

          // 4. Panel Inferior Táctico (Unificado)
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
                    backgroundColor: Colors.white.withOpacity(0.2),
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
                        color: Colors.white.withOpacity(0.05),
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
                                  color:
                                      (_isEmergencyActive
                                              ? Colors.white
                                              : AppTheme.cyan400)
                                          .withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _isEmergencyActive
                                      ? Icons.security
                                      : Icons.shield_moon_outlined,
                                  color: _isEmergencyActive
                                      ? Colors.white
                                      : AppTheme.cyan400,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isEmergencyActive
                                          ? 'ESTADO DEL SISTEMA'
                                          : 'PROTECCIÓN ACTIVA',
                                      style: TextStyle(
                                        color: _isEmergencyActive
                                            ? Colors.white38
                                            : AppTheme.cyan400.withOpacity(0.6),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _isEmergencyActive
                                          ? _statusMessage.toUpperCase()
                                          : 'SISTEMA OPERATIVO',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_isEmergencyActive) ...[
                            const SizedBox(height: 20),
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
                                    final emergencyId =
                                        _homeController.currentEmergencyId;
                                    if (emergencyId != null) {
                                      _connectivity.emit(
                                        'mobile_reinforcements_request',
                                        {
                                          'emergencyId': emergencyId,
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
                                    }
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
                                  colors: [
                                    AppTheme.fuchsia500,
                                    AppTheme.red600,
                                  ],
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
                                  onTap: () =>
                                      _homeController.deactivateEmergency(),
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

  Widget _buildStatusIndicator() {
    return StreamBuilder<bool>(
      stream: _connectivity.connectionStream,
      initialData: _connectivity.isConnected,
      builder: (context, snapshot) {
        final connected = snapshot.data ?? false;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: connected ? AppTheme.cyan400 : AppTheme.red600,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: connected ? AppTheme.cyan400 : AppTheme.red600,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                connected ? 'SYNC OK' : 'OFFLINE',
                style: TextStyle(
                  color: connected ? AppTheme.cyan400 : AppTheme.red600,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
