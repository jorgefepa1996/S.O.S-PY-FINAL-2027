import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:permission_handler/permission_handler.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../services/permission_service.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import 'panic_home_screen.dart';
import 'login_screen.dart';

// ─── MAIN SCREEN ─────────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final _permissionService = PermissionService();
  int _currentPage = 0;
  List<bool> _summaryVisible = List.filled(4, false);

  // Permission statuses
  final Map<String, bool> _granted = {
    'location': false,
    'notification': false,
    'accessibility': false,
    'battery': false,
  };
  final Map<String, bool> _loading = {};

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Unified accent — subtle cyan
  static const _accent = AppTheme.cyan400;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
    _checkExistingPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fadeController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkExistingPermissions();
    }
  }

  Future<void> _checkExistingPermissions() async {
    final s = await _permissionService.checkAllPermissions();
    final acc = await _permissionService.isAccessibilityServiceEnabled();
    if (!mounted) return;
    setState(() {
      _granted['location'] = s['location']?.isGranted ?? false;
      _granted['notification'] = s['notification']?.isGranted ?? false;
      _granted['battery'] = s['battery']?.isGranted ?? false;
      _granted['accessibility'] = acc;
    });
  }

  // ─── BUILD ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommandCenterBackground(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildWelcomeSlide(),
                    _buildPermissionsSlide(),
                    _buildSummarySlide(),
                  ],
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── SLIDE 0 — WELCOME ──────────────────────────────────────────────────

  Widget _buildWelcomeSlide() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _accent.withOpacity(0.12),
                  blurRadius: 60,
                  spreadRadius: 20,
                ),
              ],
            ),
            child: Image.asset(
              'assets/logo_v3.png',
              height: 110,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 36),
          const Text(
            'EMERGENCY\nRESPONSE SYSTEM',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          _chip('Protección Inteligente'),
          const SizedBox(height: 18),
          Text(
            'Tu seguridad es nuestra prioridad.\nConfiguremos tu dispositivo en unos pasos.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.4),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ─── SLIDE 1 — ALL PERMISSIONS ──────────────────────────────────────────

  Widget _buildPermissionsSlide() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'CONFIGURACIÓN',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          _chip('Permisos del sistema'),
          const SizedBox(height: 24),
          // ── Permission cards ──
          _permissionTile(
            key: 'location',
            icon: Icons.my_location_rounded,
            title: 'Ubicación GPS',
            desc: 'Rastreo en todo momento',
          ),
          _permissionTile(
            key: 'notification',
            icon: Icons.notifications_active_rounded,
            title: 'Notificaciones',
            desc: 'Alertas críticas de la central',
          ),
          _permissionTile(
            key: 'accessibility',
            icon: Icons.power_settings_new_rounded,
            title: 'Botones Físicos',
            desc: 'Activación por volumen',
          ),
          _permissionTile(
            key: 'system',
            icon: Icons.settings_suggest_rounded,
            title: 'Optimización',
            desc: 'Permitir actividad en segundo plano',
            isComposite: true,
          ),
        ],
      ),
    );
  }

  Widget _permissionTile({
    required String key,
    required IconData icon,
    required String title,
    required String desc,
    bool isComposite = false,
  }) {
    final bool ok = isComposite ? (_granted['battery'] == true) : (_granted[key] == true);
    final bool busy = _loading[key] == true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: ok
                    ? Colors.greenAccent.withOpacity(0.15)
                    : Colors.white.withOpacity(0.06),
              ),
            ),
            child: ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (ok ? Colors.greenAccent : _accent).withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20,
                    color: ok ? Colors.greenAccent : _accent),
              ),
              title: Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              subtitle: Text(desc,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.35), fontSize: 11)),
              trailing: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _accent))
                  : ok
                      ? const Icon(Icons.check_circle_rounded,
                          color: Colors.greenAccent, size: 22)
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: _accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: _accent.withOpacity(0.2)),
                          ),
                          child: const Text('ACTIVAR',
                              style: TextStyle(
                                  color: _accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1)),
                        ),
              onTap: ok || busy ? null : () => _handlePermission(key),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySlide() {
    final items = [
      _SI('GPS', Icons.my_location_rounded, _granted['location'] == true),
      _SI('Notificaciones', Icons.notifications_active_rounded,
          _granted['notification'] == true),
      _SI('Botones', Icons.power_settings_new_rounded,
          _granted['accessibility'] == true),
      _SI('Batería', Icons.battery_saver_rounded,
          _granted['battery'] == true),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_rounded, size: 56, color: AppTheme.cyan400),
          const SizedBox(height: 20),
          const Text(
            '¡TODO LISTO!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          _chip('Sistema configurado'),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  children: items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final i = entry.value;
                    final isVisible = _summaryVisible[index];
                    return AnimatedOpacity(
                      opacity: isVisible ? 1.0 : 0.0,
                      duration: const Duration(seconds: 1),
                      curve: Curves.easeOut,
                      child: AnimatedSlide(
                        offset: isVisible ? Offset.zero : const Offset(0, 0.2),
                        duration: const Duration(seconds: 1),
                        curve: Curves.easeOutCubic,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Icon(i.icon, size: 16,
                                  color: i.ok
                                      ? AppTheme.cyan400
                                      : Colors.white24),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Text(i.label,
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13))),
                              i.ok 
                                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                                : const Text('—', style: TextStyle(color: Colors.white24, fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Puedes ajustar estos permisos después\nen Configuración del Sistema.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.25),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ─── SHARED ─────────────────────────────────────────────────────────────

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withOpacity(0.12)),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _accent.withOpacity(0.8),
              letterSpacing: 1)),
    );
  }

  // ─── BOTTOM BAR ─────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final isLast = _currentPage == 2;

    return Container(
      padding: const EdgeInsets.fromLTRB(32, 12, 32, 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: List.generate(3, (i) {
              final active = _currentPage == i;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? _accent : Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: false,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        if (isLast) {
                          _finishOnboarding();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(26),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: _accent.withOpacity(0.15)),
                        ),
                        child: Text(
                          isLast ? 'COMENZAR' : 'SIGUIENTE',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── PERMISSION HANDLER ─────────────────────────────────────────────────

  Future<void> _handlePermission(String key) async {
    setState(() => _loading[key] = true);

    try {
      switch (key) {
        case 'location':
          var status = await _permissionService.requestLocationPermission();
          if (status.isGranted) {
            status = await Permission.locationAlways.request();
          }
          _granted['location'] = status.isGranted;
          break;


        case 'notification':
          final s = await _permissionService.requestNotificationPermission();
          _granted['notification'] = s.isGranted;
          break;

        case 'accessibility':
          await _permissionService.requestAccessibilityPermission();
          await Future.delayed(const Duration(seconds: 2));
          _granted['accessibility'] =
              await _permissionService.isAccessibilityServiceEnabled();
          break;

        case 'system':
          final b =
              await _permissionService.requestBatteryOptimizationExemption();
          _granted['battery'] = b.isGranted;
          break;
      }
    } catch (e) {
      debugPrint('Permission error ($key): $e');
    }

    if (mounted) setState(() => _loading[key] = false);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });

    // Lógica escalonada para el summary (slide 4 / index 3)
    if (index == 2) {
      setState(() => _summaryVisible = List.filled(4, false));
      for (int i = 0; i < 6; i++) {
        Future.delayed(Duration(milliseconds: 600 + (i * 500)), () {
          if (mounted && _currentPage == 3) {
            setState(() => _summaryVisible[i] = true);
          }
        });
      }
    } else {
      setState(() => _summaryVisible = List.filled(4, false));
    }

    _fadeController.reset();
    _fadeController.forward();
  }

  // ─── FINISH ─────────────────────────────────────────────────────────────

  void _finishOnboarding() async {
    final storage = StorageService();
    final auth = AuthService();
    await storage.setFirstRun(false);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              auth.isLoggedIn ? const PanicHomeScreen() : const LoginScreen(),
          transitionsBuilder: (_, a, __, c) =>
              FadeTransition(opacity: a, child: c),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }
}

// ─── SUMMARY ITEM ───────────────────────────────────────────────────────────

class _SI {
  final String label;
  final IconData icon;
  final bool ok;
  const _SI(this.label, this.icon, this.ok);
}
