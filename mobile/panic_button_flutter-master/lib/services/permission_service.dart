import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  static const MethodChannel _physicalButtonsChannel =
      MethodChannel('py.sospy.ciudadana/physical_buttons');

  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  Future<Map<String, PermissionStatus>> checkAllPermissions() async {
    return {
      'location': await Permission.location.status,
      'backgroundLocation': await Permission.locationAlways.status,
      'notification': await Permission.notification.status,
      'battery': await Permission.ignoreBatteryOptimizations.status,
    };
  }

  Future<bool> isBatteryOptimizationIgnored() async {
    final status = await Permission.ignoreBatteryOptimizations.status;
    return status.isGranted;
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<PermissionStatus> requestLocationPermission() async {
    return await Permission.locationWhenInUse.request();
  }


  Future<PermissionStatus> requestBackgroundLocationPermission() async {
    final foreground = await Permission.locationWhenInUse.status;
    if (!foreground.isGranted) return foreground;
    return await Permission.locationAlways.request();
  }

  Future<PermissionStatus> requestNotificationPermission() async {
    return await Permission.notification.request();
  }

  Future<PermissionStatus> requestBatteryOptimization() async {
    return await Permission.ignoreBatteryOptimizations.request();
  }

  Future<void> requestAccessibilityPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _physicalButtonsChannel.invokeMethod('openAccessibilitySettings');
    } on MissingPluginException catch (e) {
      print('Accessibility settings channel is unavailable: $e');
    } on PlatformException catch (e) {
      print("Failed to open accessibility settings: '${e.message}'.");
    }
  }

  Future<bool> isAccessibilityServiceEnabled() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _physicalButtonsChannel.invokeMethod<bool>(
            'isAccessibilityServiceEnabled',
          ) ??
          false;
    } on MissingPluginException catch (e) {
      print('Accessibility status channel is unavailable: $e');
      return false;
    } on PlatformException catch (e) {
      print("Failed to check accessibility service: '${e.message}'.");
      return false;
    }
  }


  Future<PermissionStatus> requestBatteryOptimizationExemption() async {
    return await Permission.ignoreBatteryOptimizations.request();
  }
}

