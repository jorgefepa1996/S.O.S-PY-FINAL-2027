import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_session.dart';

class FakePoliceUser implements User {
  FakePoliceUser(this.uid);

  @override
  final String uid;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async =>
      'token-$uid';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DelayedPoliceUser implements User {
  DelayedPoliceUser(this.uid, this.token);

  @override
  final String uid;
  final Future<String?> token;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) => token;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePoliceAuth implements FirebaseAuth {
  FakePoliceAuth(this.currentUser);

  @override
  User? currentUser;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  Future<void> signOut() async {
    currentUser = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('PoliceSession identity guards', () {
    test('requireUid rejects a missing authenticated agent', () {
      final session = PoliceSession(auth: FakePoliceAuth(null));

      expect(session.requireUid, throwsStateError);
    });

    test('requireUid returns the authenticated agent UID', () {
      final session = PoliceSession(
        auth: FakePoliceAuth(FakePoliceUser('agent-911')),
      );

      expect(session.requireUid(), 'agent-911');
    });

    test('signIn rejects blank email or password before Firebase access', () {
      final session = PoliceSession(auth: FakePoliceAuth(null));

      expect(
        () => session.signIn(email: '  ', password: 'secret'),
        throwsArgumentError,
      );
      expect(
        () => session.signIn(email: 'agent@example.test', password: ''),
        throwsArgumentError,
      );
    });

    test('requireIdToken rejects a missing authenticated agent', () async {
      final session = PoliceSession(auth: FakePoliceAuth(null));

      await expectLater(session.requireIdToken(), throwsStateError);
    });

    test('requireIdToken rejects a token if the agent changes during refresh', () async {
      final tokenCompleter = Completer<String?>();
      final auth = FakePoliceAuth(
        DelayedPoliceUser('agent-1', tokenCompleter.future),
      );
      final session = PoliceSession(auth: auth);

      final pendingToken = session.requireIdToken(forceRefresh: true);
      auth.currentUser = FakePoliceUser('agent-2');
      tokenCompleter.complete('token-agent-1');

      await expectLater(pendingToken, throwsStateError);
    });

    test('same UID after logout rejects an old token across wrappers', () async {
      final token = Completer<String?>();
      final auth = FakePoliceAuth(DelayedPoliceUser('agent-1', token.future));
      final original = PoliceSession(auth: auth);
      final other = PoliceSession(auth: auth);
      final pending = original.requireIdToken();
      final expected = expectLater(pending, throwsStateError);
      await other.signOut();
      auth.currentUser = FakePoliceUser('agent-1');
      token.complete('old-token');
      await expected;
      expect(await other.requireIdToken(), 'token-agent-1');
    });

    test('signOut delegates to Firebase and clears the active identity', () async {
      final auth = FakePoliceAuth(FakePoliceUser('agent-911'));
      final session = PoliceSession(auth: auth);

      await session.signOut();

      expect(session.currentUser, isNull);
    });
  });
}
