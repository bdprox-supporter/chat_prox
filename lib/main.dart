import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'ui/token_login_screen.dart';
import 'ui/chat_screen.dart';
import 'network/socket_manager.dart';

void main() async {
  // ۱. اطمینان از آماده‌سازی کامل بایندیگ‌های فلاتر قبل از اجرای کدهای ناهمگام
  WidgetsFlutterBinding.ensureInitialized();

  // ۲. چک کردن وجود توکن امنیتی در حافظه برای قابلیت Auto-Login
  const storage = FlutterSecureStorage();
  String? token = await storage.read(key: 'auth_token');

  // ۳. اگه توکن از قبل موجود بود، صوکت سرور هاگینگ فیس رو همین ابتدا استارت می‌زنیم
  if (token != null && token.isNotEmpty) {
    await SocketManager().initSocket();
  }

  runApp(ChatProxApp(isLoggedIn: token != null && token.isNotEmpty));
}

class ChatProxApp extends StatelessWidget {
  final bool isLoggedIn;

  const ChatProxApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PROX Messenger',
      debugShowCheckedModeBanner: false,
      
      // 🎨 طراحی تم لاکچری، پیشرفته و فول‌دارک اختصاصی اکوسیستم PROX
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A), // مشکی خالص و عمیق
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: Color(0xFF00E5FF), // رنگ نئون کمکی
          surface: Color(0xFF161616),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
          centerTitle: false,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Colors.blueAccent,
          selectionColor: Colors.blueAccent,
          selectionHandleColor: Colors.blueAccent,
        ),
      ),
      
      // هدایت هوشمند کاربر بر اساس وضعیت لاگین به صفحه مربوطه
      home: isLoggedIn ? const ChatScreen() : const TokenLoginScreen(),
    );
  }
}