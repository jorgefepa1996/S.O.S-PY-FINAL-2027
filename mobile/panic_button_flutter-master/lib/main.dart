import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'dart:developer' as dev;
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/connectivity_service.dart';
import 'services/background_service.dart' as bg;
import 'services/home_controller.dart';
import 'firebase_options.dart';
import 'services/fcm_service.dart';
import 'services/config_service.dart';
import 'app_navigator.dart'; // Importar la clave compartida
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile_screen.dart';
import 'theme.dart';

import 'screens/panic_home_screen.dart';
import 'screens/splash_screen.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

// Handler para mensajes en segundo plano (debe ser una función top-level o static)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Asegurar que Firebase esté inicializado
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Si necesitamos mostrar una notificación manual desde el background (para data-only messages)
  // podemos inicializar y usar NotificationService aquí.
  dev.log("Handling a background message: ${message.messageId}");
  if (message.notification != null) {
    debugPrint("Background notification: ${message.notification?.title}");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Configurar el background handler de FCM
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint("Firebase initialization error: $e");
    // Si no está configurado, la app podría fallar pero intentamos continuar para desarrollo
  }

  // Inicializar Persistencia
  final storage = StorageService();
  await storage.init();

  // Inicializar Configuración Global (Offline/Firebase)
  ConfigService().init();

  // Inicializar Servicio de Notificaciones Locales (Crea canales en Android)
  // Solo solicitamos permiso aquí si ya pasó el onboarding.
  await NotificationService().init(requestPermission: !storage.isFirstRun);

  // Inicializar Conectividad
  ConnectivityService().connect();

  // Inicializar Background Service
  await bg.BackgroundService().initialize();

  // Solo solicitar permisos automáticamente si el usuario ya completó el onboarding.
  // Para usuarios nuevos, los permisos se piden paso a paso en el onboarding.
  if (!storage.isFirstRun) {
  }

  // Inicializar HomeController global (también inicia el ShakeDetector)
  HomeController().init();

  // ── PUENTE DE BOTONES FÍSICOS ──────────────────────────────────────────────
  // MainActivity envía al MethodChannel del engine PRINCIPAL (este isolate).
  // Llamamos directamente a HomeController para activar la emergencia.
  const physicalButtonChannel = MethodChannel(
    'com.example.panic_button_flutter/physical_buttons',
  );
  physicalButtonChannel.setMethodCallHandler((call) async {
    if (call.method == 'onPhysicalButtonTrigger') {
      final trigger = call.arguments?['trigger'] ?? 'physical_button';
      // Notificamos al background service para asegurar que él gestione el inicio/refuerzo
      FlutterBackgroundService().invoke('internal_physical_trigger', {'trigger': trigger});
      // El isolate principal NO debe llamar a handlePanic aquí porque genera un ID duplicado (EMG_ vs EMG_BG_).
      // En su lugar, el isolate principal simplemente debe cargar el estado desde Storage 
      // una vez que el servicio de fondo lo haya establecido.
    }
  });

  // Inicializar FCM y Sincronizar Perfil si el usuario ya está logueado
  if (FirebaseAuth.instance.currentUser != null) {
    FCMService().initialize();
    // Iniciar el servicio de fondo para monitoreo de sacudidas constante
    FlutterBackgroundService().startService();
    // Sincronización silenciosa del perfil para asegurar datos actualizados (Drawer, etc)
    AuthService().syncProfile();
  }

  runApp(PanicButtonApp(storage: storage));
}

class PanicButtonApp extends StatelessWidget {
  final StorageService storage;
  const PanicButtonApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      title: 'S.O.S.PY · Emergencias Ciudadanas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const PanicHomeScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
