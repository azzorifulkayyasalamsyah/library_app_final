// Import UUID (digunakan untuk id peminjaman)
import 'package:uuid/uuid.dart';
// Import LocalStorage wrapper yang menyimpan data sederhana pada perangkat
import '../core/storage/local_storage.dart';
// Import definisi model Borrow untuk konversi JSON <-> objek
import '../models/borrow_model.dart';
// Import BookService agar bisa memperbarui stok buku saat pinjam/kembali
import '../services/book_service.dart';

// Enum yang merepresentasikan hasil dari operasi peminjaman
// success: berhasil, outOfStock: stok tidak mencukupi,
// duplicateTitle: user sudah meminjam judul yang sama,
// notFound: buku/user tidak ditemukan, error: kesalahan lain
enum BorrowResult { success, outOfStock, duplicateTitle, notFound, error }

class BorrowService {
  // Key penyimpanan untuk daftar peminjaman
  static const _key = 'borrows';

  /// Ambil semua data peminjaman
  // Jika tidak ada data, kembalikan list kosong agar pemanggil tidak perlu menangani null
  static Future<List<Borrow>> getAll() async {
    // baca data mentah dari LocalStorage berdasarkan key
    final data = await LocalStorage.read(_key);
    // jika belum ada data tersimpan, kembalikan list kosong
    if (data == null) return [];
    // konversi setiap item JSON menjadi objek Borrow dan kembalikan sebagai List<Borrow>
    return (data as List).map((e) => Borrow.fromJson(e)).toList();
  }

  /// Simpan
  // Simpan list peminjaman ke storage dalam format JSON
  static Future<void> _save(List<Borrow> borrows) async {
    // serialisasi setiap Borrow menjadi map (toJson) lalu simpan sebagai List
    await LocalStorage.save(_key, borrows.map((e) => e.toJson()).toList());
  }

  /// Pinjam buku
  // Proses peminjaman: cek duplikat, kurangi stok dan tambahkan record peminjaman
  static Future<BorrowResult> borrowBook({
    required String bookId,
    required String userId,
  }) async {
    // ambil daftar buku untuk referensi (judul, stok, dll)
    final books = await BookService.getBooks();
    try {
      // cari buku berdasarkan id; akan melempar jika tidak ditemukan
      final book = books.firstWhere((b) => b.id == bookId);

      // cek apakah user sudah meminjam buku lain dengan judul yang sama dan belum dikembalikan
      final borrows = await getAll();
      for (var br in borrows) {
        if (br.userId == userId && br.status == 'dipinjam') {
          try {
            // cari buku yang terkait dengan peminjaman aktif tersebut
            final existingBook = books.firstWhere((bk) => bk.id == br.bookId);
            // jika judul sama, blokir peminjaman agar user tidak meminjam dua salinan judul sama
            if (existingBook.title == book.title) {
              return BorrowResult.duplicateTitle;
            }
          } catch (_) {
            // jika referensi buku hilang (data inconsistent), abaikan dan lanjutkan
          }
        }
      }

      // jika stok tidak mencukupi, kembalikan status outOfStock
      if (book.stock <= 0) return BorrowResult.outOfStock;

      // kurangi stok lalu simpan perubahan buku
      book.stock -= 1;
      await BookService.updateBook(book);

      // tambahkan record peminjaman baru ke list
      borrows.add(
        Borrow(
          id: const Uuid().v4(), // id unik untuk peminjaman
          bookId: bookId,
          userId: userId,
          borrowDate: DateTime.now(),
          dueDate: DateTime.now().add(
            const Duration(days: 3),
          ), // default durasi pinjam 3 hari
        ),
      );

      // simpan perubahan pada storage
      await _save(borrows);
      return BorrowResult.success; // kembalikan hasil sukses
    } catch (_) {
      // jika buku tidak ditemukan atau ada error lain, kembalikan notFound
      return BorrowResult.notFound;
    }
  }

  /// Cek apakah user dapat membaca (sudah meminjam)
  // Periksa apakah ada record aktif untuk user dan buku
  static Future<bool> canRead({
    required String bookId,
    required String userId,
  }) async {
    // ambil semua peminjaman
    final borrows = await getAll();
    try {
      // cari record yang sesuai: bookId, userId, dan status masih 'dipinjam'
      borrows.firstWhere(
        (br) =>
            br.bookId == bookId &&
            br.userId == userId &&
            br.status == 'dipinjam',
      );
      // jika ditemukan, berarti user dapat membaca
      return true;
    } catch (_) {
      // jika tidak ditemukan atau terjadi error, kembalikan false
      return false;
    }
  }

  /// Kembalikan buku manual
  // Tandai peminjaman sebagai dikembalikan dan tambahkan stok
  static Future<void> returnBook(String borrowId) async {
    // ambil semua peminjaman
    final borrows = await getAll();
    try {
      // cari record peminjaman berdasarkan id
      final borrow = borrows.firstWhere((b) => b.id == borrowId);

      // jika sudah dikembalikan, tidak perlu melakukan apa-apa
      if (borrow.status == 'dikembalikan') return;

      // set status menjadi dikembalikan
      borrow.status = 'dikembalikan';

      // tambahkan stok pada buku terkait dan simpan perubahan
      final books = await BookService.getBooks();
      final book = books.firstWhere((b) => b.id == borrow.bookId);
      book.stock += 1; // tambahkan satu ke stok

      await BookService.updateBook(book); // simpan perubahan stok
      await _save(borrows); // simpan update status peminjaman
    } catch (_) {
      // jika record tidak ditemukan, abaikan tanpa melempar error
    }
  }

  /// AUTO RETURN
  // Proses otomatis mengembalikan peminjaman yang sudah melewati jatuh tempo
  static Future<void> autoReturn() async {
    final borrows = await getAll(); // ambil semua peminjaman
    bool updated = false; // flag jika ada perubahan

    for (var borrow in borrows) {
      // jika status masih dipinjam dan waktu sekarang lewat dueDate
      if (borrow.status == 'dipinjam' &&
          DateTime.now().isAfter(borrow.dueDate)) {
        // ubah status jadi dikembalikan
        borrow.status = 'dikembalikan';

        final books = await BookService.getBooks();
        try {
          // tambahkan stok pada buku terkait
          final book = books.firstWhere((b) => b.id == borrow.bookId);
          book.stock += 1;
          await BookService.updateBook(book);
        } catch (_) {
          // jika buku tidak ditemukan, abaikan dan lanjutkan
        }

        updated = true; // tandai ada perubahan
      }
    }

    // jika ada perubahan, simpan kembali daftar peminjaman
    if (updated) {
      await _save(borrows);
    }
  }

  /// History customer
  // Kembalikan list peminjaman untuk user tertentu
  static Future<List<Borrow>> history(String userId) async {
    // ambil semua peminjaman lalu filter berdasarkan userId
    final borrows = await getAll();
    return borrows.where((b) => b.userId == userId).toList();
  }

  /// Hapus history yang sudah dikembalikan untuk user tertentu
  // Mengembalikan jumlah record yang dihapus
  static Future<int> clearReturnedUserHistory(String userId) async {
    final borrows = await getAll(); // ambil semua peminjaman
    // pilih yang milik user dan sudah dikembalikan
    final deletable = borrows
        .where((b) => b.userId == userId && b.status == 'dikembalikan')
        .toList();
    // jika tidak ada yang bisa dihapus, kembalikan 0
    if (deletable.isEmpty) return 0;
    // sisakan semua record kecuali yang sudah dikembalikan milik user
    final remaining = borrows
        .where((b) => !(b.userId == userId && b.status == 'dikembalikan'))
        .toList();
    // simpan sisa record
    await _save(remaining);
    // kembalikan jumlah record yang dihapus
    return deletable.length;
  }

  /// Hapus semua history (digunakan untuk penghapusan akun)
  static Future<void> removeAllUserHistory(String userId) async {
    final borrows = await getAll(); // ambil semua peminjaman
    final remaining = borrows
        .where((b) => b.userId != userId)
        .toList(); // filter out milik user
    await _save(remaining); // simpan sisa
  }

  /// Hapus semua data peminjaman
  static Future<void> clearAll() async {
    await LocalStorage.remove(_key); // hapus key dari storage
  }

  /// Backwards-compatible alias
  static Future<List<Borrow>> getAllBorrows() async => getAll();
}
