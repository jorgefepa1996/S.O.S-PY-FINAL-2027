import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/firebase_startup_policy.dart';

void main() {
  test('demo mode does not initialize Firebase or register its handler', () async {
    var initializeCalls = 0;
    var handlerCalls = 0;

    await initializeFirebaseForCitizenMode(
      isSimulationMode: true,
      initialize: () async { initializeCalls++; },
      registerBackgroundHandler: () { handlerCalls++; },
    );

    expect(initializeCalls, 0);
    expect(handlerCalls, 0);
  });

  test('institutional mode initializes Firebase before registering its handler', () async {
    final events = <String>[];

    await initializeFirebaseForCitizenMode(
      isSimulationMode: false,
      initialize: () async { events.add('initialized'); },
      registerBackgroundHandler: () { events.add('handler-registered'); },
    );

    expect(events, ['initialized', 'handler-registered']);
  });

  test('failed Firebase initialization does not register the background handler', () async {
    var handlerCalls = 0;

    await expectLater(
      initializeFirebaseForCitizenMode(
        isSimulationMode: false,
        initialize: () async => throw StateError('firebase-init-failed'),
        registerBackgroundHandler: () => handlerCalls++,
      ),
      throwsA(isA<StateError>()),
    );

    expect(handlerCalls, 0);
  });
}
