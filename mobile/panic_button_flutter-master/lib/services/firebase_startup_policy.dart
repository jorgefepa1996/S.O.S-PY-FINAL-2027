/// Keeps Firebase initialization out of the citizen demonstration mode.
///
/// The callbacks make the startup decision testable without initializing the
/// Firebase SDK in unit tests.
Future<void> initializeFirebaseForCitizenMode({
  required bool isSimulationMode,
  required Future<void> Function() initialize,
  required void Function() registerBackgroundHandler,
}) async {
  if (isSimulationMode) return;
  await initialize();
  registerBackgroundHandler();
}
