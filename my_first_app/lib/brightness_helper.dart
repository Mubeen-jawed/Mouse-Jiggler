import 'package:flutter/services.dart';

class BrightnessHelper {
  static const MethodChannel _channel = MethodChannel(
    'custom_brightness_channel',
  );

  /// Set brightness (0.0 to 1.0) or -1 for system default
  static Future<void> setBrightness(double value) async {
    try {
      if (value == -1) {
        // Restore system default brightness
        await _channel.invokeMethod('setBrightness', {"brightness": -1});
      } else {
        // Clamp value between 0 and 1
        final safeValue = value.clamp(0.0, 1.0);
        await _channel.invokeMethod('setBrightness', {"brightness": safeValue});
      }
    } catch (e) {
      print("Error setting brightness: $e");
    }
  }

  /// Get current brightness
  /// Returns -1 if system default, otherwise value between 0.0 and 1.0
  static Future<double> getBrightness() async {
    try {
      final result = await _channel.invokeMethod('getBrightness');
      if (result is double) return result;
      if (result is int) return result.toDouble();
      return -1; // fallback to system default
    } catch (e) {
      return -1;
    }
  }
}
