import 'package:flutter/material.dart';
import 'custom_bottom_nav.dart';

/// BottomNavWrapper — widget BottomNav siap pakai untuk screen form/detail.
///
/// Dipakai di screen yang dibuka via Navigator.push (bukan tab utama),
/// sehingga tidak punya akses ke state MainScreen.
///
/// Ketika user tap tab, otomatis pop semua route sampai root
/// lalu navigasi ke route yang sesuai.
///
/// Penggunaan:
/// ```dart
/// bottomNavigationBar: BottomNavWrapper(currentIndex: 0),
/// ```
class BottomNavWrapper extends StatelessWidget {
  /// Index tab yang sedang aktif (sesuai posisi fitur di BottomNav).
  /// Siswa:  0=Aktivitas 1=Kalender 2=Home 3=Kelola 4=SOP
  /// Mentor: 0=Aktivitas 1=Proposal 2=Home 3=RAB    4=SOP
  final int currentIndex;
  final bool isMentor;

  const BottomNavWrapper({
    super.key,
    required this.currentIndex,
    this.isMentor = false,
  });

  static const _siswaRoutes = [
    '/aktivitas',
    '/kalender',
    '/dashboard-siswa',
    '/kelompok',
    '/sop',
  ];

  static const _mentorRoutes = [
    '/mentor/aktivitas',
    '/mentor/proposal',
    '/dashboard-mentor',
    '/mentor/rab',
    '/sop',
  ];

  @override
  Widget build(BuildContext context) {
    return CustomBottomNav(
      currentIndex: currentIndex,
      isMentor: isMentor,
      onTap: (index) {
        final routes = isMentor ? _mentorRoutes : _siswaRoutes;
        final targetRoute = routes[index];

        // Kalau sudah di tab yang sama, tidak perlu navigasi
        if (index == currentIndex) return;

        // Pop semua sampai root lalu push named route
        Navigator.of(context).pushNamedAndRemoveUntil(
          targetRoute,
          (route) => false,
        );
      },
    );
  }
}
