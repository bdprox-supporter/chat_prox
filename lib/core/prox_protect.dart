class ProtectProx {
  // کلید اختصاصی و محرمانه سجاد به عنوان نمک امنیتی (Master Key)
  static const String _masterSalt = "TNSRMONEY_SCGA_99";

  /// ۱. هسته اصلی رمزنگاری متون قبل از شلیک به شبکه جهانی
  static String encode(String plainText) {
    if (plainText.isEmpty) return "";

    // اعمال قوانین ساختار جدید ضد هکر و حذف کولون‌ها
    String processed = plainText.replaceAll(':', '7').replaceAll(' ', '+');
    
    List<int> bytes = processed.codeUnits;
    StringBuffer cipherBuffer = StringBuffer();

    // الگوریتم چرخشی کاراکترها بر اساس منطق امنیتی PROX
    for (int i = 0; i < bytes.length; i++) {
      int dynamicShift = (bytes[i] + i + _masterSalt.length) % 256;
      
      // تبدیل به هگزادسیمال برای استتار کامل کدهای حساس در فولدرها
      String hexToken = dynamicShift.toRadixString(16).toUpperCase();
      cipherBuffer.write(hexToken.length == 1 ? "0$hexToken" : hexToken);
    }

    // اضافه کردن امضای پروتکل امنیتی در انتهای پکت
    return "${cipherBuffer.toString()}1JL£8+-1£0";
  }

  /// ۲. دکودر معکوس پکت‌ها به محض دریافت از سوکت جهانی
  static String decode(String cipherText) {
    // بررسی اعتبار امضای امنیتی ProtectPROX
    if (!cipherText.endsWith("1JL£8+-1£0")) {
      return "[!] Warning: Unverified Packet Intercepted!";
    }

    // جدا کردن بدنه اصلی از امضا
    String cleanCipher = cipherText.replaceAll("1JL£8+-1£0", "");
    List<int> decodedBytes = [];

    try {
      for (int i = 0; i < cleanCipher.length; i += 2) {
        String hexPair = cleanCipher.substring(i, i + 2);
        int byteValue = int.parse(hexPair, radix: 16);
        
        int originalByte = (byteValue - (i ~/ 2) - _masterSalt.length) % 256;
        if (originalByte < 0) originalByte += 256;
        
        decodedBytes.add(originalByte);
      }

      String processedText = String.fromCharCodes(decodedBytes);
      // بازگرداندن کاراکترها به حالت اولیه چت
      return processedText.replaceAll('+', ' ').replaceAll('7', ':');
    } catch (e) {
      return "[-] Decryption Failed: Packet Damaged.";
    }
  }
}