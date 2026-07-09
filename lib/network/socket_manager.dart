import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SocketManager {
  // الگوی سینگلتون برای اینکه فقط یک صوکت فعال در کل برنامه داشته باشیم
  static final SocketManager _instance = SocketManager._internal();
  factory SocketManager() => _instance;
  SocketManager._internal();

  late IO.Socket socket;
  final _storage = const FlutterSecureStorage();
  bool _isInitialized = false;

  // 🔗 آدرس سرور جدید روی هاگینگ فیس (بدون اسلش اضافه در آخر)
  final String _serverUrl = 'https://prox-manager-chatprox-server.hf.space';

  // ۱. راه‌اندازی صوکت و اتصال به سرور
  Future<void> initSocket() async {
    if (_isInitialized && socket.connected) return;

    // خواندن توکن از حافظه (یا استفاده از توکن تست برای وب اگر خالی بود)
    String? token = await _storage.read(key: 'auth_token') ?? "TEST_LOCAL_TOKEN";

    socket = IO.io(_serverUrl, <String, dynamic>{
      'transports': ['websocket'], // استفاده مستقیم از وب‌صوکت برای سرعت بالا و کاهش لگ
      'autoConnect': true,
      'reconnection': true,
      'reconnectionAttempts': 5,
      'reconnectionDelay': 2000,
    });

    socket.onConnect((_) {
      print('✅ Connected to Hugging Face Server!');
      // به محض اتصال، توکن را برای تایید هویت به سرور می‌فرستیم
      socket.emit('register_user', token);
    });

    socket.on('register_success', (data) {
      print('🛡️ Identity Confirmed: ${data['name']} [ID: ${data['id']}]');
    });

    socket.on('auth_error', (errorMsg) {
      print('🚨 Security Alert from Server: $errorMsg');
      // اگر توکن فیک بود یا از دستگاه دیگری وارد شدند، اتصال قطع می‌شود
      socket.disconnect();
    });

    socket.onDisconnect((_) => print('❌ Disconnected from server'));
    socket.onError((err) => print('⚠️ Socket Error: $err'));

    _isInitialized = true;
  }

  // ۲. متد ارسال پیام امن (به صورت رمزنگاری‌شده)
  void sendSecureMessage(String toFriendId, String encryptedMessage) {
    if (!_isInitialized || !socket.connected) {
      print('⚠️ Cannot send: Socket is not connected.');
      return;
    }

    socket.emit('send_secure_message', {
      'toFriendId': toFriendId,
      'encryptedMessage': encryptedMessage,
    });
    print('📤 Sent encrypted packet to $toFriendId');
  }

  // ۳. قطع کامل اتصال (برای زمان خروج از حساب کاربری)
  void disconnect() {
    if (_isInitialized && socket.connected) {
      socket.disconnect();
      _isInitialized = false;
      print('🔌 Socket disconnected manually.');
    }
  }
}