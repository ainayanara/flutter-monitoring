import 'package:flutter/material.dart';

class AktivitasModel {
  final int id;
  final int idKelompok;
  final String namaKelompok;
  final String namaKomoditas;
  final String kegiatan;
  final String lahan;
  final String tanggal;
  final String status;
  final bool selesai;

  final String? catatan;
  final String? dokumentasi;
  final String? fotoUrl;

  final String? statusVerifikasi;
  final String? catatanMentor;

  AktivitasModel({
    required this.id,
    required this.idKelompok,
    required this.namaKelompok,
    required this.namaKomoditas,
    required this.kegiatan,
    required this.lahan,
    required this.tanggal,
    required this.status,
    required this.selesai,
    this.catatan,
    this.dokumentasi,
    this.fotoUrl,
    this.statusVerifikasi,
    this.catatanMentor,
  });

  static int _parseInt(dynamic value, [int defaultValue = 0]) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static String _parseString(dynamic value, [String defaultValue = '']) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  factory AktivitasModel.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('data') && json['data'] is Map
        ? json['data'] as Map<String, dynamic>
        : json;

    return AktivitasModel(
      id: _parseInt(data['id']),
      idKelompok: _parseInt(data['id_kelompok'] ?? data['kelompok_id']),
      namaKelompok: _parseString(data['nama_kelompok'] ?? data['kelompok']?['nama_kelompok']),
      namaKomoditas: _parseString(data['nama_komoditas'] ?? data['komoditas']),
      kegiatan: _parseString(data['kegiatan'] ?? data['nama_kegiatan']),
      lahan: _parseString(data['lahan'] ?? data['nama_lahan']),
      tanggal: _parseString(data['tanggal'] ?? data['tanggal_aktivitas']),
      status: _parseString(data['status'], 'mendatang'),
      selesai: data['selesai'] == true || data['selesai'] == 1,

      catatan: data['catatan']?.toString(),
      dokumentasi: data['dokumentasi']?.toString(),
      fotoUrl: data['foto_url']?.toString(),

      statusVerifikasi: data['status_verifikasi']?.toString(),
      catatanMentor: data['catatan_mentor']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id_kelompok': idKelompok,
        'kegiatan': kegiatan,
        'lahan': lahan,
        'tanggal': tanggal,
        'catatan': catatan,
        'dokumentasi': dokumentasi,
      };

  bool get sudahDinilai =>
      statusVerifikasi != null &&
      statusVerifikasi == 'disetujui';

  bool get isPending => statusVerifikasi == 'pending' || statusVerifikasi == null;
  bool get isDisetujui => statusVerifikasi == 'disetujui';
  bool get isRevisi => statusVerifikasi == 'revisi';

  String get statusVerifikasiLabel {
    switch (statusVerifikasi) {
      case 'disetujui': return 'Disetujui';
      case 'revisi': return 'Revisi';
      case 'pending': return 'Pending';
      default: return 'Belum Diverifikasi';
    }
  }

  Color get statusVerifikasiColor {
    switch (statusVerifikasi ?? '') {
      case 'disetujui':
        return Colors.green;
      case 'revisi':
        return Colors.orange;
      case 'pending':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}