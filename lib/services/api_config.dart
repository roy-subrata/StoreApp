import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';

class ApiConfig {
  static late String baseUrl;
  static bool isEmulator = false;

  static Future<void> initialize() async {
    isEmulator = await _detectEmulator();
    baseUrl = _getBaseUrl();
  }

  static Future<bool> _detectEmulator() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return !androidInfo.isPhysicalDevice;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return !iosInfo.isPhysicalDevice;
    }
    return false;
  }

  static String _getBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    } else if (Platform.isAndroid) {
      return isEmulator
          ? 'http://10.0.2.2:5000/api'
          : 'http://192.168.0.213:5000/api';
    } else if (Platform.isIOS) {
      return isEmulator
          ? 'http://localhost:5000/api'
          : 'http://192.168.0.1:5000/api';
    } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return 'http://localhost:5000/api';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Example endpoint
  static String get product => '$baseUrl/products';
  static String get brand => '$baseUrl/brand';
  static String get category => '$baseUrl/category';
  static String get supplier => '$baseUrl/supplier';
  static String get purchase => '$baseUrl/purchase';
  static String get sale => '$baseUrl/sale';
  static String get customer => '$baseUrl/customer';
  static String get order => '$baseUrl/order';
  static String get user => '$baseUrl/user';
  static String get settings => '$baseUrl/settings';
}
