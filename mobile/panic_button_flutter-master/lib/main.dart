import 'dart:async';
import 'dart:developer' as dev;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

import 'app_navigator.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/panic_home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/background_service.dart' as bg;
import 'services/config_service.dart';
import 'services/connectivity_service.dart';
import 'services/fcm_service.dart';
import 'services/firebase_startup_policy.dart';
import 'services/home_controller.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  dev.log("Handling a background message: ${message.messageId}");
  if (message.notification != null) {
    debugPrint("Background notification: ${message.notification?.title}");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar primero la preferencia persistida para decidir si corresponde
  // inicializar Firebase. La demo debe arrancar sin depender del proyecto
  // Firebase institucional ni registrar su handler de notificaciones.
  final storage = StorageService();
  await storage.init();

  try {
    await initializeFirebaseForCitizenMode(
      isSimulationMode: storage.isSimulationMode,
      initialize: () async {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      },
      registerBackgroundHandler: () =>
          FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler),
    );
  } catch (error, stackTrace) {
    debugPrint("Firebase initialization error: $error");
    dev.log('Firebase initialization failed', error: error, stackTrace: stackTrace);
  }

  ConfigService().init();

  runApp(PanicButtonApp(storage: storage));

  // Notificaciones, conectividad, servicio foreground, sensores y FCM se
  // inicializan después de entregar la interfaz. Cada bloque falla de forma
  // independiente para que un plugin no impida iniciar los demás.
  unawaited(_initializeRuntimeServices(storage));
}

Future<void> _initializeRuntimeServices(StorageService storage) async {
  // En modo demo no iniciar conectividad, FCM, sensores ni servicios de fondo:
  // la cuenta y sus acciones permanecen locales y aisladas.
  if (storage.isSimulationMode) return;

  try {
    await NotificationService().init(requestPermission: !storage.isFirstRun);
  } catch (error, stackTrace) {
    debugPrint('Notification initialization failed: $error');
    dev.log('Notification initialization failed', error: error, stackTrace: stackTrace);
  }

  try {
    ConnectivityService().connect();
  } catch (error, stackTrace) {
    debugPrint('Connectivity initialization failed: $error');
    dev.log('Connectivity initialization failed', error: error, stackTrace: stackTrace);
  }

  try {
    await bg.BackgroundService().initialize();
  } catch (error, stackTrace) {
    debugPrint('Background service initialization failed: $error');
    dev.log('Background service initialization failed', error: error, stackTrace: stackTrace);
  }

  try {
    HomeController().init();
  } catch (error, stackTrace) {
    debugPrint('Home controller initialization failed: $error');
    dev.log('Home controller initialization failed', error: error, stackTrace: stackTrace);
  }

  if (FirebaseAuth.instance.currentUser != null) {
    try {
      await FCMService().initialize();
    } catch (error, stackTrace) {
      debugPrint('FCM initialization failed: $error');
      dev.log('FCM initialization failed', error: error, stackTrace: stackTrace);
    }

    try {
      await FlutterBackgroundService().startService();
    } catch (error, stackTrace) {
      debugPrint('Background monitoring start failed: $error');
      dev.log('Background monitoring start failed', error: error, stackTrace: stackTrace);
    }

    try {
      await AuthService().syncProfile();
    } catch (error, stackTrace) {
      debugPrint('Profile synchronization failed: $error');
      dev.log('Profile synchronization failed', error: error, stackTrace: stackTrace);
    }
  }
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
