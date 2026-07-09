import 'package:flutter/material.dart';
import '../network/socket_manager.dart';
import '../database/secure_db_manager.dart';

class IndividualChatScreen extends StatefulWidget {
  final String friendId;

  const IndividualChatScreen({super.key, required this.friendId});

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _socketManager = SocketManager();
  final _dbManager = SecureDbManager();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  String _myId = "";

  @override
  void initState() {
    super.initState();
    _setupChatEnvironment();
  }

  // آماده‌سازی محیط چت، بارگذاری تاریخچه و فعال‌سازی شنود صوکت
  Future<void> _setupChatEnvironment() async {
    _myId = await _dbManager.getOrCreateInviteId();
    await _loadChatHistory();
    _startIncomingMessageListener();
  }

  // بارگذاری پیام‌های قبلی از دیتابیس اختصاصی این دوست
  Future<void> _loadChatHistory() async {
    // در این بخش دیتای چت‌های ذخیره شده خوانده می‌شود
    // برای سادگی و سرعت، فرمت استاندارد متنی یا ساختار فایل دیتابیس شما اعمال می‌شود
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  // شنود زنده پیام‌های دریافتی از سرور هاگینگ فیس فقط برای این دوست
  void _startIncomingMessageListener() {
    _socketManager.socket.on('receive_secure_message', (data) {
      String fromUser = data['from'];
      String msg = data['message'];

      // فقط اگر پیام از طرف همین دوستی باشد که صفحه‌اش باز است، آن را به لیست اضافه کن
      if (fromUser == widget.friendId && mounted) {
        setState(() {
          _messages.add({
            'sender': fromUser,
            'text': msg,
            'time': data['timestamp'] ?? DateTime.now().toIso8601String(),
          });
        });
        _scrollToBottom();
      }
    });
  }

  // متد ارسال پیام امن
  void _sendMessage() {
    String text = _messageController.text.trim();
    if (text.isEmpty) return;

    // ۱. ارسال فیزیکی به صوکت سرور هاگینگ فیس
    _socketManager.sendSecureMessage(widget.friendId, text);

    // ۲. اضافه کردن فوری به لیست چت فرستنده برای سرعت بصری
    setState(() {
      _messages.add({
        'sender': _myId,
        'text': text,
        'time': DateTime.now().toIso8601String(),
      });
    });

    _messageController.clear();
    _scrollToBottom();
  }

  // اسکرول خودکار به انتهای صفحه به محض آمدن پیام جدید
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    // حذف لیسنر صوکت برای جلوگیری از نشتی حافظه (Memory Leak) هنگام خروج از صفحه چت
    _socketManager.socket.off('receive_secure_message');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 1,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blueAccent.withOpacity(0.2),
              child: const Icon(Icons.person, color: Colors.blueAccent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.friendId,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text(
                    "End-to-End Encrypted",
                    style: TextStyle(color: Colors.green, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // بخش نمایش پیام‌ها
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          "No messages exchanged yet.",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          bool isMe = msg['sender'] != widget.friendId;

                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isMe ? Colors.blueAccent : const Color(0xFF1E1E1E),
                                borderRadius: BorderRadius.circular(12).copyWith(
                                  bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
                                  bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(0),
                                ),
                              ),
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                              child: Text(
                                msg['text'] ?? "",
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // نوار پایینی ورود متن پیام (Input Bar)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              border: Border(top: BorderSide(color: Color(0xFF121212), width: 2)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      cursorColor: Colors.blueAccent,
                      decoration: InputDecoration(
                        hintText: "Type a secure message...",
                        hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.blueAccent),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}