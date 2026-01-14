import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../core/crypto/simple_crypto.dart';

class ProfileEditPage extends StatefulWidget {
  final User user;

  const ProfileEditPage({super.key, required this.user});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  // controller untuk input username
  late TextEditingController _usernameController;
  // controller untuk input password lama saat verifikasi
  late TextEditingController _currentPwdController;
  // controller untuk input password baru
  late TextEditingController _newPwdController;
  // controller untuk konfirmasi password baru
  late TextEditingController _confirmPwdController;
  // path file foto yang dipilih (nullable)
  String? _pickedPath;
  // flag untuk menonaktifkan tombol saat menyimpan
  bool _saving = false;
  // picker untuk memilih gambar dari galeri
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // inisialisasi controller dengan nilai awal dari user yang dikirim
    _usernameController = TextEditingController(text: widget.user.username);
    _currentPwdController = TextEditingController();
    _newPwdController = TextEditingController();
    _confirmPwdController = TextEditingController();
    // ambil foto profil saat ini (jika ada)
    _pickedPath = widget.user.profilePhoto;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _currentPwdController.dispose();
    _newPwdController.dispose();
    _confirmPwdController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _pickedPath = file.path);
    }
  }

  Future<void> _save() async {
    final username = _usernameController.text.trim();
    final currentPwd = _currentPwdController.text;
    final newPwd = _newPwdController.text;
    final confirmPwd = _confirmPwdController.text;

    if (username.isEmpty) return;

    // Jika user ingin mengganti password: validasi
    if (newPwd.isNotEmpty || confirmPwd.isNotEmpty) {
      if (newPwd != confirmPwd) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password baru dan konfirmasi tidak sama'),
          ),
        );
        return;
      }

      // Verifikasi password lama
      final currentHash = SimpleCrypto.hash(currentPwd);
      if (currentHash != widget.user.password) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Password lama salah')));
        return;
      }
    }

    setState(() => _saving = true);

    final updated = User(
      id: widget.user.id,
      username: username,
      password: newPwd.isNotEmpty
          ? SimpleCrypto.hash(newPwd)
          : widget.user.password,
      role: widget.user.role,
      profilePhoto: _pickedPath,
    );

    await AuthService.updateUser(updated);

    setState(() => _saving = false);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 48,
                backgroundImage: _pickedPath == null
                    ? null
                    : FileImage(File(_pickedPath!)),
                child: _pickedPath == null
                    ? const Icon(Icons.camera_alt, size: 36)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ubah Password (opsional)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _currentPwdController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password Lama'),
            ),
            TextField(
              controller: _newPwdController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password Baru'),
            ),
            TextField(
              controller: _confirmPwdController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Password Baru',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text('SIMPAN PERUBAHAN'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
