import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'ui/token_login_screen.dart';
import 'ui/chat_screen.dart';
import 'network/socket_manager.dart';

void main() async {
  // ۱. اطمینان از آماده‌سازی کامل بایندیگ‌های فلاتر
  WidgetsFlutterBinding.ensureInitialized();

  String? token;
  const storage = FlutterSecureStorage();

  // ۲. اجرای چک کردن توکن و صوکت درون یک بلوک امن که تحت هیچ شرایطی کرش نکند
  try {
    token = await storage.read(key: 'auth_token');
    
    if (token != null && token.isNotEmpty) {
      // اگر صوکت به هر دلیلی (مثل نبود اینترنت) خطا داد، برنامه باز هم بالا بیاید
      try {
        await SocketManager().initSocket();
      } catch (e) {
        print("Socket failed to init in main, ignoring: $e");
      }
    }
  } catch (globalError) {
    print("Storage or global error in main: $globalError");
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
      
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: const Color(0xFF00E5FF),
          surface: const Color(0xFF161616),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: const Color(0xFF121212),
          elevation: 0,
          centerTitle: false,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Colors.blueAccent,
          selectionColor: Colors.blueAccent,
          selectionHandleColor: Colors.blueAccent,
        ),
      ),
      
      home: isLoggedIn ? const ChatScreen() : const TokenLoginScreen(),
    );
  }
}
