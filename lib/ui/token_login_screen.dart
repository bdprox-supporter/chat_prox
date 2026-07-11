import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'chat_screen.dart';
import '../network/socket_manager.dart';

class TokenLoginScreen extends StatefulWidget {
  const TokenLoginScreen({super.key});

  @override
  State<TokenLoginScreen> createState() => _TokenLoginScreenState();
}

class _TokenLoginScreenState extends State<TokenLoginScreen> {
  final _tokenController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  bool _isConnecting = false;

  void _handleSecureLogin() async {
    String token = _tokenController.text.trim();
    
    if (token.isEmpty) {
      _showSafeMessage("Please enter a valid PROX token.");
      return;
    }

    setState(() {
      _isConnecting = true;
    });

    try {
      // ۱. ذخیره ایمن توکن در حافظه دستگاه
      await _storage.write(key: 'auth_token', value: token);

      // ۲. تلاش برای اتصال به صوکت (اگر خطا داد هم برنامه نباید کرش کند)
      try {
        await SocketManager().initSocket();
      } catch (socketError) {
        print("Socket connection connection failed on login, bypassing: $socketError");
      }

      // ۳. انتقال کاملاً ایمن به صفحه چت بدون کرش خاکستری
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ChatScreen()),
        );
      }
    } catch (e) {
      _showSafeMessage("Security check failed. Please retry.");
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  // متد کمکی برای نشان دادن پیام بدون کرش کردن در نسخه ریلیز
  void _showSafeMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // لوگوی پروکس با استایل شیلد امنیتی
              Icon(
                Icons.security,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                "Welcome TO ChatPROX",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                "Secure communication ecosystem",
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
              const SizedBox(height: 40),
              
              // فیلد ورود توکن
              TextField(
                controller: _tokenController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.vpn_key, color: Colors.blueAccent),
                  hintText: "PROX-XXXXXX",
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  filled: true,
                  fillColor: const Color(0xFF161616),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // دکمه ورود
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isConnecting ? null : _handleSecureLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isConnecting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Secure Connection to network",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
