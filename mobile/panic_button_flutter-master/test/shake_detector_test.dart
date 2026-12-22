import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:panic_button_flutter/services/shake_detector_service.dart';

void main() {
  late ShakeDetectorService shakeDetector;
  late StreamController<UserAccelerometerEvent> controller;

  setUp(() {
    shakeDetector = ShakeDetectorService();
    controller = StreamController<UserAccelerometerEvent>();
  });

  tearDown(() {
    shakeDetector.stop();
    controller.close();
  });

  test('Should trigger in 3 shakes within window', () async {
    int triggerCount = 0;
    shakeDetector.start(() {
      triggerCount++;
    }, stream: controller.stream);

    // First shake (Magnitude = 35 > 30)
    controller.add(UserAccelerometerEvent(35.0, 0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Second shake
    controller.add(UserAccelerometerEvent(0, 35.0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Third shake
    controller.add(UserAccelerometerEvent(0, 0, 35.0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 100));

    expect(triggerCount, 1, reason: '3 shakes above 30.0G should trigger the alert');
  });

  test('Should NOT trigger if magnitude is below threshold', () async {
    int triggerCount = 0;
    shakeDetector.start(() {
      triggerCount++;
    }, stream: controller.stream);

    // Weak shakes (25 < 30)
    controller.add(UserAccelerometerEvent(25.0, 0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 300));
    controller.add(UserAccelerometerEvent(25.0, 0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 300));
    controller.add(UserAccelerometerEvent(25.0, 0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 100));

    expect(triggerCount, 0, reason: 'Magnitude below 30.0G should not trigger');
  });

  test('Should NOT trigger if shakes are too slow (outside window)', () async {
    int triggerCount = 0;
    shakeDetector.start(() {
      triggerCount++;
    }, stream: controller.stream);

    // First shake
    controller.add(UserAccelerometerEvent(40.0, 0, 0, DateTime.now()));
    
    // Wait more than 2.5 seconds (window limit)
    await Future.delayed(const Duration(milliseconds: 2600));
    
    // Second shake
    controller.add(UserAccelerometerEvent(40.0, 0, 0, DateTime.now()));
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Third shake
    controller.add(UserAccelerometerEvent(40.0, 0, 0, DateTime.now()));

    expect(triggerCount, 0, reason: 'Shakes separated by more than 2.5s should reset the counter');
  });
}
