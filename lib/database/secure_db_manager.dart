import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

class SecureDbManager {
  // الگوی سینگلتون برای مدیریت یکپارچه دیتابیس در کل برنامه
  static final SecureDbManager _instance = SecureDbManager._internal();
  factory SecureDbManager() => _instance;
  SecureDbManager._internal();

  final _storage = const FlutterSecureStorage();
  final String _mainDataFileName = "prox_main_storage.env";

  // ۱. دریافت آیدی دعوت اختصاصی دستگاه یا تولید آن در اولین اجرا
  Future<String> getOrCreateInviteId() async {
    String? myId = await _storage.read(key: 'my_prox_invite_id');
    
    if (myId == null || myId.trim().isEmpty) {
      // تولید یک آیدی ۵ رقمی شیک و منحصربه‌فرد برای اکوسیستم PROX
      final random = Random();
      int randomDigits = random.nextInt(90000) + 10000; 
      myId = "PROX-$randomDigits";
      
      await _storage.write(key: 'my_prox_invite_id', value: myId);
    }
    return myId;
  }

  // ۲. متد کمکی برای دسترسی به مسیر دایرکتوری در ویندوز/لینوکس/موبایل
  Future<File?> _getLocalFile(String fileName) async {
    if (kIsWeb) return null; // روی وب دایرکتوری فیزیکی وجود ندارد
    try {
      final directory = await getApplicationDocumentsDirectory();
      return File('${directory.path}/$fileName');
    } catch (e) {
      print("🚨 OS Filesystem Error: $e");
      return null;
    }
  }

  // ۳. خواندن کل خطوط دیتابیس (سازگار با همه پلتفرم‌ها)
  Future<List<String>> readData() async {
    if (kIsWeb) {
      // پیاده‌سازی روی وب با استفاده از Secure Storage
      String? webData = await _storage.read(key: 'prox_web_internal_db');
      if (webData == null || webData.isEmpty) return [];
      return webData.split('\n');
    } else {
      // پیاده‌سازی روی دسکتاپ و موبایل با فایل فیزیکی
      try {
        final file = await _getLocalFile(_mainDataFileName);
        if (file != null && await file.exists()) {
          return await file.readAsLines();
        }
      } catch (e) {
        print("🚨 Error reading encrypted database: $e");
      }
      return [];
    }
  }

  // ۴. ثبت و ذخیره آیدی دوست جدید در لیست سفید دیتابیس
  Future<void> writeFriendToList(String friendId) async {
    String lineToAppend = "FRIEND_ADDED:$friendId";
    List<String> currentData = await readData();

    // جلوگیری از ثبت آیدی‌های تکراری در سیستم
    if (currentData.contains(lineToAppend)) return;

    if (kIsWeb) {
      currentData.add(lineToAppend);
      await _storage.write(key: 'prox_web_internal_db', value: currentData.join('\n'));
    } else {
      try {
        final file = await _getLocalFile(_mainDataFileName);
        if (file != null) {
          await file.writeAsString("$lineToAppend\n", mode: FileMode.append);
        }
      } catch (e) {
        print("🚨 Error writing to database file: $e");
      }
    }
  }

  // ۵. دریافت آدرس فیزیکی فایل چت اختصاصی با هر دوست (ویژه متد صفحه چت انفرادی)
  Future<File?> getFriendChatFile(String friendId) async {
    if (kIsWeb) return null;
    // ساخت یک فایل مجزا برای هر سابقه چت جهت امنیت و سرعت بالاتر در لودینگ
    return await _getLocalFile("chat_cache_$friendId.dat");
  }

  // ۶. متد پاک‌سازی کامل دیتابیس (در صورت نیاز به Log out)
  Future<void> clearDatabase() async {
    await _storage.delete(key: 'my_prox_invite_id');
    await _storage.delete(key: 'prox_web_internal_db');
    
    if (!kIsWeb) {
      try {
        final file = await _getLocalFile(_mainDataFileName);
        if (file != null && await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        print("🚨 Error wiping database: $e");
      }
    }
  }
}