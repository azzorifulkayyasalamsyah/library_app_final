// Widget navigasi bawah yang konsisten untuk aplikasi
import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  // Index item aktif saat ini
  final int currentIndex;
  // Callback saat tab ditekan
  final Function(int) onTap;
  // Daftar item untuk bottom nav
  final List<BottomNavigationBarItem> items;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    // Kembalikan widget BottomNavigationBar dengan styling standar
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: items,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.deepPurple,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      backgroundColor: Colors.white,
      elevation: 10,
    );
  }
}
