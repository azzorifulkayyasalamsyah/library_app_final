// Import penyimpanan lokal untuk menyimpan daftar buku
// (UUID tidak lagi digunakan karena ID numerik untuk buku)
import '../core/storage/local_storage.dart';
// Import model Book
import '../models/book_model.dart';
// Import generator ID untuk membuat ID buku numerik
import '../core/utils/id_generator.dart';

// Service untuk operasi CRUD pada koleksi buku
class BookService {
  // Key untuk menyimpan daftar buku
  static const _key = 'books';

  // Ambil semua buku dari storage, kembalikan list kosong jika tidak ada
  static Future<List<Book>> getBooks() async {
    final data = await LocalStorage.read(_key);
    if (data == null) return [];
    return (data as List).map((e) => Book.fromJson(e)).toList();
  }

  // Tambah buku baru ke daftar
  static Future<void> addBook(Book book) async {
    final books = await getBooks();
    books.add(book);
    await _save(books);
  }

  // Perbarui data buku yang sudah ada
  static Future<void> updateBook(Book book) async {
    final books = await getBooks();
    final index = books.indexWhere((b) => b.id == book.id);
    if (index != -1) {
      books[index] = book;
      await _save(books);
    }
  }

  // Hapus buku berdasarkan ID
  static Future<void> deleteBook(String id) async {
    final books = await getBooks();
    books.removeWhere((b) => b.id == id);
    await _save(books);
  }

  // Simpan daftar buku ke storage
  static Future<void> _save(List<Book> books) async {
    await LocalStorage.save(_key, books.map((b) => b.toJson()).toList());
  }

  /// Hapus semua buku dari penyimpanan
  // Operasi destruktif: gunakan dengan hati-hati
  static Future<void> clearAll() async {
    await LocalStorage.remove(_key);
  }

  // Buat instance Book baru dengan ID otomatis
  static Book create({
    required String title,
    required String author,
    required String pdfPath,
  }) {
    return Book(
      id: IdGenerator.generateBookId(),
      title: title,
      author: author,
      pdfPath: pdfPath,
      stock: 3,
    );
  }
}
