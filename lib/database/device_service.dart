import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceService {
  final _storage = const FlutterSecureStorage();
  final _deviceInfoPlugin = DeviceInfoPlugin();

  // استخراج شناسه منحصربه‌فرد سخت‌افزاری گوشی
  Future<String> getDeviceFingerprint() async {
    try {
      if (Platform.isAndroid) {
        var build = await _deviceInfoPlugin.androidInfo;
        return "${build.hardware}_${build.model}_${build.id}";
      } else if (Platform.isIOS) {
        var build = await _deviceInfoPlugin.iosInfo;
        return build.identifierForVendor ?? "unknown_ios_device";
      }
    } catch (e) {
      return "unknown_device_fingerprint";
    }
    return "unknown_platform";
  }

  // ذخیره توکن به همراه زمان فعال‌سازی ۱ ساله
  Future<void> holdDevice(String token) async {
    String fingerprint = await getDeviceFingerprint();
    DateTime now = DateTime.now();
    
    await _storage.write(key: 'auth_token', value: token);
    await _storage.write(key: 'device_fingerprint', value: fingerprint);
    await _storage.write(key: 'hold_date', value: now.toIso8601String());
  }

  // بررسی وضعیت ماندگاری دستگاه
  Future<bool> isDeviceHoldingValid() async {
    String? savedToken = await _storage.read(key: 'auth_token');
    String? savedFingerprint = await _storage.read(key: 'device_fingerprint');
    String? savedDateStr = await _storage.read(key: 'hold_date');

    if (savedToken == null || savedFingerprint == null || savedDateStr == null) {
      return false;
    }

    String currentFingerprint = await getDeviceFingerprint();
    if (currentFingerprint != savedFingerprint) {
      await clearHold();
      return false;
    }

    DateTime savedDate = DateTime.parse(savedDateStr);
    DateTime oneYearLater = savedDate.add(const Duration(days: 365));
    
    if (DateTime.now().isAfter(oneYearLater)) {
      await clearHold();
      return false;
    }

    return true;
  }

  Future<void> clearHold() async {
    await _storage.deleteAll();
  }
}