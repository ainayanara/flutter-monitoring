import '../utils/json_parser.dart';

// ─── Model untuk response Dashboard Siswa ─────────────────────────────────────
class DashboardSiswaModel {
  final UserDashboard user;
  final KelompokRingkasan? kelompok;
  final RingkasanAktivitas ringkasanAktivitas;
  final List<AktivitasItem> aktivitasHariIni;
  final List<LahanItem> lahan;

  DashboardSiswaModel({
    required this.user,
    this.kelompok,
    required this.ringkasanAktivitas,
    required this.aktivitasHariIni,
    required this.lahan,
  });

  factory DashboardSiswaModel.fromJson(Map<String, dynamic> json) {
    return DashboardSiswaModel(
      user: UserDashboard.fromJson(json['user']),
      kelompok:
          json['kelompok'] != null
              ? KelompokRingkasan.fromJson(json['kelompok'])
              : null,
      ringkasanAktivitas: RingkasanAktivitas.fromJson(
        json['ringkasan_aktivitas'],
      ),
      aktivitasHariIni:
          (json['aktivitas_hari_ini'] as List<dynamic>? ?? [])
              .map((e) => AktivitasItem.fromJson(e))
              .toList(),
      lahan:
          (json['lahan'] as List<dynamic>? ?? [])
              .map((e) => LahanItem.fromJson(e))
              .toList(),
    );
  }
}

// ─── Model untuk response Dashboard Mentor ────────────────────────────────────
class DashboardMentorModel {
  final UserDashboard user;
  final RingkasanMentor ringkasan;
  final List<KelompokDetail> kelompok;

  DashboardMentorModel({
    required this.user,
    required this.ringkasan,
    required this.kelompok,
  });

  factory DashboardMentorModel.fromJson(Map<String, dynamic> json) {
    return DashboardMentorModel(
      user: UserDashboard.fromJson(json['user']),
      ringkasan: RingkasanMentor.fromJson(json['ringkasan']),
      kelompok:
          (json['kelompok'] as List<dynamic>? ?? [])
              .map((e) => KelompokDetail.fromJson(e))
              .toList(),
    );
  }
}

// ─── Sub-models ───────────────────────────────────────────────────────────────
class UserDashboard {
  final int id;
  final String namaDepan;
  final String namaBelakang;
  final String username;
  final String peran;

  UserDashboard({
    required this.id,
    required this.namaDepan,
    required this.namaBelakang,
    required this.username,
    required this.peran,
  });

  String get namaLengkap => '$namaDepan $namaBelakang';

  factory UserDashboard.fromJson(Map<String, dynamic> json) => UserDashboard(
    id: toInt(json['id']),
    namaDepan: json['nama_depan'] ?? '',
    namaBelakang: json['nama_belakang'] ?? '',
    username: json['username'] ?? '',
    peran: json['peran'] ?? 'siswa',
  );
}

class KelompokRingkasan {
  final int id;
  final String namaKelompok;
  final String tipeLahan;

  KelompokRingkasan({
    required this.id,
    required this.namaKelompok,
    required this.tipeLahan,
  });

  factory KelompokRingkasan.fromJson(Map<String, dynamic> json) =>
      KelompokRingkasan(
        id: toInt(json['id']),
        namaKelompok: json['nama_kelompok'] ?? '',
        tipeLahan: json['tipe_lahan'] ?? '',
      );
}

class RingkasanAktivitas {
  final int hariIni;
  final int terlewat;
  final int mendatang;

  RingkasanAktivitas({
    required this.hariIni,
    required this.terlewat,
    required this.mendatang,
  });

  factory RingkasanAktivitas.fromJson(Map<String, dynamic> json) =>
      RingkasanAktivitas(
        hariIni: toInt(json['hari_ini']),
        terlewat: toInt(json['terlewat']),
        mendatang: toInt(json['mendatang']),
      );
}

class AktivitasItem {
  final int id;
  final String namaKegiatan;
  final String namaTahapan;
  final String tipeLahan;
  final String status;
  final String tanggal;

  AktivitasItem({
    required this.id,
    required this.namaKegiatan,
    required this.namaTahapan,
    required this.tipeLahan,
    required this.status,
    required this.tanggal,
  });

  factory AktivitasItem.fromJson(Map<String, dynamic> json) => AktivitasItem(
    id: toInt(json['id']),
    namaKegiatan: json['nama_kegiatan'] ?? '',
    namaTahapan: json['nama_tahapan'] ?? '',
    tipeLahan: json['tipe_lahan'] ?? '',
    status: json['status'] ?? '',
    tanggal: json['tanggal'] ?? '',
  );
}

class LahanItem {
  final int id;
  final String komoditas;
  final String tipeLahan;
  final String tanggalMulai;
  final double luas;

  LahanItem({
    required this.id,
    required this.komoditas,
    required this.tipeLahan,
    required this.tanggalMulai,
    required this.luas,
  });

  factory LahanItem.fromJson(Map<String, dynamic> json) => LahanItem(
    id: toInt(json['id']),
    komoditas: json['komoditas'] ?? '',
    tipeLahan: json['tipe_lahan'] ?? '',
    tanggalMulai: json['tanggal_mulai'] ?? '',
    luas: toDouble(json['luas']),
  );
}

class RingkasanMentor {
  final int totalKelompok;
  final int totalSiswa;
  final int proposalMenunggu;
  final int aktivitasTerlewat;

  RingkasanMentor({
    required this.totalKelompok,
    required this.totalSiswa,
    required this.proposalMenunggu,
    required this.aktivitasTerlewat,
  });

  factory RingkasanMentor.fromJson(Map<String, dynamic> json) =>
      RingkasanMentor(
        totalKelompok: toInt(json['total_kelompok']),
        totalSiswa: toInt(json['total_siswa']),
        proposalMenunggu: toInt(json['proposal_menunggu']),
        aktivitasTerlewat: toInt(json['aktivitas_terlewat']),
      );
}

class KelompokDetail {
  final int id;
  final String namaKelompok;
  final String tipeLahan;
  final int jumlahAnggota;
  final int jumlahLahan;
  final List<String> komoditas;
  final int totalAktivitas;
  final int aktivitasSelesai;
  final int progressPersen;

  KelompokDetail({
    required this.id,
    required this.namaKelompok,
    required this.tipeLahan,
    required this.jumlahAnggota,
    required this.jumlahLahan,
    required this.komoditas,
    required this.totalAktivitas,
    required this.aktivitasSelesai,
    required this.progressPersen,
  });

  factory KelompokDetail.fromJson(Map<String, dynamic> json) => KelompokDetail(
    id: toInt(json['id']),
    namaKelompok: json['nama_kelompok'] ?? '',
    tipeLahan: json['tipe_lahan'] ?? '',
    jumlahAnggota: toInt(json['jumlah_anggota']),
    jumlahLahan: toInt(json['jumlah_lahan']),
    komoditas: List<String>.from(json['komoditas'] ?? []),
    totalAktivitas: toInt(json['total_aktivitas']),
    aktivitasSelesai: toInt(json['aktivitas_selesai']),
    progressPersen: toInt(json['progress_persen']),
  );
}
