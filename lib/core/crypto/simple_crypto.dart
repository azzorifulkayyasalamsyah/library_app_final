// Mengimpor fungsi encode untuk konversi string
import 'dart:convert';
// Mengimpor algoritma hash SHA-256 dari package crypto
import 'package:crypto/crypto.dart';

// Kelas utilitas sederhana untuk hashing password
class SimpleCrypto {
  /// Hash string menggunakan SHA-256
  /// Digunakan untuk password
  // Hash plaintext menjadi representasi heksadesimal
  static String hash(String value) {
    // Encode string ke bytes UTF-8
    final bytes = utf8.encode(value);
    // Hitung digest SHA-256
    final digest = sha256.convert(bytes);
    // Kembalikan digest sebagai string heksadesimal
    return digest.toString();
  }

  /// Verifikasi password (opsional, tapi rapi)
  // Bandingkan hash dari plaintext dengan nilai yang tersimpan
  static bool verify({required String plainText, required String hashedValue}) {
    return hash(plainText) == hashedValue;
  }
}
