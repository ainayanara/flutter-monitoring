// Model untuk satu baris progress kegiatan anggota kelompok.
// Sesuai response KelompokController::progress() Laravel, yang
// menggabungkan data dari tabel Aktivitas dan SopProgress.
class ProgressItem {
  final String tipe; // 'aktivitas' atau 'sop'
  final String nama; // nama anggota yang melakukan kegiatan
  final String? kegiatan;
  final String? faseBudidaya;
  final DateTime? waktu;
  final String? status; // status_verifikasi (utk aktivitas) atau 'selesai' (utk sop)

  ProgressItem({
    required this.tipe,
    required this.nama,
    this.kegiatan,
    this.faseBudidaya,
    this.waktu,
    this.status,
  });

  factory ProgressItem.fromJson(Map<String, dynamic> json) {
    return ProgressItem(
      tipe: json['tipe']?.toString() ?? 'aktivitas',
      nama: json['nama']?.toString() ?? '-',
      kegiatan: json['kegiatan']?.toString(),
      faseBudidaya: json['fase_budidaya']?.toString(),
      waktu: json['waktu'] != null ? DateTime.tryParse(json['waktu'].toString()) : null,
      status: json['status']?.toString(),
    );
  }

  String get inisial => nama.isNotEmpty ? nama[0].toUpperCase() : '?';

  /// Format waktu singkat untuk ditampilkan, contoh: "09:42" atau "-".
  String get waktuSingkat {
    if (waktu == null) return '-';
    final jam = waktu!.hour.toString().padLeft(2, '0');
    final menit = waktu!.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }
}