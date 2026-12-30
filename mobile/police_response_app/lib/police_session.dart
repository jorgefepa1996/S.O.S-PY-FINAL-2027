import 'package:firebase_auth/firebase_auth.dart';

/// Identidad de una sesión concreta, no solamente de la cuenta Firebase.
class PoliceSessionIdentity {
  PoliceSessionIdentity._(this.uid, this._epoch, this._generation);
  final String uid;
  final _PoliceAuthEpoch _epoch;
  final int _generation;
}

class _PoliceAuthEpoch {
  int generation = 0;
  bool transitioning = false;
}

/// Gestiona la identidad autenticada del agente policial.
///
/// Mantiene una única frontera para inicio/cierre de sesión y obtención
/// del token Firebase usado por los servicios operativos.
class PoliceSession {
  PoliceSession({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  // Distintas pantallas pueden usar wrappers del mismo FirebaseAuth.
  static final _epochs = Expando<_PoliceAuthEpoch>();
  _PoliceAuthEpoch get _epoch => _epochs[_auth] ??= _PoliceAuthEpoch();

  PoliceSessionIdentity captureIdentity() {
    final epoch = _epoch;
    if (epoch.transitioning) {
      throw StateError('La sesión policial está cambiando.');
    }
    return PoliceSessionIdentity._(requireUid(), epoch, epoch.generation);
  }

  void requireUnchanged(PoliceSessionIdentity identity) {
    final epoch = _epoch;
    if (!identical(epoch, identity._epoch) ||
        epoch.transitioning ||
        epoch.generation != identity._generation ||
        _auth.currentUser?.uid != identity.uid) {
      throw StateError('La sesión del agente cambió durante la operación.');
    }
  }

  Future<T> _transition<T>(Future<T> Function() operation) async {
    final epoch = _epoch;
    if (epoch.transitioning) {
      throw StateError('Ya hay un cambio de sesión policial en curso.');
    }
    epoch.generation++;
    epoch.transitioning = true;
    try {
      return await operation();
    } finally {
      epoch.transitioning = false;
    }
  }


  User? get currentUser => _auth.currentUser;

  Stream<User?> get changes => _auth.authStateChanges();

  String requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) {
      throw StateError('No hay un agente autenticado.');
    }
    return uid;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw ArgumentError('Debe ingresar el correo y la contraseña institucionales.');
    }
    return _transition(() => _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    ));
  }

  Future<String> requireIdToken({bool forceRefresh = false}) async {
    final identity = captureIdentity();
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No hay un agente autenticado para solicitar el token.');
    }
    final token = await user.getIdToken(forceRefresh);
    requireUnchanged(identity);
    if (token == null || token.isEmpty) {
      throw StateError('Firebase no entregó un token de identidad válido.');
    }
    return token;
  }

  Future<void> signOut() => _transition(_auth.signOut);
}
