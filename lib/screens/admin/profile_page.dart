// Halaman profil untuk role admin
import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/book_service.dart';
import '../../services/borrow_service.dart';
import '../auth/login_page.dart';
import '../profile_edit_page.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  User? _user; // data admin yang sedang login
  bool _loading = true; // flag saat mengambil data

  // statistik yang akan ditampilkan pada dashboard admin
  int _totalUsers = 0; // jumlah user terdaftar
  int _totalBooks = 0; // jumlah buku
  int _totalBorrows = 0; // total record peminjaman
  int _activeBorrows = 0; // jumlah peminjaman aktif (belum dikembalikan)

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  // Ambil session dan statistik aplikasi untuk ditampilkan di dashboard admin
  Future<void> _loadSession() async {
    final u = await AuthService.session(); // ambil admin dari session

    // ambil data untuk menghitung statistik
    final users = await AuthService.getAllUsers();
    final books = await BookService.getBooks();
    final borrows = await BorrowService.getAll();

    // update state dengan hasil perhitungan
    setState(() {
      _user = u;
      _totalUsers = users.length; // jumlah user
      _totalBooks = books.length; // jumlah buku
      _totalBorrows = borrows.length; // total peminjaman
      _activeBorrows = borrows
          .where((b) => b.status == 'dipinjam')
          .length; // yang aktif
      _loading = false; // selesai loading
    });
  }

  // Logout admin dan kembali ke halaman login
  Future<void> _logout() async {
    await AuthService.logout(); // hapus session
    if (!mounted) return; // jika widget sudah unmounted, jangan navigasi
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil Admin')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tidak ada session aktif'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    // Tampilan profil admin yang lebih menarik dan informatif
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final res = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileEditPage(user: _user!),
                ),
              );
              if (res == true) {
                await _loadSession();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: _user!.profilePhoto == null
                      ? null
                      : FileImage(File(_user!.profilePhoto!)),
                  backgroundColor: Colors.deepPurple,
                  child: _user!.profilePhoto == null
                      ? Text(
                          _user!.username.isNotEmpty
                              ? _user!.username[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _user!.username,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Admin',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ID: ${_user!.id}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard('Users', '$_totalUsers', Icons.people, context),
              _statCard('Books', '$_totalBooks', Icons.menu_book, context),
              _statCard('Borrows', '$_totalBorrows', Icons.history, context),
              _statCard(
                'Active',
                '$_activeBorrows',
                Icons.book_online,
                context,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Control',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Reset seluruh data aplikasi (users, books, history). Gunakan dengan hati-hati.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () async {
                            final adminUser = TextEditingController(
                              text: 'admin',
                            );
                            final adminPass = TextEditingController(
                              text: 'admin123',
                            );
                            final custUser = TextEditingController(
                              text: 'customer',
                            );
                            final custPass = TextEditingController(
                              text: 'customer123',
                            );

                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                final confirmController =
                                    TextEditingController();
                                return StatefulBuilder(
                                  builder: (context, setState) => AlertDialog(
                                    title: const Text('Reset Semua Data'),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        children: [
                                          const Text(
                                            'Semua data (users, books, history) akan dihapus.',
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: adminUser,
                                            decoration: const InputDecoration(
                                              labelText: 'Admin Username',
                                            ),
                                          ),
                                          TextField(
                                            controller: adminPass,
                                            decoration: const InputDecoration(
                                              labelText: 'Admin Password',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: custUser,
                                            decoration: const InputDecoration(
                                              labelText: 'Customer Username',
                                            ),
                                          ),
                                          TextField(
                                            controller: custPass,
                                            decoration: const InputDecoration(
                                              labelText: 'Customer Password',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Ketik "RESET" untuk konfirmasi:',
                                          ),
                                          TextField(
                                            controller: confirmController,
                                            onChanged: (_) => setState(() {}),
                                            decoration: const InputDecoration(
                                              labelText:
                                                  'Ketik RESET untuk lanjut',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('BATAL'),
                                      ),
                                      TextButton(
                                        onPressed:
                                            confirmController.text == 'RESET'
                                            ? () => Navigator.pop(context, true)
                                            : null,
                                        child: const Text(
                                          'RESET',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );

                            // Jika user mengonfirmasi, jalankan reset dan navigasikan ke halaman login
                            if (confirmed == true) {
                              await AuthService.resetAllData(
                                adminUsername: adminUser.text,
                                adminPassword: adminPass.text,
                                customerUsername: custUser.text,
                                customerPassword: custPass.text,
                              );

                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Reset selesai. Silakan login ulang.',
                                  ),
                                ),
                              );

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                              );
                            }
                          },
                          child: const Text('RESET SEMUA DATA'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _logout,
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu statistik kecil (Users, Books, Borrows, Active)
  Widget _statCard(
    String title,
    String value,
    IconData icon,
    BuildContext context,
  ) {
    return Container(
      width: 160, // lebar card stat
      padding: const EdgeInsets.all(12), // padding internal
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // warna latar sesuai tema
        borderRadius: BorderRadius.circular(8), // radius sudut
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), // bayangan halus
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // icon stat di samping judul
              Icon(icon, size: 20, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              // judul stat
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          // nilai stat (angka besar)
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
