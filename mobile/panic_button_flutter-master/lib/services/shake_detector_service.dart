import 'dart:math';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:developer' as dev;

/// Service that detects device shake and triggers a callback.
/// Uses accelerometer data to detect sudden sharp movements.
class ShakeDetectorService {
  static final ShakeDetectorService _instance =
      ShakeDetectorService._internal();
  factory ShakeDetectorService() => _instance;
  ShakeDetectorService._internal();

  // Shake detection sensitivity
  static const double _shakeThreshold =
      30.0; // m/s² - increased to avoid false positives (gravity excluded)
  static const int _minTimeBetweenShakesMs =
      250; // ms between consecutive shake peaks
  static const int _shakesRequired = 3; // number of shakes to trigger
  static const int _shakeWindowMs = 
      2500; // 2.5 seconds to complete all required shakes

  int _shakeCount = 0;
  int _lastShakeTime = 0;
  int _lastTriggerTime = 0;
  static const int _cooldownMs =
      8000; // 8s cooldown after triggering to avoid duplicates

  StreamSubscription<UserAccelerometerEvent>? _subscription;
  VoidCallback? _onShakeDetected;
  bool _isActive = false;

  /// Start listening for shakes. Call [onShakeDetected] when detected.
  /// An optional [stream] can be provided for testing purposes.
  void start(VoidCallback onShakeDetected, {Stream<UserAccelerometerEvent>? stream}) {
    if (_isActive) return;
    _isActive = true;
    _onShakeDetected = onShakeDetected;
    _shakeCount = 0;
    _lastShakeTime = 0;

    dev.log('🤝 ShakeDetector: Started listening (UserAccelerometer)');

    _subscription = (stream ??
        userAccelerometerEventStream(
          samplingPeriod: SensorInterval.gameInterval,
        )).listen(
          (UserAccelerometerEvent event) {
            _processAccelerometerEvent(event);
          },
          onError: (e) {
            dev.log('ShakeDetector error: $e');
          },
        );
  }

  /// Stop listening for shakes.
  void stop() {
    _isActive = false;
    _subscription?.cancel();
    _subscription = null;
    _onShakeDetected = null;
    dev.log('🤝 ShakeDetector: Stopped');
  }

  void _processAccelerometerEvent(UserAccelerometerEvent event) {
    // Calculate the total acceleration magnitude (user-only, no gravity)
    final magnitude = sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );

    final now = DateTime.now().millisecondsSinceEpoch;

    // Reset counter if too much time passed without a new shake
    if (_shakeCount > 0 && (now - _lastShakeTime > _shakeWindowMs)) {
      dev.log('🤝 ShakeDetector: Window expired (${now - _lastShakeTime}ms), resetting');
      _shakeCount = 0;
    }

    if (magnitude > _shakeThreshold) {
      final timeDiff = now - _lastShakeTime;

      // Ensure we don't count the same "jerk" multiple times
      if (timeDiff > _minTimeBetweenShakesMs) {
        _shakeCount++;
        _lastShakeTime = now;

        dev.log(
          '🤝 ShakeDetector: shake detected ($_shakeCount/$_shakesRequired), magnitude=${magnitude.toStringAsFixed(2)}',
        );

        // Check if we have enough consecutive shakes
        if (_shakeCount >= _shakesRequired) {
          final timeSinceLastTrigger = now - _lastTriggerTime;
          if (timeSinceLastTrigger > _cooldownMs) {
            _lastTriggerTime = now;
            _shakeCount = 0; // Reset after trigger
            dev.log('🚨 ShakeDetector: PANIC TRIGGERED BY SHAKE!');
            _onShakeDetected?.call();
          } else {
             dev.log('🤝 ShakeDetector: Shake detected but in cooldown');
             _shakeCount = 0; // Reset count
          }
        }
      }
    }
  }
}

// Need this type for callback
typedef VoidCallback = void Function();
