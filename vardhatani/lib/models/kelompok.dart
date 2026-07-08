import '../utils/json_parser.dart';

class KelompokModel {
  final int id;
  final String namaKelompok;
  final String tipeLahan;
  final String? deskripsi;
  final String status;
  final int? idMentor;
  final String? namaMentor;
  final int? idKomoditas;
  final String? namaKomoditas;
  final int jumlahAnggota;
  final String? namaKetua;
  final List<AnggotaModel>? anggota;
  final int progressPersen;
  final String? umurTanam;
  final String? statusBudidaya;

  KelompokModel({
    required this.id,
    required this.namaKelompok,
    required this.tipeLahan,
    this.deskripsi,
    this.status = 'aktif',
    this.idMentor,
    this.namaMentor,
    this.idKomoditas,
    this.namaKomoditas,
    this.jumlahAnggota = 0,
    this.namaKetua,
    this.anggota,
    this.progressPersen = 0,
    this.umurTanam,
    this.statusBudidaya,
  });

  factory KelompokModel.fromJson(Map<String, dynamic> json) {
    final mentor = json['mentor'] as Map<String, dynamic>?;
    final komoditas = json['komoditas'] as Map<String, dynamic>?;
    final anggotaList = json['anggota'] as List? ?? [];

    // Cari ketua
    String? ketua;
    if (anggotaList.isNotEmpty) {
      for (var a in anggotaList) {
        if (a['pivot']?['peran'] == 'ketua') {
          ketua = '${a['nama_depan'] ?? ''} ${a['nama_belakang'] ?? ''}'.trim();
          break;
        }
      }
    }

    return KelompokModel(
      id: toInt(json['id']),
      namaKelompok: json['nama_kelompok'] as String? ?? '',
      tipeLahan: json['tipe_lahan'] as String? ?? 'open_field',
      deskripsi: json['deskripsi'] as String?,
      status: json['status'] as String? ?? 'aktif',
      idMentor: toIntNullable(json['id_mentor']),
      namaMentor:
          mentor != null
              ? '${mentor['nama_depan'] ?? ''} ${mentor['nama_belakang'] ?? ''}'
                  .trim()
              : null,
      idKomoditas: toIntNullable(json['id_komoditas']),
      namaKomoditas: komoditas?['nama_komoditas'] as String?,
      jumlahAnggota: anggotaList.length,
      namaKetua: ketua,
      anggota: anggotaList.map((a) => AnggotaModel.fromJson(a)).toList(),
      progressPersen: toInt(json['progress_persen']),
      umurTanam: json['umur_tanam'] as String?,
      statusBudidaya: json['status_budidaya'] as String?,
    );
  }

  String get labelTipeLahan {
    switch (tipeLahan) {
      case 'greenhouse':
        return 'Greenhouse';
      case 'open_field':
        return 'Open Field';
      default:
        return tipeLahan;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kelompok': namaKelompok,
      'tipe_lahan': tipeLahan,
      'deskripsi': deskripsi,
      'status': status,
      'id_mentor': idMentor,
      'id_komoditas': idKomoditas,
      'jumlah_anggota': jumlahAnggota,
      'progress_persen': progressPersen,
    };
  }
}

class AnggotaModel {
  final int id;
  final String namaLengkap;
  final String? username;
  final String peran;
  final bool isKetua;

  AnggotaModel({
    required this.id,
    required this.namaLengkap,
    this.username,
    this.peran = 'anggota',
    this.isKetua = false,
  });

  factory AnggotaModel.fromJson(Map<String, dynamic> json) {
    final namaDepan = json['nama_depan'] as String? ?? '';
    final namaBelakang = json['nama_belakang'] as String? ?? '';
    final peran = json['pivot']?['peran'] as String? ?? 'anggota';

    return AnggotaModel(
      id: toInt(json['id']),
      namaLengkap: '$namaDepan $namaBelakang'.trim(),
      username: json['username'] as String?,
      peran: peran,
      isKetua: peran == 'ketua',
    );
  }

  String get inisial {
    final parts = namaLengkap.split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
