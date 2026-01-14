// Mengimpor pustaka untuk operasi numerik acak
import 'dart:math';

// Utilitas: buat ID numerik dengan panjang tetap
/// Utility for generating numeric IDs with fixed lengths.
/// Use these to create consistent numeric-only IDs for users and books.
class IdGenerator {
  // Random aman untuk membuat angka acak
  static final Random _rnd = Random.secure();

  // Menghasilkan string angka dengan jumlah digit tertentu
  /// Generate a numeric string of [length] digits.
  static String _numeric(int length) =>
      // Buat list angka lalu gabungkan menjadi string
      List.generate(length, (_) => _rnd.nextInt(10).toString()).join();

  // ID admin terdiri dari 10 digit angka
  /// Admin ID: exactly 10 digits
  static String generateAdminId() => _numeric(10);

  // ID customer terdiri dari 8 digit angka
  /// Customer ID: exactly 8 digits
  static String generateCustomerId() => _numeric(8);

  // ID buku terdiri dari 5 digit angka
  /// Book ID: exactly 5 digits
  static String generateBookId() => _numeric(5);
}
