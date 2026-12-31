import 'package:firebase_auth/firebase_auth.dart';

/// Gestiona la identidad autenticada del agente policial.
///
/// Mantiene una única frontera para inicio/cierre de sesión y obtención
/// del token Firebase usado por los servicios operativos.
class PoliceSession {
  PoliceSession({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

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
    return _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  Future<String> requireIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No hay un agente autenticado para solicitar el token.');
    }
    final requestedUid = user.uid;
    final token = await user.getIdToken(forceRefresh);
    if (_auth.currentUser?.uid != requestedUid) {
      throw StateError('La identidad del agente cambió mientras se renovaba el token.');
    }
    if (token == null || token.isEmpty) {
      throw StateError('Firebase no entregó un token de identidad válido.');
    }
    return token;
  }

  Future<void> signOut() => _auth.signOut();
}
