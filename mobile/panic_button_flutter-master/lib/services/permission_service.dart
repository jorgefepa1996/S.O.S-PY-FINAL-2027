import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  Future<Map<String, PermissionStatus>> checkAllPermissions() async {
    return {
      'location': await Permission.location.status,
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


  Future<PermissionStatus> requestNotificationPermission() async {
    return await Permission.notification.request();
  }

  Future<PermissionStatus> requestBatteryOptimization() async {
    return await Permission.ignoreBatteryOptimizations.request();
  }

  Future<void> requestAccessibilityPermission() async {
    const platform = MethodChannel('com.example.panic_button_flutter/physical_buttons');
    try {
      await platform.invokeMethod('openAccessibilitySettings');
    } on PlatformException catch (e) {
      print("Failed to open accessibility settings: '\${e.message}'.");
    }
  }

  Future<bool> isAccessibilityServiceEnabled() async {
    const platform = MethodChannel('com.example.panic_button_flutter/physical_buttons');
    try {
      final bool enabled = await platform.invokeMethod('isAccessibilityServiceEnabled');
      return enabled;
    } on PlatformException catch (e) {
      print("Failed to check accessibility service: '\${e.message}'.");
      return false;
    }
  }


  Future<PermissionStatus> requestBatteryOptimizationExemption() async {
    return await Permission.ignoreBatteryOptimizations.request();
  }
}

