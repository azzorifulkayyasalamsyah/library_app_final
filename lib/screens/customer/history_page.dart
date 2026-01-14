// Halaman riwayat memerlukan widget dasar Flutter
import 'package:flutter/material.dart';
// BorrowService untuk mengambil dan memodifikasi history
import '../../services/borrow_service.dart';
// Model Borrow untuk memetakan data riwayat
import '../../models/borrow_model.dart';
// AuthService untuk mendapatkan session user saat ini
import '../../services/auth_service.dart';
// BookService & model Book untuk lookup judul dan informasi buku
import '../../services/book_service.dart';
import '../../models/book_model.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Borrow> history = [];
  List<Book> _books = [];

  @override
  void initState() {
    super.initState();
    _load(); // muat data ketika widget diinisialisasi
  }

  // fungsi untuk mengambil session user, history, dan data buku
  Future<void> _load() async {
    final user = await AuthService.session(); // ambil user yang sedang login
    final id = user?.id ?? ''; // jika tidak ada session gunakan string kosong
    history = await BorrowService.history(id); // ambil history milik user
    _books = await BookService.getBooks(); // ambil semua buku untuk lookup
    setState(() {}); // perbarui UI setelah data dimuat
  }

  // helper: cari Book pada cache berdasarkan bookId
  Book? _findBook(String bookId) {
    try {
      return _books.firstWhere(
        (b) => b.id == bookId,
      ); // kembalikan Book jika ditemukan
    } catch (_) {
      return null; // jika tidak ada, kembalikan null
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History Peminjaman'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: () async {
              final user = await AuthService.session();
              if (user == null) return;

              // Hitung berapa record yang bisa dihapus (hanya yang sudah dikembalikan)
              final deletable = history
                  .where((h) => h.status == 'dikembalikan')
                  .toList();
              if (deletable.isEmpty) {
                await showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Info'),
                    content: const Text(
                      'Tidak ada history yang dapat dihapus. Hanya item dengan status "dikembalikan" dapat dihapus.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
                return;
              }

              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Konfirmasi'),
                  content: Text(
                    'Akan menghapus ${deletable.length} record history yang sudah dikembalikan. Lanjutkan?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                final removed = await BorrowService.clearReturnedUserHistory(
                  user.id,
                );
                await _load();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$removed history dihapus')),
                );
              }
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {
          final h = history[index];
          final book = _findBook(h.bookId);
          if (book == null) {
            return Card(
              child: ListTile(
                title: const Text('Buku tidak ditemukan'),
                subtitle: const Text('Status: Tidak ditemukan'),
              ),
            );
          }

          return Card(
            child: ListTile(
              title: Text(book.title),
              subtitle: Text('Status: ${h.status}\nJatuh Tempo: ${h.dueDate}'),
              trailing: h.status == 'dipinjam'
                  ? ElevatedButton(
                      onPressed: () async {
                        await BorrowService.returnBook(h.id);
                        _load();
                      },
                      child: const Text('Kembalikan'),
                    )
                  : const Icon(Icons.check, color: Colors.green),
            ),
          );
        },
      ),
    );
  }
}
