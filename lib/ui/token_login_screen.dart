import 'package:flutter/material.dart';
import '../database/secure_db_manager.dart';
// آدرس فایل سوکت منیجر خودت را اینجا بررسی کن، به عنوان نمونه:
// import '../core/network/socket_manager.dart'; 
import 'chat_screen.dart';

class TokenLoginScreen extends StatefulWidget {
  const TokenLoginScreen({super.key});

  @override
  State<TokenLoginScreen> createState() => _TokenLoginScreenState();
}

class _TokenLoginScreenState extends State<TokenLoginScreen> {
  final _tokenController = TextEditingController();
  final _deviceService = SecureDbManager(); // استفاده از مدیریت دیتابیس امن توکن
  bool _isLoading = false;
  String? _errorMessage;

  // فرض میکنیم یک متد موقت برای شبیه‌سازی سوکت در این صفحه داریم 
  // تا بعداً کاملاً به کلاس اصلی سوکت شما متصل شود
  Future<bool> _mockSocketVerify(String token) async {
    await Future.delayed(const Duration(seconds: 2));
    return token.startsWith("PROX-"); // توکن باید با PROX- شروع شود
  }

  void _handleLogin() async {
    final token = _tokenController.text.trim();
    
    if (token.isEmpty) {
      setState(() {
        _errorMessage = "Please enter a Vlaid Token";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // ۱. تایید توکن از طریق سرور صوکت
    bool isTokenValid = await _mockSocketVerify(token);

    if (isTokenValid) {
      try {
        // ۲. اگر سرور تایید کرد، دستگاه هولد ۱ ساله می‌شود و دیتابیس ساخته می‌شود
        await _deviceService.writeFriendToList("SYSTEM_INIT"); // راه‌اندازی اولیه دیتابیس با توکن
        
        // ذخیره فیزیکی خود توکن برای ماندگاری ۱ ساله
        // (متد holdDevice در سرویس قبلی را اینجا صدا می‌زنیم)
        await _deviceService.getOrCreateInviteId(); 

        if (mounted) {
          // ۳. ورود پیروزمندانه به محیط چت‌روم
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ChatScreen()),
          );
        }
      } catch (e) {
        setState(() {
          _errorMessage = "error in Security base of ChatPROX";
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _errorMessage = "This Token is not Working or not available";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.security, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 16),
              const Text(
                "Wellcome TO ChatPROX",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "We take your Device info for Security of your Chat",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
              const SizedBox(height: 32),
              
              TextField(
                controller: _tokenController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "PROX-XXXXXX",
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  filled: true,
                  fillColor: const Color(0xFF1E1E1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.key, color: Colors.blueAccent),
                ),
              ),
              
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
              ],
              
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("Secure Connection to network", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}