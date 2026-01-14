// Mengimpor utilitas untuk encoding/decoding JSON
import 'dart:convert';
// Mengimpor shared preferences untuk penyimpanan lokal sederhana
import 'package:shared_preferences/shared_preferences.dart';

// Kelas pembungkus untuk operasi penyimpanan lokal aplikasi
class LocalStorage {
  /// Simpan data (Map / List) ke SharedPreferences
  // Simpan nilai sebagai JSON string untuk kompatibilitas
  static Future<void> save(String key, dynamic value) async {
    // Dapatkan instance SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    // Encode value menjadi JSON string
    final jsonString = jsonEncode(value);
    // Simpan string ke storage dengan key
    await prefs.setString(key, jsonString);
  }

  /// Ambil data dari SharedPreferences
  // Baca secara generik, parsing jika memungkinkan
  static Future<dynamic> read(String key) async {
    // Dapatkan instance SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    // Read generically using `get`, which avoids casting issues when the stored
    // value is a List<String> (legacy) or a String.
    // Ambil nilai mentah dari storage
    final raw = prefs.get(key);
    // Jika kosong, kembalikan null
    if (raw == null) return null;

    // Jika tipe adalah String, coba parse JSON
    if (raw is String) {
      try {
        // Parse JSON string ke objek Dart
        return jsonDecode(raw);
      } catch (_) {
        // Jika gagal, kembalikan string asli
        return raw;
      }
    }

    // Jika tipe adalah List<String> (versi lama), coba parse tiap elemen
    if (raw is List<String>) {
      // Try to parse each element as JSON; otherwise return the string list.
      return raw.map((item) {
        try {
          // Parse item JSON
          return jsonDecode(item);
        } catch (_) {
          // Kembalikan string jika bukan JSON
          return item;
        }
      }).toList();
    }

    // Otherwise return as-is (number, bool, etc.)
    // Jika bukan keduanya, kembalikan nilai mentah
    return raw;
  }

  /// Hapus data tertentu
  // Hapus key spesifik dari SharedPreferences
  static Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// Hapus semua data (opsional, untuk debug)
  // Membersihkan seluruh SharedPreferences (hati-hati)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
