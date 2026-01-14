// Model untuk merepresentasikan record peminjaman buku
class Borrow {
  // ID unik peminjaman
  final String id;
  // ID buku yang dipinjam (string numerik)
  final String bookId;
  // ID user yang meminjam buku
  final String userId;
  // Tanggal/waktu peminjaman
  final DateTime borrowDate;
  // Tanggal jatuh tempo pengembalian
  final DateTime dueDate;
  // Status peminjaman: dipinjam atau dikembalikan
  String status; // dipinjam / dikembalikan

  // Konstruktor untuk membuat Borrow baru
  Borrow({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.borrowDate,
    required this.dueDate,
    this.status = 'dipinjam',
  });

  /// Konversi ke JSON (SharedPreferences)
  // Serialize properti ke Map untuk penyimpanan
  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'userId': userId,
    'borrowDate': borrowDate.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'status': status,
  };

  /// Ambil dari JSON
  // Deserialisasi dari map ke objek Borrow
  factory Borrow.fromJson(Map<String, dynamic> json) => Borrow(
    id: json['id'],
    bookId: json['bookId'],
    userId: json['userId'],
    borrowDate: DateTime.parse(json['borrowDate']),
    dueDate: DateTime.parse(json['dueDate']),
    status: json['status'] ?? 'dipinjam',
  );
}
