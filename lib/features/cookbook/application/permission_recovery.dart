import 'package:flutter/services.dart';

enum PermissionRecoveryAction { retry, recipeSaved }

class PermissionRecovery {
  static const _channel = MethodChannel('crave/app_settings');

  static Future<void> openAppSettings() =>
      _channel.invokeMethod<void>('openAppSettings');
}
