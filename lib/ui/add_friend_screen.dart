import 'package:flutter/material.dart';
import '../database/secure_db_manager.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen> {
  final _friendIdController = TextEditingController();
  final _dbManager = SecureDbManager();
  bool _isProcessing = false;
  String _myInviteId = "";

  @override
  void initState() {
    super.initState();
    _loadMyId();
  }

  // بارگذاری آیدی خود کاربر برای جلوگیری از اضافه کردن آیدی خودش
  Future<void> _loadMyId() async {
    String myId = await _dbManager.getOrCreateInviteId();
    if (mounted) {
      setState(() {
        _myInviteId = myId;
      });
    }
  }

  // متد افزودن امن دوست به دیتابیس و بازگشت
  Future<void> _handleConnect() async {
    String friendId = _friendIdController.text.trim();

    if (friendId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid PROX ID"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (friendId == _myInviteId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You cannot add your own PROX ID"),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // ذخیره مستقیم آیدی دوست در ساختار دیتابیس لوکال (سازگار با وب و موبایل)
      await _dbManager.writeFriendToList(friendId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Successfully connected to $friendId"),
            backgroundColor: Colors.green,
          ),
        );
        // بازگشت به صفحه اصلی (که به طور خودکار لیست را رفرش خواهد کرد)
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving connection: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _friendIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text(
          "Establish Connection",
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.share_arrival_time_outlined, color: Colors.blueAccent, size: 48),
            const SizedBox(height: 16),
            const Text(
              "Connect to Peer",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Enter the unique PROX Identification token of the node you want to link with. All communication through this channel will be automatically end-to-end encrypted.",
              style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 32),
            
            // فیلد ورودی با استایل فیوچریستی و دارک
            TextField(
              controller: _friendIdController,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              cursorColor: Colors.blueAccent,
              decoration: InputDecoration(
                labelText: "TARGET PROX ID",
                labelStyle: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold),
                hintText: "e.g., PROX-jamshid",
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                prefixIcon: const Icon(Icons.fingerprint, color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[800]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // دکمه اتصال لوکس و عریض
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                onPressed: _isProcessing ? null : _handleConnect,
                child: _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.link, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Secure Link Node",
                            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}