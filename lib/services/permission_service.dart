import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

class PermissionService {
  // Camera Permission
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  // System Alert Window (Overlay) Permission
  static Future<bool> requestOverlayPermission() async {
    final status = await Permission.systemAlertWindow.request();
    return status.isGranted;
  }

  static Future<bool> checkOverlayPermission() async {
    final status = await Permission.systemAlertWindow.status;
    return status.isGranted;
  }

  // Usage Access Permission (requires special handling)
  static const MethodChannel _channel = MethodChannel('move3scroll/permissions');

  static Future<bool> requestUsageAccessPermission() async {
    try {
      final bool result = await _channel.invokeMethod('requestUsageAccess');
      return result;
    } catch (e) {
      print('Error requesting usage access: $e');
      return false;
    }
  }

  static Future<bool> checkUsageAccessPermission() async {
    try {
      final bool result = await _channel.invokeMethod('checkUsageAccess');
      return result;
    } catch (e) {
      print('Error checking usage access: $e');
      return false;
    }
  }

  // Check all permissions
  static Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'camera': await checkCameraPermission(),
      'overlay': await checkOverlayPermission(),
      'usageAccess': await checkUsageAccessPermission(),
    };
  }

  // Open app settings
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
