// Import util crypto untuk hashing password
// SimpleCrypto menyediakan fungsi hash untuk menyimpan password
import '../core/crypto/simple_crypto.dart';
// Import LocalStorage wrapper untuk menyimpan data secara lokal
import '../core/storage/local_storage.dart';
// Import model User (struktur data user dan serialisasi JSON)
import '../models/user_model.dart';
// Import BorrowService untuk melakukan operasi pada history ketika menghapus user
import 'borrow_service.dart';
// Import IdGenerator untuk membuat ID numerik khusus role
import '../core/utils/id_generator.dart';

// Layanan otentikasi dan manajemen user sederhana
// Semua method bersifat static untuk kemudahan akses tanpa instance
class AuthService {
  // Key untuk menyimpan daftar user di LocalStorage
  static const _userKey = 'users';
  // Key untuk menyimpan session user saat ini
  static const _sessionKey = 'session';

  /// Inisialisasi user default (sekali saja)
  // Jika belum ada user di storage, buat akun admin dan customer default
  static Future<void> initUsers() async {
    // baca data user yang sudah ada
    final data = await LocalStorage.read(_userKey);
    // jika sudah ada data, tidak perlu inisialisasi
    if (data != null) return;

    // daftar user default: satu admin dan satu customer
    final users = [
      User(
        id: IdGenerator.generateAdminId(), // generate id admin
        username: 'admin',
        password: SimpleCrypto.hash('admin123'), // hash password default
        role: 'admin',
      ),
      User(
        id: IdGenerator.generateCustomerId(), // generate id customer
        username: 'customer',
        password: SimpleCrypto.hash('customer123'), // hash password default
        role: 'customer',
      ),
    ];

    // simpan daftar user default ke storage
    await LocalStorage.save(_userKey, users.map((u) => u.toJson()).toList());
  }

  /// Login
  // Verifikasi username dan password, dan set session saat berhasil
  static Future<User?> login(String username, String password) async {
    // baca daftar user dari storage
    final data = await LocalStorage.read(_userKey);
    // jika tidak ada user terdaftar, login otomatis gagal
    if (data == null) return null;

    // konversi data JSON menjadi list User
    final users = (data as List).map((e) => User.fromJson(e)).toList();
    // hash password input untuk dibandingkan dengan hash yang tersimpan
    final hash = SimpleCrypto.hash(password);

    try {
      // cari user yang cocok username dan password hash-nya
      final user = users.firstWhere(
        (u) => u.username == username && u.password == hash,
      );

      // jika cocok, simpan session (user sedang login)
      await LocalStorage.save(_sessionKey, user.toJson());
      return user; // kembalikan user yang login
    } catch (_) {
      // jika tidak ditemukan, kembalikan null
      return null;
    }
  }

  /// Ambil session
  // Kembali User dari session jika ada, atau null jika tidak ada
  static Future<User?> session() async {
    final data = await LocalStorage.read(_sessionKey); // baca data session
    return data == null ? null : User.fromJson(data); // konversi jika ada
  }

  /// Logout
  // Hapus session saat logout
  static Future<void> logout() async {
    await LocalStorage.remove(_sessionKey); // hapus key session
  }

  /// Register customer
  // Tambah user baru sebagai customer (jika username belum ada)
  static Future<User?> register(String username, String password) async {
    // baca daftar user saat ini
    final data = await LocalStorage.read(_userKey);
    final users = data == null
        ? <User>[]
        : (data as List).map((e) => User.fromJson(e)).toList();

    // Cek apakah username sudah ada (hindari duplikasi username)
    final exists = users.any((u) => u.username == username);
    if (exists) return null; // jika ada, batalkan pendaftaran

    // Buat user baru dengan id customer yang di-generate
    final newUser = User(
      id: IdGenerator.generateCustomerId(),
      username: username,
      password: SimpleCrypto.hash(
        password,
      ), // simpan hash password, bukan plaintext
      role: 'customer',
    );

    // Tambahkan ke daftar dan simpan
    users.add(newUser);
    await LocalStorage.save(_userKey, users.map((u) => u.toJson()).toList());

    // Otomatis login user baru: set session
    await LocalStorage.save(_sessionKey, newUser.toJson());
    return newUser; // kembalikan object user baru
  }

  /// Update user profile (username, profile photo, etc.)
  // Update data user dan sesuaikan session jika perlu
  static Future<void> updateUser(User user) async {
    // baca seluruh daftar user
    final data = await LocalStorage.read(_userKey);
    if (data == null) return; // jika tidak ada, hentikan

    // konversi ke objek User
    final users = (data as List).map((e) => User.fromJson(e)).toList();
    // cari index user yang akan diupdate berdasarkan id
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      // ganti entry user yang lama
      users[index] = user;
      // simpan daftar user yang telah diperbarui
      await LocalStorage.save(_userKey, users.map((u) => u.toJson()).toList());

      // jika user yang diupdate adalah user yang sedang session, perbarui session juga
      final session = await LocalStorage.read(_sessionKey);
      if (session != null) {
        final sUser = User.fromJson(session);
        if (sUser.id == user.id) {
          await LocalStorage.save(_sessionKey, user.toJson());
        }
      }
    }
  }

  /// Hapus akun user dan historynya
  static Future<void> deleteUser(String userId) async {
    // baca daftar user saat ini
    final data = await LocalStorage.read(_userKey);
    if (data == null) return; // jika tidak ada data, berhenti
    // konversi data ke list User
    final users = (data as List).map((e) => User.fromJson(e)).toList();
    // hapus user yang memiliki id sesuai
    users.removeWhere((u) => u.id == userId);
    // simpan daftar user yang telah diupdate
    await LocalStorage.save(_userKey, users.map((u) => u.toJson()).toList());

    // Hapus semua history peminjaman user (termasuk yang masih dipinjam) untuk konsistensi data
    await BorrowService.removeAllUserHistory(userId);

    // Jika user yang dihapus sedang login, hapus session juga
    final session = await LocalStorage.read(_sessionKey);
    if (session != null) {
      final sUser = User.fromJson(session);
      if (sUser.id == userId) {
        await LocalStorage.remove(_sessionKey);
      }
    }
  }

  /// Ambil semua user yang tersimpan
  static Future<List<User>> getAllUsers() async {
    final data = await LocalStorage.read(_userKey); // baca data user
    if (data == null) return []; // jika null, kembalikan list kosong
    return (data as List)
        .map((e) => User.fromJson(e))
        .toList(); // konversi JSON ke model
  }

  /// Reset seluruh data (users, books, borrows, session) lalu buat akun admin dan customer baru
  // Menghapus semua data dan menulis kembali dua akun default
  static Future<void> resetAllData({
    String adminUsername = 'admin',
    String adminPassword = 'admin123',
    String customerUsername = 'customer',
    String customerPassword = 'customer123',
  }) async {
    // Hapus semua data terkait dari LocalStorage
    await LocalStorage.remove(_userKey);
    await LocalStorage.remove(_sessionKey);
    await LocalStorage.remove('books');
    await LocalStorage.remove('borrows');

    // Buat user baru default (admin dan customer)
    final users = [
      User(
        id: IdGenerator.generateAdminId(),
        username: adminUsername,
        password: SimpleCrypto.hash(adminPassword),
        role: 'admin',
      ),
      User(
        id: IdGenerator.generateCustomerId(),
        username: customerUsername,
        password: SimpleCrypto.hash(customerPassword),
        role: 'customer',
      ),
    ];

    // Simpan daftar user baru ke storage
    await LocalStorage.save(_userKey, users.map((u) => u.toJson()).toList());
  }
}
