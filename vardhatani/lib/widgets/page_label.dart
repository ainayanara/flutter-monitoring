import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// PageLabel — chip hijau di bawah AppBar sebagai penanda nama halaman aktif.
///
/// Penggunaan:
/// ```dart
/// body: Column(
///   children: [
///     const PageLabel(title: 'Aktivitas Budidaya'),
///     Expanded(child: ...),
///   ],
/// )
/// ```
class PageLabel extends StatelessWidget {
  final String title;

  const PageLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF20AA42),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title,
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}
