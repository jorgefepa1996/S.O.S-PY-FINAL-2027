import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/connectivity_service.dart';
import '../services/storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

import '../services/permission_service.dart';
import '../screens/permission_settings_screen.dart';

class StatusCard extends StatefulWidget {
  const StatusCard({super.key});

  @override
  State<StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<StatusCard> {
  final _permissionService = PermissionService();

  // Optimización: Cachear datos del perfil para evitar jsonDecode en build()
  String _userName = 'Usuario';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    await _permissionService.checkAllPermissions();
    await _permissionService.isBatteryOptimizationIgnored();
    await _permissionService.isLocationServiceEnabled();
    
    // Cargar perfil una vez
    final storage = StorageService();
    final profileJson = storage.userProfile;
    final user = FirebaseAuth.instance.currentUser;
    String name = 'Usuario';
    String email = user?.email ?? '';

    if (profileJson != null) {
      try {
        final profile = jsonDecode(profileJson);
        name = profile['fullName'] ?? 'Usuario';
        if (email.isEmpty) email = profile['email'] ?? '';
      } catch (_) {
        // En silencio
      }
    }

    if (mounted) {
      setState(() {
        _userName = name;
        _userEmail = email;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.blue400.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.blue400.withValues(alpha: 0.1),
                            ),
                          ),
                          child: const Icon(
                            Icons.radar_rounded,
                            color: AppTheme.blue400,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BIENVENIDO,',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                _userName.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _userEmail,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: StreamBuilder<bool>(
                        stream: ConnectivityService().connectionStream,
                        initialData: ConnectivityService().isConnected,
                        builder: (context, snapshot) {
                          final connected = snapshot.data ?? false;
                          return Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: connected ? Colors.greenAccent : Colors.redAccent,
                              boxShadow: [
                                BoxShadow(
                                  color: (connected
                                          ? Colors.greenAccent
                                          : Colors.redAccent)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PermissionSettingsScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.blue600.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.blue400.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: AppTheme.blue400, size: 16),
                        const SizedBox(width: 8),
                        const Text(
                          'ESTADO DEL SISTEMA',
                          style: TextStyle(
                            color: AppTheme.blue400,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppTheme.blue400.withValues(alpha: 0.5),
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
