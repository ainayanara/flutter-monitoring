import '../utils/json_utils.dart';

class ProposalModel {
  final int id;
  final int idPengguna;
  final int idKelompok;
  final int? idLahan;
  final int? reviewedBy;

  final String judul;
  final String namaPenyusun;

  final String status;
  final String statusRab;

  final String? catatanMentor;
  final String? catatanRabMentor;

  final double? nilaiProposal;
  final double? nilaiRab;

  final double luasLahan;
  final int jumlahPopulasi;

  final String latarBelakang;
  final String maksudTujuan;
  final String waktuTempat;
  final String rencanaPenelitian;

  final String namaTanaman;

  final double? perkiraanPanenPerPohon;
  final double totalPanenKg;
  final double hargaSatuan;

  final String? jarakTanam;
  final String? masaPeriodeTanam;
  final String? kesimpulanAnalisis;

  final String? createdAt;
  final String? namaKelompok;

  ProposalModel({
    required this.id,
    required this.idPengguna,
    required this.idKelompok,
    this.idLahan,
    this.reviewedBy,
    required this.judul,
    required this.namaPenyusun,
    required this.status,
    required this.statusRab,
    this.catatanMentor,
    this.catatanRabMentor,
    this.nilaiProposal,
    this.nilaiRab,
    required this.luasLahan,
    required this.jumlahPopulasi,
    required this.latarBelakang,
    required this.maksudTujuan,
    required this.waktuTempat,
    required this.rencanaPenelitian,
    required this.namaTanaman,
    this.perkiraanPanenPerPohon,
    required this.totalPanenKg,
    required this.hargaSatuan,
    this.jarakTanam,
    this.masaPeriodeTanam,
    this.kesimpulanAnalisis,
    this.createdAt,
    this.namaKelompok,
  });

  factory ProposalModel.fromJson(Map<String, dynamic> json) {
    final d =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : json;

    return ProposalModel(
      id: JsonUtils.asInt(d['id']) ?? 0,
      idPengguna: JsonUtils.asInt(d['id_pengguna']) ?? 0,
      idKelompok: JsonUtils.asInt(d['id_kelompok']) ?? 0,
      idLahan: JsonUtils.asInt(d['id_lahan']),
      reviewedBy: JsonUtils.asInt(d['reviewed_by']),

      judul: d['judul']?.toString() ?? '',
      namaPenyusun: d['nama_penyusun']?.toString() ?? '',

      status: d['status']?.toString() ?? 'draft',
      statusRab: d['status_rab']?.toString() ?? 'draft',

      catatanMentor: d['catatan_mentor']?.toString(),
      catatanRabMentor: d['catatan_rab_mentor']?.toString(),

      nilaiProposal: (d['nilai_proposal'] as num?)?.toDouble(),
      nilaiRab: (d['nilai_rab'] as num?)?.toDouble(),

      luasLahan:
          double.tryParse(d['luas_lahan']?.toString() ?? '0') ?? 0,

      jumlahPopulasi:
          JsonUtils.asInt(d['jumlah_populasi']) ?? 0,

      latarBelakang:
          d['latar_belakang']?.toString() ?? '',

      maksudTujuan:
          d['maksud_tujuan']?.toString() ?? '',

      waktuTempat:
          d['waktu_tempat']?.toString() ?? '',

      rencanaPenelitian:
          d['rencana_penelitian']?.toString() ?? '',

      namaTanaman:
          d['nama_tanaman']?.toString() ?? '',

      perkiraanPanenPerPohon:
          (d['perkiraan_panen_per_pohon'] as num?)?.toDouble(),

      totalPanenKg:
          double.tryParse(d['total_panen_kg']?.toString() ?? '0') ?? 0,

      hargaSatuan:
          double.tryParse(d['harga_satuan']?.toString() ?? '0') ?? 0,

      jarakTanam:
          d['jarak_tanam']?.toString(),

      masaPeriodeTanam:
          d['masa_periode_tanam']?.toString(),

      kesimpulanAnalisis:
          d['kesimpulan_analisis']?.toString(),

      createdAt:
          d['created_at']?.toString(),

      namaKelompok:
          d['kelompok'] is Map
              ? d['kelompok']['nama_kelompok']?.toString()
              : d['nama_kelompok']?.toString(),
    );
  }

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'pending':
        return 'Menunggu Review';
      case 'disetujui':
        return 'Disetujui';
      case 'revisi':
        return 'Perlu Revisi';
      case 'ditolak':
        return 'Ditolak';
      default:
        return status;
    }
  }

  bool get isDraft => status == 'draft';

  bool get isRevisi => status == 'revisi';

  bool get canEdit => isDraft || isRevisi;

  bool get canSubmit => isDraft || isRevisi;

  bool get sudahDinilaiProposal =>
      nilaiProposal != null &&
      status == 'disetujui';

  bool get sudahDinilaiRab =>
      nilaiRab != null &&
      statusRab == 'disetujui';
}