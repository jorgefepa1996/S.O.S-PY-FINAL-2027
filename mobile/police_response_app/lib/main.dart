import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'police_outbox.dart';
import 'police_api_client.dart';
import 'police_background_tracking.dart';
import 'police_server_config.dart';
import 'police_session.dart';
import 'police_demo_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // El arranque no inicializa Firebase, FCM, GPS ni Socket.IO.
  // Esos servicios solo se preparan cuando el usuario elige acceso institucional.
  runApp(const PoliceApp());
}

class PoliceApp extends StatelessWidget {
  const PoliceApp({super.key, this.startupError});
  final String? startupError;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'S.O.S-PY · 911 Policía Nacional del Paraguay',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff123b5d),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: startupError == null
        ? const PoliceEntryScreen()
        : PoliceStartupBlocked(message: startupError!),
  );
}

class PoliceEntryScreen extends StatefulWidget {
  const PoliceEntryScreen({super.key});
  @override
  State<PoliceEntryScreen> createState() => _PoliceEntryScreenState();
}

class _PoliceEntryScreenState extends State<PoliceEntryScreen> {
  bool _openingInstitutional = false;
  String? _error;

  Future<void> _openInstitutionalAccess() async {
    setState(() { _openingInstitutional = true; _error = null; });
    try {
      await Firebase.initializeApp();
      await PoliceBackgroundTracking.initialize();
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PoliceLogin()),
      );
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PoliceStartupBlocked(
            message: 'Firebase institucional no está configurado. Se requiere la configuración oficial antes de iniciar sesión.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingInstitutional = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S.O.S-PY · 911 Policía Nacional del Paraguay')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_police, size: 72),
              const SizedBox(height: 20),
              Text('Acceso a S.O.S-PY', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              const Text(
                'Elija un entorno. La demostración utiliza cuentas ficticias locales y no se conecta a los servicios institucionales.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _openingInstitutional ? null : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PoliceDemoAuthScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.science_outlined),
                  label: const Text('ENTRAR EN MODO DEMOSTRACIÓN'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openingInstitutional ? null : _openInstitutionalAccess,
                  icon: const Icon(Icons.lock_outline),
                  label: Text(_openingInstitutional ? 'Preparando acceso…' : 'ACCESO INSTITUCIONAL'),
                ),
              ),
              if (_error != null) Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class PoliceStartupBlocked extends StatelessWidget {
  const PoliceStartupBlocked({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S.O.S-PY · 911 Policía Nacional del Paraguay')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 64),
              const SizedBox(height: 18),
              Text('Configuración institucional pendiente',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const Text(
                'El acceso institucional permanece bloqueado hasta recibir la configuración oficial. El modo demo funciona por separado y no utiliza credenciales institucionales.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class PoliceLogin extends StatefulWidget { const PoliceLogin({super.key}); @override State<PoliceLogin> createState()=>_PoliceLoginState(); }
class _PoliceLoginState extends State<PoliceLogin> {
  final PoliceSession session = PoliceSession();
  final email=TextEditingController(), password=TextEditingController();
  bool busy=false; String? error;
  @override void dispose(){email.dispose();password.dispose();super.dispose();}
  Future<void> login() async {
    final endpoint = PoliceServerConfig.configuredUri;
    if (endpoint == null) { setState(() => error = 'Servidor institucional no provisionado o no autorizado. La aplicación permanece bloqueada por seguridad.'); return; }
    setState(() { busy = true; error = null; });
    try {
      if (session.currentUser == null) {
        await session.signIn(email: email.text.trim(), password: password.text);
      }
      if (!mounted) return; Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(_)=>PoliceHome(baseUrl:endpoint.origin)));
    } on FirebaseAuthException catch(e) { setState(()=>error=e.message ?? 'No se pudo iniciar sesión'); }
    catch(e) { setState(()=>error='Error de autenticación: $e'); }
    finally { if(mounted) setState(()=>busy=false); }
  }
  Future<void> changeAgent() async {
    setState(() { busy = true; error = null; });
    try {
      await session.signOut();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => error = 'No se pudo cerrar la sesión actual: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override Widget build(BuildContext context){final hasSession=session.currentUser!=null;return Scaffold(appBar:AppBar(title:const Text('S.O.S-PY · 911 Policía Nacional del Paraguay')),body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.local_police,size:64),const SizedBox(height:18),if(PoliceServerConfig.configuredUri==null)const Text('Servidor institucional no configurado. Esta versión no permite introducir servidores manualmente.'),if(!hasSession)...[TextField(controller:email,decoration:const InputDecoration(labelText:'Correo institucional')),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Contraseña'))]else const Text('Sesión institucional conservada.'),if(error!=null) Padding(padding:const EdgeInsets.all(8),child:Text(error!,style:const TextStyle(color:Colors.redAccent))),const SizedBox(height:16),FilledButton(onPressed:busy||PoliceServerConfig.configuredUri==null?null:login,child:Text(busy?'Conectando…':hasSession?'Continuar con sesión':'Ingresar')),if(hasSession)TextButton(onPressed:busy?null:changeAgent,child:const Text('Cerrar sesión y cambiar de agente'))])))));}
}

class PoliceHome extends StatefulWidget { final String baseUrl; const PoliceHome({super.key,required this.baseUrl}); @override State<PoliceHome> createState()=>_PoliceHomeState(); }
class _PoliceHomeState extends State<PoliceHome> with WidgetsBindingObserver {
  final PoliceSession session = PoliceSession();
  final outbox = PoliceOutbox();
  late PoliceApiClient api;
  PoliceOutboxScope get _outboxScope {
    return PoliceOutboxScope(uid: session.requireUid(), serverOrigin: base);
  }
  bool _flushing=false;
  StreamSubscription<User?>? _sessionSubscription;
  String? _sessionUid;
  bool _invalidatingSession=false;
  Future<void> _sessionInvalidationQueue=Future<void>.value();
  String base=''; String? _pushToken; bool _pushTokenRegistered=false; StreamSubscription<String>? _pushTokenSubscription; StreamSubscription<RemoteMessage>? _foregroundPushSubscription; StreamSubscription<RemoteMessage>? _openedPushSubscription; Map<String,dynamic>? unit; List<dynamic> assignments=[]; String? error; bool loading=false; Timer? timer; bool tracking=false; IO.Socket? _socket; Timer? _socketRefreshTimer; Timer? _socketReconnectTimer; bool realtimeConnected=false; bool _connectingRealtime=false; 
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);base=widget.baseUrl; api=PoliceApiClient(baseUrl:base, session:session); _sessionUid=session.currentUser?.uid; _sessionSubscription=session.changes.listen(_onSessionChanged); _load(); _flushOutbox(); _syncTrackingState(); _initPushNotifications(); _connectRealtime(); _socketRefreshTimer=Timer.periodic(const Duration(minutes:50),(_)=>_connectRealtime()); _socketReconnectTimer=Timer.periodic(const Duration(seconds:30),(_){if(!realtimeConnected&&_socket==null)_connectRealtime();}); timer=Timer.periodic(const Duration(seconds:20),(_){_load(silent:true);_flushOutbox();_syncTrackingState();if(_pushToken!=null&&!_pushTokenRegistered)_registerPushToken(_pushToken!);});}
  @override void dispose(){_sessionSubscription?.cancel();timer?.cancel();_socketRefreshTimer?.cancel();_socketReconnectTimer?.cancel();_socket?.disconnect();_socket?.dispose();_pushTokenSubscription?.cancel();_foregroundPushSubscription?.cancel();_openedPushSubscription?.cancel();api.close();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed){_syncTrackingState();_load(silent:true);_connectRealtime();}}
  void _onSessionChanged(User? user) {
    final nextUid = user?.uid;
    if (_sessionUid == nextUid) return;
    final previousUid = _sessionUid;
    _sessionUid = nextUid;
    if (previousUid == null) {
      if (nextUid != null) {
        if (_invalidatingSession) {
          _sessionInvalidationQueue = _sessionInvalidationQueue.then((_) async {
            if (mounted &&
                !_invalidatingSession &&
                session.currentUser?.uid == nextUid) {
              _activateSessionResources();
            }
          });
        } else {
          _activateSessionResources();
        }
      }
      return;
    }
    _sessionInvalidationQueue = _sessionInvalidationQueue.then(
      (_) => _invalidateSession(previousUid, nextUid),
    );
  }

  Future<void> _invalidateSession(String previousUid, String? nextUid) async {
    _invalidatingSession = true;
    _flushing = true;
    timer?.cancel();
    _socketRefreshTimer?.cancel();
    _socketReconnectTimer?.cancel();
    final socket = _socket;
    _socket = null;
    socket?.disconnect();
    socket?.dispose();
    if (mounted) {
      setState(() {
        realtimeConnected = false;
        unit = null;
        assignments = [];
        tracking = false;
        _pushTokenRegistered = false;
        error = nextUid == null
            ? 'La sesión del agente finalizó. Inicie sesión nuevamente.'
            : 'La identidad del agente cambió; actualizando recursos operativos.';
      });
    }
    try {
      await PoliceBackgroundTracking.stop();
      // La cola permanece aislada por UID + servidor. No se elimina al cerrar
      // sesión: las acciones pendientes no deben perderse ni migrarse a otro agente.
    } catch (e) {
      debugPrint('No se pudieron invalidar todos los recursos de la sesión anterior: $e');
    } finally {
      _flushing = false;
      _invalidatingSession = false;
    }
    if (!mounted || session.currentUser?.uid != nextUid) return;
    if (nextUid == null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PoliceLogin()),
        (_) => false,
      );
      return;
    }
    _activateSessionResources();
  }

  void _activateSessionResources() {
    if (!mounted || _invalidatingSession || session.currentUser == null) return;
    timer?.cancel();
    _socketRefreshTimer?.cancel();
    _socketReconnectTimer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 20), (_) {
      _load(silent: true);
      _flushOutbox();
      _syncTrackingState();
      if (_pushToken != null && !_pushTokenRegistered) _registerPushToken(_pushToken!);
    });
    _socketRefreshTimer = Timer.periodic(
      const Duration(minutes: 50), (_) => _connectRealtime(),
    );
    _socketReconnectTimer = Timer.periodic(
      const Duration(seconds: 30), (_) {
        if (!realtimeConnected && _socket == null) _connectRealtime();
      },
    );
    _load(silent: true);
    _connectRealtime();
  }
  Future<void> _syncTrackingState() async {
    final observedUid = session.currentUser?.uid;
    if (_invalidatingSession || observedUid == null) return;
    final running = await PoliceBackgroundTracking.isRunning();
    if (mounted &&
        !_invalidatingSession &&
        session.currentUser?.uid == observedUid &&
        tracking != running) {
      setState(() => tracking = running);
    }
  }
  Future<void> _connectRealtime() async {
    if (_invalidatingSession || _connectingRealtime || base.isEmpty || session.currentUser == null) return;
    _connectingRealtime=true;
    try {
      final connectingUid = session.requireUid();
      final token = await session.requireIdToken(forceRefresh: true);
      if (_invalidatingSession || session.currentUser?.uid != connectingUid) return;
      final previousSocket=_socket;
      _socket=null;
      previousSocket?.disconnect(); previousSocket?.dispose();
      final socket = IO.io('$base/police', IO.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'firebaseIdToken': token})
        .disableAutoConnect()
        .enableReconnection()
        .build());
      _socket = socket;
      bool isCurrentSocket() =>
          identical(_socket, socket) &&
          !_invalidatingSession &&
          session.currentUser?.uid == connectingUid;
      socket.onConnect((_) {
        if (!isCurrentSocket()) return;
        if(mounted)setState(()=>realtimeConnected=true);
        _load(silent:true);
      });
      socket.onDisconnect((_) {
        if (!identical(_socket, socket)) return;
        _socket=null;
        if(mounted)setState(()=>realtimeConnected=false);
      });
      socket.onConnectError((error) {
        if (!isCurrentSocket()) return;
        debugPrint('Canal policial en tiempo real no disponible; continúa el respaldo: $error');
        if(mounted)setState(()=>realtimeConnected=false);
      });
      socket.on('police_connected', (data) {
        if (!isCurrentSocket()) return;

      });
      socket.on('police_assignment_created', (data) {
        if (!isCurrentSocket()) return;

        _load(silent:true);
        if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nueva emergencia asignada al móvil.')));
      });
      socket.on('police_assignment_updated', (data) {
        if (!isCurrentSocket()) return;

        _load(silent:true);
      });
      socket.on('police_unit_status_updated', (data) {
        if (!isCurrentSocket()) return;

        _load(silent:true);
      });
      socket.connect();
    } catch (e) { debugPrint('No se pudo iniciar el canal policial en tiempo real: $e'); if(mounted)setState(()=>realtimeConnected=false); }
    finally {_connectingRealtime=false;}
  }

  Future<void> _initPushNotifications() async {
    try {
      await FirebaseMessaging.instance.requestPermission(alert:true,badge:true,sound:true);
      _pushToken = await FirebaseMessaging.instance.getToken();
      if (_pushToken != null) await _registerPushToken(_pushToken!);
      _pushTokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((token){_pushToken=token;_pushTokenRegistered=false;_registerPushToken(token);});
      _foregroundPushSubscription = FirebaseMessaging.onMessage.listen((message){
        if(!mounted || _invalidatingSession || session.currentUser == null)return;
        _load(silent:true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('El centro de monitoreo envió una nueva comunicación operativa.')));
      });
      _openedPushSubscription = FirebaseMessaging.onMessageOpenedApp.listen((message){
        if (_invalidatingSession || session.currentUser == null) return;
        _load(silent:true);
      });
      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if(initialMessage!=null && mounted && !_invalidatingSession && session.currentUser!=null) {
        _load(silent:true);
      }
    } catch (e) { debugPrint('Notificaciones policiales no configuradas: $e'); }
  }
  Future<void> _registerPushToken(String token) async {
    final registeringUid = session.currentUser?.uid;
    if (_invalidatingSession || registeringUid == null) return;
    try {
      final platform = defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
      await api.request('POST','/api/police/mobile/device-token',body:{'fcmToken':token,'platform':platform});
      if (_invalidatingSession ||
          session.currentUser?.uid != registeringUid ||
          _pushToken != token) {
        _pushTokenRegistered = false;
        return;
      }
      _pushTokenRegistered=true;
    } catch (e) {
      if (session.currentUser?.uid == registeringUid) _pushTokenRegistered=false;
      debugPrint('Registro de token FCM pendiente: $e');
    }
  }
  Future<void> _load({bool silent=false}) async {
    if (_invalidatingSession || session.currentUser == null) return;
    final requestedUid = session.requireUid();
    if(base.isEmpty){if(mounted)setState(()=>error='Configure la URL HTTPS del servidor en el acceso.');return;}
    if(!silent&&mounted)setState(()=>loading=true);
    try { final me=await api.request('GET','/api/police/mobile/me'); final list=await api.request('GET','/api/police/mobile/assignments'); if(!mounted || _invalidatingSession || session.currentUser?.uid != requestedUid)return; setState((){unit=Map<String,dynamic>.from(me['unit']);assignments=List<dynamic>.from(list['assignments']??[]);error=null;}); }
    catch(e){if(mounted && !_invalidatingSession && session.currentUser?.uid == requestedUid)setState(()=>error=e.toString());}
    finally{if(mounted && session.currentUser?.uid == requestedUid)setState(()=>loading=false);}
  }
  Future<bool> _sendOutboxItem(Map<String,dynamic> item) async {
    try { await api.request(item['method'].toString(),item['path'].toString(),body:Map<String,dynamic>.from(item['body'] as Map)); return true; }
    on PoliceApiException catch(e) { if(e.status==400||e.status==404||e.status==409) return false; rethrow; }
  }
  Future<PoliceOutboxResult?> _flushOutbox() async {
    if (_invalidatingSession || _flushing || session.currentUser == null) return null;
    _flushing = true;
    try {
      final result = await outbox.flush(_outboxScope, _sendOutboxItem);
      if (!mounted) return result;
      if (result.sent > 0 || result.discarded > 0 || result.pending > 0) {
        setState(() {});
      }
      if (result.discarded > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Una acción pendiente fue rechazada por el servidor; revise el estado de la emergencia.'),
          ),
        );
      }
      return result;
    } catch (e) {
      debugPrint('Cola offline policial bloqueada para evitar pérdida de acciones: $e');
      if (mounted && !_invalidatingSession && session.currentUser != null) {
        setState(() => error = 'La cola de operaciones pendientes requiere revisión; no se eliminaron sus registros.');
      }
      return null;
    } finally {
      _flushing = false;
    }
  }
  Future<void> _action(String path,{String method='POST',Map<String,dynamic>? body}) async {
    if (_invalidatingSession || session.currentUser == null) return;
    final actionUid = session.requireUid();
    try {
      await outbox.enqueueAction(_outboxScope,method,path,body??{});
    } catch (e) {
      debugPrint('No se pudo persistir la acción policial localmente: $e');
      if (mounted && session.currentUser?.uid == actionUid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content:Text('No se pudo guardar la acción en el dispositivo; no se envió al servidor.')),
        );
      }
      return;
    }
    if (_invalidatingSession || session.currentUser?.uid != actionUid) return;
    final flushResult = await _flushOutbox();
    await _load(silent:true);
    if(!mounted || _invalidatingSession || session.currentUser?.uid != actionUid)return;
    final pending=await outbox.pendingCount(_outboxScope);
    if (!mounted || _invalidatingSession || session.currentUser?.uid != actionUid) return;
    final message = flushResult == null
        ? 'Acción guardada; sincronización pendiente de confirmar.'
        : flushResult.discarded > 0
            ? 'El servidor rechazó una acción pendiente; revise el estado de la emergencia.'
            : pending > 0
                ? 'Acción guardada; pendiente de sincronización ($pending).'
                : 'Acción confirmada por el servidor.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  }
  Future<void> _toggleTracking() async {
    final trackingUid = session.currentUser?.uid;
    if (_invalidatingSession || trackingUid == null) return;
    if(tracking){
      await PoliceBackgroundTracking.stop();
      if(mounted && session.currentUser?.uid==trackingUid)setState(()=>tracking=false);
      return;
    }
    if(defaultTargetPlatform!=TargetPlatform.android){
      if(mounted && session.currentUser?.uid==trackingUid)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('El seguimiento en segundo plano está habilitado solo para Android en esta versión.')));
      return;
    }
    try {
      if(!await Geolocator.isLocationServiceEnabled())throw Exception('Active el GPS del dispositivo');
      if (_invalidatingSession || session.currentUser?.uid != trackingUid) return;
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
      if (_invalidatingSession || session.currentUser?.uid != trackingUid) return;
      if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('Permiso de ubicación no concedido');
      if(permission!=LocationPermission.always){
        if(mounted && session.currentUser?.uid==trackingUid)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Para patrullaje en segundo plano debe autorizar ubicación «Permitir siempre» en Ajustes.')));
        await Geolocator.openAppSettings();
        return;
      }
      if (_invalidatingSession || session.currentUser?.uid != trackingUid) return;
      final started=await PoliceBackgroundTracking.start(base, uid: trackingUid);
      if (_invalidatingSession || session.currentUser?.uid != trackingUid) {
        await PoliceBackgroundTracking.stop();
        return;
      }
      if(!started)throw Exception('No se pudo iniciar el servicio visible de patrullaje');
      if(mounted)setState(()=>tracking=true);
    } catch(e){
      if(mounted && session.currentUser?.uid==trackingUid)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('No se pudo activar seguimiento: $e')));
    }
  }
  Future<void> _logout() async {
    try {
      await session.signOut();
      // PoliceSession.changes owns socket/service cleanup and navigation.
      // Keep the UID-scoped outbox so pending actions are not silently lost.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content:Text('No se pudo cerrar la sesión: $e')),
        );
      }
    }
  }

  Future<void> _openEmergencyLocation(double latitude, double longitude) async {
    if (!latitude.isFinite || !longitude.isFinite ||
        latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La ubicación recibida no es válida.')),
        );
      }
      return;
    }
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$latitude,$longitude',
      'travelmode': 'driving',
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la navegación en este dispositivo.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al abrir navegación: $error')),
        );
      }
    }
  }

  Future<void> _sendLocation({bool silent=false}) async {
    final locationUid = session.currentUser?.uid;
    if (_invalidatingSession || locationUid == null) return;
    final locationScope = PoliceOutboxScope(uid: locationUid, serverOrigin: base);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Active el GPS del dispositivo');
      if (_invalidatingSession || session.currentUser?.uid != locationUid) return;
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
      if (_invalidatingSession || session.currentUser?.uid != locationUid) return;
      if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever) throw Exception('Permiso de ubicación no concedido');
      final p=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,timeLimit:Duration(seconds:12)));
      if (_invalidatingSession || session.currentUser?.uid != locationUid) return;
      await outbox.enqueueLatestLocation(locationScope,{'location':{'latitude':p.latitude,'longitude':p.longitude,'accuracy':p.accuracy,'source':'gps','capturedAt':p.timestamp.toUtc().toIso8601String()}});
      if (_invalidatingSession || session.currentUser?.uid != locationUid) return;
      await _flushOutbox();
      if(!silent&&mounted&&session.currentUser?.uid==locationUid){
        final pending=await outbox.pendingCount(locationScope);
        if (mounted && session.currentUser?.uid==locationUid) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pending>0?'Ubicación guardada para sincronizar.':'Ubicación policial sincronizada.')));
        }
      }
    } catch(e) {
      if(!silent&&mounted&&session.currentUser?.uid==locationUid) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ubicación no enviada: $e')));
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('S.O.S-PY · 911 Policía Nacional del Paraguay'),actions:[IconButton(onPressed:()=>_load(),icon:const Icon(Icons.refresh)),IconButton(onPressed:_logout,icon:const Icon(Icons.logout))]),body:RefreshIndicator(onRefresh:_load,child:ListView(padding:const EdgeInsets.all(16),children:[if(loading)const LinearProgressIndicator(),if(error!=null)Card(child:Padding(padding:const EdgeInsets.all(12),child:Text(error!,style:const TextStyle(color:Colors.orangeAccent)))),if(unit!=null)Card(child:ListTile(leading:const Icon(Icons.local_police,size:36),title:Text('Móvil ${unit!['unitCode']}'),subtitle:Text('${unit!['department']} · Estado: ${unit!['status']}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.circle,size:9,color:realtimeConnected?Colors.greenAccent:Colors.orangeAccent),const SizedBox(width:6),Text(realtimeConnected?'EN VIVO':'RESPALDO',style:const TextStyle(fontSize:10))]))),Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>_sendLocation(),icon:const Icon(Icons.my_location),label:const Text('Enviar GPS ahora'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:_toggleTracking,icon:Icon(tracking?Icons.gps_fixed:Icons.gps_not_fixed),label:Text(tracking?'Detener seguimiento':'Activar seguimiento')))]),if(tracking)const Padding(padding:EdgeInsets.only(top:8),child:Text('Seguimiento GPS institucional activo en segundo plano. La notificación visible indica que el móvil comparte su posición durante el servicio.',style:TextStyle(color:Colors.greenAccent))),FutureBuilder<int>(future:session.currentUser==null?Future<int>.value(0):outbox.pendingCount(_outboxScope),builder:(context,snapshot)=>Padding(padding:const EdgeInsets.only(top:4),child:Text('Acciones pendientes de sincronización: ${snapshot.data??0}'))),const SizedBox(height:8),Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_load(),icon:const Icon(Icons.sync),label:const Text('Actualizar alertas'))),const SizedBox(height:16),Text('Emergencias asignadas',style:Theme.of(context).textTheme.titleLarge),if(assignments.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('No hay emergencias activas asignadas a este móvil.')), ...assignments.map((raw){final a=Map<String,dynamic>.from(raw);final id=a['id'].toString();return Card(margin:const EdgeInsets.only(top:10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Emergencia ${a['emergency_id']}',style:Theme.of(context).textTheme.titleMedium),Text('Activación: ${a['activated_at']??'No disponible'}'),Text('Estado de asignación: ${a['status']}'),Text('Estado de emergencia: ${a['emergency_status']??'No disponible'}'),
          if(a['latitude'] is num && a['longitude'] is num) ...[
            const SizedBox(height:10),
            Text('UBICACIÓN DEL INCIDENTE',style:Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight:FontWeight.bold,letterSpacing:1.1)),
            if(a['address'] is Map && (a['address']['reference']??'').toString().isNotEmpty) Text(a['address']['reference'].toString()),
            if(a['address'] is Map) Text('${a['address']['neighborhood']??''} · ${a['address']['city']??''}',style:Theme.of(context).textTheme.bodySmall),
            Text('GPS: ${(a['latitude'] as num).toStringAsFixed(6)}, ${(a['longitude'] as num).toStringAsFixed(6)}'),
            Text('Precisión: ${a['accuracy'] is num ? '${(a['accuracy'] as num).round()} m' : 'No disponible'} · Calidad: ${a['location_quality']??'desconocida'}',style:Theme.of(context).textTheme.bodySmall),
            Text('Posición: ${a['location_captured_at']??'Sin fecha'}',style:Theme.of(context).textTheme.bodySmall),
            Align(alignment:Alignment.centerLeft,child:OutlinedButton.icon(onPressed:()=>_openEmergencyLocation((a['latitude'] as num).toDouble(),(a['longitude'] as num).toDouble()),icon:const Icon(Icons.navigation),label:const Text('Abrir navegación'))),
          ] else const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Text('Ubicación del incidente aún no disponible. Esperar actualización GPS del ciudadano.')),
          const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[if(a['status']=='assigned')OutlinedButton(onPressed:()=>_action('/api/police/mobile/assignments/$id/ack'),child:const Text('Confirmar recepción')),if(a['status']=='assigned')FilledButton(onPressed:()=>_action('/api/police/mobile/assignments/$id/status',method:'PATCH',body:{'status':'en_route'}),child:const Text('En camino')),if(a['status']=='en_route')FilledButton(onPressed:()=>_action('/api/police/mobile/assignments/$id/status',method:'PATCH',body:{'status':'on_scene'}),child:const Text('En el lugar'))])])));})])));
}
