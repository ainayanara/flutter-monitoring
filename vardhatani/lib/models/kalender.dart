import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../utils/json_parser.dart';

class KalenderModel {
  final int id;
  final int idLahan;
  final int? idKomoditas;
  final String namaTahapan;
  final String namaKegiatan;
  final String? komoditas;
  final String tipeLahan;
  final String? jenisLahan;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final List<dynamic>? aktivitas;

  KalenderModel({
    required this.id,
    required this.idLahan,
    this.idKomoditas,
    required this.namaTahapan,
    required this.namaKegiatan,
    this.komoditas,
    required this.tipeLahan,
    this.jenisLahan,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    this.aktivitas,
  });

  factory KalenderModel.fromJson(Map<String, dynamic> json) {
    return KalenderModel(
      id: toInt(json['id']),
      idLahan: toInt(json['id_lahan']),
      idKomoditas: toIntNullable(json['id_komoditas']),
      namaTahapan:
          json['nama_tahapan'] as String? ??
          json['fase_budidaya'] as String? ??
          '-',
      namaKegiatan: json['nama_kegiatan'] as String? ?? '-',
      komoditas: json['komoditas'] as String?,
      tipeLahan: json['tipe_lahan'] as String? ?? 'greenhouse',
      jenisLahan: json['jenis_lahan'] as String?,
      tanggalMulai: DateTime.parse(json['tanggal_mulai'] as String),
      tanggalSelesai:
          json['tanggal_selesai'] != null
              ? DateTime.parse(json['tanggal_selesai'] as String)
              : DateTime.parse(json['tanggal_mulai'] as String),
      aktivitas: json['aktivitas'] as List<dynamic>?,
    );
  }

  /// true jika lahan ini lahan kelompok (warna lebih gelap di kalender)
  bool get isKelompok => (jenisLahan ?? '').toLowerCase() == 'kelompok';

  /// ✅ Nama lahan untuk ditampilkan di dropdown
  String get namaLahan {
    if (komoditas != null && komoditas!.isNotEmpty) {
      return '$komoditas (${isKelompok ? "Kelompok" : "Individu"})';
    }
    return isKelompok ? 'Lahan Kelompok' : 'Lahan Individu';
  }

  /// ✅ Label tipe lahan
  String get labelTipe {
    if (isKelompok) return 'Lahan Kelompok';
    return 'Lahan Individu';
  }

  /// semua tanggal dalam rentang mulai-selesai (untuk marker kalender)
  List<DateTime> get rentangTanggal {
    final List<DateTime> days = [];
    DateTime cursor = DateTime(
      tanggalMulai.year,
      tanggalMulai.month,
      tanggalMulai.day,
    );
    final end = DateTime(
      tanggalSelesai.year,
      tanggalSelesai.month,
      tanggalSelesai.day,
    );
    while (!cursor.isAfter(end)) {
      days.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }
    return days;
  }

  /// status relatif terhadap tanggal tertentu
  String statusUntukTanggal(DateTime tanggal) {
    final today = DateTime.now();
    final t = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final now = DateTime(today.year, today.month, today.day);

    if (t.isBefore(now)) return 'terlewat';
    if (t.isAtSameMomentAs(now)) return 'terjadwal';
    return 'mendatang';
  }

  /// ✅ Status dengan label yang lebih user-friendly
  String getStatusLabel(DateTime tanggal) {
    final status = statusUntukTanggal(tanggal);
    switch (status) {
      case 'terlewat':
        return 'Terlewat';
      case 'terjadwal':
        return 'Hari Ini';
      case 'mendatang':
        return 'Mendatang';
      default:
        return status;
    }
  }

  /// ✅ Warna status PAKAI APPCONSTANTS
  Color getStatusColor(DateTime tanggal) {
    final status = statusUntukTanggal(tanggal);
    switch (status) {
      case 'terlewat':
        return AppConstants.red;
      case 'terjadwal':
        return AppConstants.yellow;
      case 'mendatang':
        return AppConstants.blue;
      default:
        return AppConstants.textSecondary;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_lahan': idLahan,
      'id_komoditas': idKomoditas,
      'nama_tahapan': namaTahapan,
      'nama_kegiatan': namaKegiatan,
      'komoditas': komoditas,
      'tipe_lahan': tipeLahan,
      'jenis_lahan': jenisLahan,
      'tanggal_mulai': tanggalMulai.toIso8601String().split('T')[0],
      'tanggal_selesai': tanggalSelesai.toIso8601String().split('T')[0],
    };
  }
}
