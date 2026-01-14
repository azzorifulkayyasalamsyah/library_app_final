// Model data untuk menyimpan informasi buku
class Book {
  // ID buku sebagai string numerik pendek
  final String id;
  // Judul buku yang ditampilkan ke user
  String title;
  // Nama penulis buku
  String author;
  // Path file PDF di aset atau storage
  String pdfPath;
  // Jumlah stok buku yang tersedia
  int stock; // mutable karena berubah saat pinjam / return

  // Konstruktor untuk membuat instance Book
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.pdfPath,
    this.stock = 3,
  });

  /// Konversi ke JSON (untuk SharedPreferences)
  // Serialize properti buku ke Map
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'pdfPath': pdfPath,
    'stock': stock,
  };

  /// Ambil dari JSON (aman untuk data lama)
  // Factory constructor untuk deserialisasi dari map
  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: json['id'],
    title: json['title'],
    author: json['author'],
    pdfPath: json['pdfPath'],
    stock: json['stock'] ?? 3,
  );
}
