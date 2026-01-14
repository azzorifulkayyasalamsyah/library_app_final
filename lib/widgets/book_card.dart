// Widget kartu yang menampilkan ringkasan buku dan aksi (pinjam / baca)
import 'package:flutter/material.dart'; // import UI utama Flutter
// Model Book yang merepresentasikan data buku (id, title, author, stock, dll)
import '../models/book_model.dart';
// BorrowService untuk melakukan aksi peminjaman dan pengecekan terkait
import '../services/borrow_service.dart';
// PdfReaderPage untuk membuka buku yang sudah dipinjam
import '../screens/customer/pdf_reader_page.dart';

// Stateless widget karena BookCard tidak membutuhkan state internal
class BookCard extends StatelessWidget {
  // instance buku yang ditampilkan pada kartu
  final Book book; // data buku (judul, penulis, stok, id)
  // ID user yang melakukan aksi (diperlukan untuk membuat record peminjaman)
  final String userId;
  // Callback opsional yang dipanggil setelah peminjaman berhasil (mis. refresh list)
  final VoidCallback? onBorrow;

  const BookCard({
    super.key,
    required this.book,
    required this.userId,
    this.onBorrow,
  });

  @override
  Widget build(BuildContext context) {
    // Kembalikan Card yang berisi info buku dan tombol aksi
    return Card(
      elevation: 6, // elevasi untuk bayangan
      shadowColor: Colors.black12, // warna bayangan
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ), // sudut membulat
      child: Padding(
        padding: const EdgeInsets.all(12), // jarak dalam card
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // posisi elemen ke kiri
          children: [
            // Thumbnail / Cover image (coba ambil dari asset, jika tidak ada tampilkan icon PDF)
            ClipRRect(
              borderRadius: BorderRadius.circular(
                8,
              ), // pembulatan pada thumbnail
              child: SizedBox(
                height: 96, // tinggi thumbnail
                width: double.infinity, // lebar penuh
                child: Image.asset(
                  'assets/images/${book.id}.png', // path asset berdasarkan id buku
                  fit: BoxFit.cover, // cover agar memenuhi kotak
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[100], // background fallback
                    child: const Center(
                      child: Icon(
                        Icons.picture_as_pdf, // icon fallback
                        size: 48,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8), // spasi vertikal
            // Judul (uppercase untuk konsistensi tampilan)
            Text(
              book.title.toUpperCase(), // judul uppercase
              maxLines: 2, // batasi 2 baris
              overflow: TextOverflow.ellipsis, // potong jika terlalu panjang
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ), // style judul
            ),

            // Penulis
            Text(
              book.author, // tampilkan nama penulis
              maxLines: 1, // satu baris
              overflow: TextOverflow.ellipsis, // potong jika terlalu panjang
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ), // style penulis
            ),

            const Spacer(), // dorong elemen berikutnya ke bawah
            // Stok
            Text(
              'Stok: ${book.stock}', // tampilkan jumlah stok
              style: TextStyle(
                color: book.stock > 0
                    ? Colors.green
                    : Colors.red, // warna berdasarkan ketersediaan
                fontWeight: FontWeight.w600, // ketebalan teks
              ),
            ),

            const SizedBox(height: 8), // spasi
            // Tombol aksi (rapi, ukuran seragam)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    // tombol dinonaktifkan jika stok 0
                    onPressed: book.stock == 0
                        ? null
                        : () async {
                            // panggil service peminjaman dan tangani hasilnya
                            final result = await BorrowService.borrowBook(
                              bookId: book.id,
                              userId: userId,
                            );

                            String
                            message; // pesan yang akan ditampilkan ke user
                            bool ok = false; // flag sukses
                            switch (result) {
                              case BorrowResult.success:
                                message = 'Buku berhasil dipinjam';
                                ok = true; // tandai sukses
                                break;
                              case BorrowResult.outOfStock:
                                message = 'Stok habis'; // stok tidak cukup
                                break;
                              case BorrowResult.duplicateTitle:
                                message =
                                    'Anda sudah meminjam buku dengan judul yang sama'; // blokir peminjaman duplikat judul
                                break;
                              default:
                                message =
                                    'Gagal meminjam buku'; // penanganan default error
                            }

                            // tampilkan snackbar result
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(message)));

                            // jika sukses dan ada callback onBorrow, panggil untuk refresh
                            if (ok && onBorrow != null) onBorrow!();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A2CBC), // warna tombol
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ), // padding vertikal
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          20,
                        ), // radius tombol
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ), // gaya teks tombol
                    ),
                    child: const Text('Pinjam'), // label tombol
                  ),
                ),

                const SizedBox(width: 8), // spasi antar tombol

                SizedBox(
                  width: 44, // ukuran tombol kecil
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () async {
                      // cek apakah user sudah meminjam buku ini (status dipinjam)
                      final allowed = await BorrowService.canRead(
                        bookId: book.id,
                        userId: userId,
                      );

                      // jika belum meminjam, tampilkan pesan
                      if (!allowed) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Anda belum meminjam buku ini'),
                          ),
                        );
                        return; // jangan lanjutkan ke pembaca PDF
                      }

                      // jika boleh, navigasikan ke pembaca PDF
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PdfReaderPage(book: book),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero, // hilangkan padding default
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8), // radius tombol
                      ),
                    ),
                    child: const Icon(
                      Icons.menu_book_outlined,
                    ), // icon tombol baca
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
