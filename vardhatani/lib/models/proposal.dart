class ProposalModel {
  final int id;
  final int idPengguna;
  final int idKelompok;
  final int? idLahan;
  final int? reviewedBy;
  final String judul;
  final String namaPenyusun;
  final String status;       // draft, pending, disetujui, revisi, ditolak
  final String statusRab;    // draft, pending, disetujui, revisi
  final String? catatanMentor;
  final String? catatanRabMentor;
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
    // Laravel kadang return {data: {...}}, kadang langsung flat
    final d = json.containsKey('data') && json['data'] is Map
        ? json['data'] as Map<String, dynamic>
        : json;

    return ProposalModel(
      id: d['id'] as int,
      idPengguna: d['id_pengguna'] as int? ?? 0,
      idKelompok: d['id_kelompok'] as int? ?? 0,
      idLahan: d['id_lahan'] as int?,
      reviewedBy: d['reviewed_by'] as int?,
      judul: d['judul']?.toString() ?? '',
      namaPenyusun: d['nama_penyusun']?.toString() ?? '',
      status: d['status']?.toString() ?? 'draft',
      statusRab: d['status_rab']?.toString() ?? 'draft',
      catatanMentor: d['catatan_mentor']?.toString(),
      catatanRabMentor: d['catatan_rab_mentor']?.toString(),
      luasLahan: double.tryParse(d['luas_lahan']?.toString() ?? '0') ?? 0,
      jumlahPopulasi: d['jumlah_populasi'] as int? ?? 0,
      latarBelakang: d['latar_belakang']?.toString() ?? '',
      maksudTujuan: d['maksud_tujuan']?.toString() ?? '',
      waktuTempat: d['waktu_tempat']?.toString() ?? '',
      rencanaPenelitian: d['rencana_penelitian']?.toString() ?? '',
      namaTanaman: d['nama_tanaman']?.toString() ?? '',
      perkiraanPanenPerPohon: d['perkiraan_panen_per_pohon'] != null
          ? double.tryParse(d['perkiraan_panen_per_pohon'].toString())
          : null,
      totalPanenKg:
          double.tryParse(d['total_panen_kg']?.toString() ?? '0') ?? 0,
      hargaSatuan:
          double.tryParse(d['harga_satuan']?.toString() ?? '0') ?? 0,
      jarakTanam: d['jarak_tanam']?.toString(),
      masaPeriodeTanam: d['masa_periode_tanam']?.toString(),
      kesimpulanAnalisis: d['kesimpulan_analisis']?.toString(),
      createdAt: d['created_at']?.toString(),
      namaKelompok: d['kelompok'] is Map
          ? d['kelompok']['nama_kelompok']?.toString()
          : d['nama_kelompok']?.toString(),
    );
  }

  // ── Label & warna status ─────────────────────────────────────────────────

  String get statusLabel {
    switch (status) {
      case 'draft':     return 'Draft';
      case 'pending':   return 'Menunggu Review';
      case 'disetujui': return 'Disetujui';
      case 'revisi':    return 'Perlu Revisi';
      case 'ditolak':   return 'Ditolak';
      default:          return status;
    }
  }

  bool get isDraft    => status == 'draft';
  bool get isRevisi   => status == 'revisi';
  bool get canEdit    => isDraft || isRevisi;
  bool get canSubmit  => isDraft || isRevisi;
}