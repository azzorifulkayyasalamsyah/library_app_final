// Halaman profil untuk pengguna customer
import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/borrow_service.dart';
import '../auth/login_page.dart';
import '../profile_edit_page.dart';

class CustomerProfilePage extends StatefulWidget {
  const CustomerProfilePage({super.key});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  User? _user; // data user saat ini (null jika tidak ada session)
  int _historyCount = 0; // jumlah riwayat peminjaman milik user
  bool _loading = true; // flag loading saat mengambil data dari storage

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  // Ambil session saat ini dan hitung jumlah history
  Future<void> _loadSession() async {
    final u = await AuthService.session(); // ambil user dari session
    int count = 0; // default count
    if (u != null) {
      final hist = await BorrowService.history(u.id); // ambil history user
      count = hist.length; // hitung jumlah history
    }

    // update state UI
    setState(() {
      _user = u;
      _historyCount = count;
      _loading = false; // selesai loading
    });
  }

  // Logout: hapus session dan kembali ke halaman Login
  Future<void> _logout() async {
    await AuthService.logout(); // hapus session dari LocalStorage
    if (!mounted) return; // pastikan widget masih mounted sebelum navigasi
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ), // pindah ke halaman login
    );
  }

  // Hapus akun pengguna setelah konfirmasi
  Future<void> _deleteAccount() async {
    if (_user == null) return; // tidak ada session, hentikan
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus Akun'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus akun ini? Semua history akan dihapus dan Anda akan keluar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false), // batal
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), // konfirmasi hapus
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // jika dikonfirmasi, hapus user dan history terkait
    if (confirm == true) {
      await AuthService.deleteUser(
        _user!.id,
      ); // layanan menghapus user & history
      if (!mounted) return;
      // tunjukkan notifikasi bahwa akun telah dihapus
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Akun dihapus')));
      // kembali ke halaman Login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // tampilkan indikator loading saat sedang mengambil data
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // jika tidak ada session aktif, tampilkan pesan dan tombol untuk login
    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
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
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(),
                    ), // navigasi ke login
                  );
                },
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    // Tampilan profil pengguna yang lebih menarik
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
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
                  Theme.of(context).primaryColor.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundImage: _user!.profilePhoto == null
                      ? null
                      : FileImage(File(_user!.profilePhoto!)),
                  child: _user!.profilePhoto == null
                      ? Text(
                          _user!.username.isNotEmpty
                              ? _user!.username[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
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
                  'ID: ${_user!.id}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Role: ${_user!.role}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'History peminjaman: $_historyCount',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileEditPage(user: _user!),
                      ),
                    );
                    if (res == true) await _loadSession();
                  },
                  child: const Text('Edit Profil'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _logout,
              child: const Text('Logout'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              onPressed: _deleteAccount,
              child: const Text(
                'Hapus Akun',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
