import 'package:flutter/material.dart';
import '../database/secure_db_manager.dart';
import 'add_friend_screen.dart';
import 'individual_chat_screen.dart';
import 'token_login_screen.dart'; // ایمپورت صفحه ورود برای شوت کردن کاربر باطل شده
import '../network/socket_manager.dart'; // اتصال لایه شبکه صوکت

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _dbManager = SecureDbManager();
  String _myInviteId = "Reloding...";
  List<String> _friendsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initialLoad();
    _startTokenRevocationListener();
  }

  // فعال‌سازی آنی لایه شنود حذف توکن از سرور به محض باز شدن برنامه
  void _startTokenRevocationListener() {
    SocketManager().socket.on('auth_error', (errorMsg) {
      if (mounted) {
        // هدایت فوری کاربر به صفحه لاگین در صورت ابطال توکن یا ورود همزمان دستگاه دیگر
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const TokenLoginScreen()),
          (route) => false,
        );
      }
    });
  }

  // بارگذاری همزمان آیدی دعوت و لیست دوستان کارمند
  Future<void> _initialLoad() async {
    // ۱. اطمینان از اتصال صوکت به سرور هاگینگ فیس
    await SocketManager().initSocket();

    // ۲. دریافت یا تولید آیدی دعوت اختصاصی دستگاه
    String myId = await _dbManager.getOrCreateInviteId();

    // ۳. خواندن لیست دوستان از دیتابیس (سازگار با وب و موبایل)
    List<String> rawData = await _dbManager.readData();
    List<String> cleanFriends = [];

    for (var line in rawData) {
      if (line.startsWith("FRIEND_ADDED:")) {
        String id = line.replaceFirst("FRIEND_ADDED:", "").trim();
        if (id.isNotEmpty && !cleanFriends.contains(id)) {
          cleanFriends.add(id);
        }
      }
    }

    if (mounted) {
      setState(() {
        _myInviteId = myId;
        _friendsList = cleanFriends;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text(
          "ChatPROX Network",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1, color: Colors.blueAccent),
            onPressed: () {
              // هدایت به صفحه افزودن دوست و رفرش خودکار لیست پس از بازگشت کارمند
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddFriendScreen()),
              ).then((_) => _initialLoad());
            },
            tooltip: "Add Friend",
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : Column(
              children: [
                // بنر لاکچری و اختصاصی نمایش آیدی شبکه PROX
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("MY PROX ID", style: TextStyle(color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 4),
                          Text(
                            _myInviteId,
                            style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const Icon(Icons.security, color: Colors.blueAccent, size: 28),
                    ],
                  ),
                ),

                // لیست کانال‌های چت رمزنگاری شده
                Expanded(
                  child: _friendsList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.forum_outlined, size: 64, color: Colors.grey[800]),
                              const SizedBox(height: 12),
                              const Text(
                                "No secure conversations yet.",
                                style: TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const AddFriendScreen()),
                                  ).then((_) => _initialLoad());
                                },
                                icon: const Icon(Icons.add, color: Colors.blueAccent),
                                label: const Text("Add your first connection", style: TextStyle(color: Colors.blueAccent)),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _friendsList.length,
                          itemBuilder: (context, index) {
                            String friendId = _friendsList[index];
                            return Card(
                              color: const Color(0xFF1E1E1E),
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blueAccent.withOpacity(0.2),
                                  child: const Icon(Icons.person, color: Colors.blueAccent),
                                ),
                                title: Text(
                                  friendId,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                ),
                                subtitle: const Text(
                                  "Encrypted Channel • Tap to open",
                                  style: TextStyle(color: Colors.grey, fontSize: 11),
                                ),
                                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                                onTap: () {
                                  // هدایت به صفحه گفتگو انفرادی با آیدی مشخص
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => IndividualChatScreen(friendId: friendId),
                                    ),
                                  ).then((_) => _initialLoad()); // رفرش وضعیت پس از خروج از چت
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}