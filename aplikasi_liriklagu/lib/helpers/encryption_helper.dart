import 'package:encrypt/encrypt.dart';

class EncryptionHelper {
  // Key dan IV harus konsisten untuk enkripsi dan dekripsi
  // catatan: Dalam aplikasi production, key dan IV sebaiknya disimpan dengan aman
  // dan tidak hardcoded seperti ini
  //static final key = Key.fromUtf8('my32lengthsupersecretnooneknosw1');
  static final key = Key.fromLength(32);
  static final iv = IV.fromLength(16);

  static final encrypter = Encrypter(AES(key));

  //mengenkripsi teks menggunakan AES
  /// [plainText] : teks yang akan dienkripsi
  /// Mengembalikan teks terenkripsi dalam bentuk string base64
  static String encryptText(String plainText) {
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return encrypted.base64;
  }

  //mendekripsi teks yang telah dienkripsi
  /// [encryptedText] : teks terenkripsi dalam bentuk string base64
  /// Mengembalikan teks asli yang telah didekripsi
  static String decryptText(String encryptedText) {
    final encrypted = Encrypted.fromBase64(encryptedText);
    final decrypted = encrypter.decrypt(encrypted, iv: iv);
    return decrypted;
  }
}