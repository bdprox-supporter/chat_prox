import 'dart:math';

class ProtectProx {
  // جدول رسمی و مکتوب سجاد
  static const Map<String, String> _encryptTable = {
    'A': '1', 'B': '2', 'C': '3', 'D': '4', 'E': 'E', 'F': '6', 'G': '7', 'H': '8', 'I': '9', 'J': '0',
    'K': 'A', 'L': 'B', 'M': 'C', 'N': 'D', '5': 'O', 'P': '6', 'Q': 'G', 'R': 'H', 'S': 'I', 'T': 'J',
    'U': '&', 'V': '!', 'W': '\$', 'X': '#', 'Y': '+', 'Z': '?'
  };

  // پرچم‌های تایید شده سیستم TNSRMoney (بدون کاراکتر منها)
  static const List<String> _tnsrFlags = ['T', 'N', 'S', 'R', '¢', '£', '€'];
  static const List<String> _polSpaces = ['P', 'O', 'L'];

  // موتور کدگذاری اختصاصی ChatPROX
  static String encode(String text) {
    String textUpper = text.toUpperCase();
    
    // اعمال قانون کلمات مفهومی شب و صبح
    textUpper = textUpper.replaceAll("NIGHT", "[[NIGHT]]");
    textUpper = textUpper.replaceAll("MORNING", "[[MORNING]]");
    
    StringBuffer encoded = StringBuffer();
    final random = Random();
    
    for (int i = 0; i < textUpper.length; i++) {
      String char = textUpper[i];
      
      // چک کردن تگ‌های شب و صبح
      if (textUpper.substring(i).startsWith("[[NIGHT]]")) {
        encoded.write("&");
        i += 8;
        continue;
      } else if (textUpper.substring(i).startsWith("[[MORNING]]")) {
        encoded.write("\$");
        i += 10;
        continue;
      }
      
      // اعمال قوانین جایگزینی زمان و فاصله‌ها
      if (char == ':') {
        encoded.write('Y');
      } else if (char == ' ') {
        encoded.write(_polSpaces[random.nextInt(_polSpaces.length)]);
      } else if (char == '#') {
        encoded.write("¢#");
      } else if (RegExp(r'[0-9]').hasMatch(char)) {
        // قانون Limitation و ماسک اعداد با پرچم‌های مجاز
        String flag = _tnsrFlags[random.nextInt(_tnsrFlags.length)];
        encoded.write("$flag$char");
      } else if (_encryptTable.containsKey(char)) {
        encoded.write(_encryptTable[char]);
      } else {
        encoded.write(char);
      }
    }
    return encoded.toString();
  }
}