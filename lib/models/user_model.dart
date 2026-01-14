// Model data untuk representasi pengguna aplikasi
class User {
  // ID unik pengguna (numeric string sesuai role)
  final String id;
  // Nama pengguna untuk login dan tampilan
  final String username;
  // Password sudah di-hash menggunakan SHA-256
  final String password; // sudah di-hash (SHA-256)
  // Role pengguna, mis. 'admin' atau 'customer'
  final String role; // admin / customer
  // Jalur file lokal ke foto profil (opsional)
  final String? profilePhoto; // optional local path ke foto profil

  // Konstruktor utama model User
  User({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    this.profilePhoto,
  });

  /// Konversi ke JSON (SharedPreferences)
  // Serialize semua properti menjadi map
  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'password': password,
    'role': role,
    'profilePhoto': profilePhoto,
  };

  /// Ambil dari JSON
  // Factory constructor untuk deserialisasi dari map
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    username: json['username'],
    password: json['password'],
    role: json['role'],
    profilePhoto: json['profilePhoto'],
  );
}
