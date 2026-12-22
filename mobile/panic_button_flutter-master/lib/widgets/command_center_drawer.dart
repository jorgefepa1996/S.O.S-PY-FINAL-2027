import 'dart:ui';
import 'dart:convert';
import '../screens/history_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/tracking_settings_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/privacy_security_screen.dart';
import '../screens/permission_settings_screen.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'package:flutter/material.dart';
import '../theme.dart';


class CommandCenterDrawer extends StatelessWidget {
  const CommandCenterDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        children: [
          // Glass Background con Gradiente Sutil
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.slate950.withOpacity(0.95),
                    AppTheme.slate900.withOpacity(0.85),
                  ],
                ),
                border: const Border(
                  right: BorderSide(color: Colors.white10, width: 1),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header del Drawer con Nuevo Logo
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/logo_v3.png',
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 16),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'EMERGENCY RESPONSE',
                            style: TextStyle(
                              color: Color(0xFF94A3B8), // Blue-grey color like in the image
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            'SYSTEM',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(color: Colors.white10, indent: 24, endIndent: 24),

                // Items del Menu
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    children: [
                      _buildDrawerItem(
                        context,
                        icon: Icons.dashboard_outlined,
                        title: 'Panel Principal',
                        isSelected: true,
                        onTap: () => Navigator.pop(context),
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.map_outlined,
                        title: 'Mapa en Vivo',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const TrackingSettingsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.history_rounded,
                        title: 'Historial de Alertas',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.people_outline_rounded,
                        title: 'Contactos de Emergencia',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ContactsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          'PREFERENCIAS',
                          style: TextStyle(
                            color: Colors.white24,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.person_outline_rounded,
                        title: 'Mi Perfil',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.settings_outlined,
                        title: 'Configuración',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.shield_outlined,
                        title: 'Privacidad y Seguridad',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PrivacySecurityScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerItem(
                        context,
                        icon: Icons.health_and_safety_outlined,
                        title: 'Estado del Sistema',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PermissionSettingsScreen(),
                            ),
                          );
                        },
                      ),

                    ],
                  ),
                ),

                // Footer (User Profile Info)
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Builder(
                    builder: (context) {
                      final storage = AuthService().isLoggedIn
                          ? StorageService()
                          : null;
                      String userName = 'Invitado';

                      if (storage != null && storage.userProfile != null) {
                        try {
                          final profile = jsonDecode(storage.userProfile!);
                          userName = profile['fullName'] ?? 'Usuario';
                        } catch (_) {}
                      }

                      return Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.blue400,
                                width: 1,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: AppTheme.blue600,
                              child: Icon(
                                Icons.person,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () async {
                              await AuthService().logout();
                              if (context.mounted) {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/login',
                                  (route) => false,
                                );
                              }
                            },
                            child: Icon(
                              Icons.logout_rounded,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 18,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: isSelected
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              border: Border.all(color: Colors.white10),
            )
          : null,
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.cyan400 : Colors.white38,
          size: 24,
          shadows: isSelected
              ? [
                  Shadow(
                    color: AppTheme.cyan400.withOpacity(0.5),
                    blurRadius: 10,
                  )
                ]
              : null,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white38,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        trailing: isSelected
            ? const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.cyan400,
                size: 18,
              )
            : null,
      ),
    );
  }
}
