// Titik masuk aplikasi Flutter
import 'package:flutter/material.dart';
import 'app/app.dart';

// Re-export App untuk penggunaan di tempat lain jika perlu
export 'app/app.dart';

// Fungsi main menjalankan widget root aplikasi
void main() {
  runApp(const MyApp());
}
