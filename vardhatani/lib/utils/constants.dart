import 'package:flutter/material.dart';

class AppConstants {
  // ── Base URL ─────────────────────────────────────────────────────────────────
  static const String baseUrl = 'https://vardhatani.my.id/api';
  // static const String baseUrl = 'http://192.168.207.140:8000/api'; // ← HP fisik

  // ── Lokasi Lahan Pelatihan (untuk fitur cuaca) ─────────────────────────────
  // GANTI dengan koordinat lokasi lahan pelatihan kamu yang sebenarnya.
  // Cara cepat ambil koordinat: buka Google Maps, klik kanan di titik lokasi,
  // koordinat (lat, long) akan muncul di menu yang tampil.
  static const double lahanLatitude = -6.9175; // contoh: Bandung
  static const double lahanLongitude = 107.6191; // contoh: Bandung

  // ── Colors ───────────────────────────────────────────────────────────────────
  static const Color bgLight = Color(0xFFF8F9FA);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1B1B1B);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color borderColor = Color(0xFFE0E0E0);

  // Warna filter by
  static const Color yellow = Color(0xFFEEAF00);
  static const Color red = Color(0xFFB50000);
  static const Color blue = Color(0xFF3460C6);

  // Figma primary palette
  static const Color greenDark = Color(0xFF146D2B);
  static const Color greenMain = Color(0xFF1A8C37);
  static const Color greenAccent = Color(0xFF20AA42);
  static const Color greenLight = Color(0xFF4BC267);
  static const Color greenPale = Color(0xFF7AD78F);

  static const List<Color> greenPalette = [
    greenDark,
    greenMain,
    greenAccent,
    greenLight,
    greenPale,
  ];

  static const Color errorRed = Color(0xFFE63946);
  static const Color warningOrange = Color(0xFFF4A261);
  static const Color successGreen = Color(0xFF52B788);

  // ── Warna ikon menu dashboard ──────────────────────────────────────────────
  static const Color menuAktivitasBg = Color(0xFFFBE7C6);
  static const Color menuAktivitasIcon = Color(0xFFD98E2B);

  static const Color menuKalenderBg = Color(0xFFDFF3E1);
  static const Color menuKalenderIcon = Color(0xFF2E9E44);

  static const Color menuKelompokBg = Color(0xFFEDEAF6);
  static const Color menuKelompokIcon = Color(0xFF6C63B5);

  static const Color menuLahanBg = Color(0xFFFDE6D2);
  static const Color menuLahanIcon = Color(0xFFE07A2C);

  static const Color menuSopBg = Color(0xFFFBE0E0);
  static const Color menuSopIcon = Color(0xFFC23B3B);

  static const Color menuProposalBg = Color(0xFFDCEEDD);
  static const Color menuProposalIcon = Color(0xFF1A8C37);

  static const Color menuRabBg = Color(0xFFDCEAFB);
  static const Color menuRabIcon = Color(0xFF2E6FCE);

  // ── Padding & Radius ─────────────────────────────────────────────────────────
  static const double paddingPage = 20.0;
  static const double paddingCard = 16.0;
  static const double radiusCard = 16.0;
  static const double radiusBtn = 12.0;

  // ── SharedPreferences Keys ───────────────────────────────────────────────────
  static const String keyToken = 'auth_token';
  static const String keyRole = 'user_role';
  static const String keyUserId = 'user_id';
  static const String keyNamaDepan = 'user_nama_depan';
  static const String keyNamaBelakang = 'user_nama_belakang';
  static const String keyUsername = 'user_username';
}
