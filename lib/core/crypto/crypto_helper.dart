class CryptoHelper {
  // شبیه‌سازی انکودر: متن عادی را به متن رمزگذاری شده تبدیل می‌کند
  static String encodeMessage(String plainText) {
    // یک رمزگذاری ساده بر اساس جابجایی کاراکترها (Base64 شبیه‌سازی شده)
    final bytes = plainText.codeUnits;
    final encoded = bytes.map((byte) => byte + 3).toList(); // تغییر مقدار بایت‌ها
    return "ENC_${String.fromCharCodes(encoded)}";
  }

  // موتور دکودر پیشرفته: متن رمزگذاری شده را به متن روان تبدیل می‌کند
  static String decodeMessage(String encryptedText) {
    if (!encryptedText.startsWith("ENC_")) return encryptedText;
    
    final actualEncrypted = encryptedText.substring(4);
    final bytes = actualEncrypted.codeUnits;
    final decoded = bytes.map((byte) => byte - 3).toList(); // بازگرداندن بایت‌ها به حالت اول
    return String.fromCharCodes(decoded);
  }
}