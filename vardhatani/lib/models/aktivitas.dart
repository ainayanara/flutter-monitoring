class AktivitasModel {
  final int id;
  final int idKelompok;
  final String namaKelompok;
  final String namaKomoditas;
  final String kegiatan;
  final String lahan;
  final String tanggal;
  final String status; // terlewat / terjadwal / mendatang
  final bool selesai;
  final String? catatan;
  final String? dokumentasi;
  final String? fotoUrl;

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
  });

  factory AktivitasModel.fromJson(Map<String, dynamic> json) {
    return AktivitasModel(
      id: json['id'] ?? 0,
      idKelompok: json['id_kelompok'] ?? 0,
      namaKelompok: json['nama_kelompok'] ?? '',
      namaKomoditas: json['nama_komoditas'] ?? '',
      kegiatan: json['kegiatan'] ?? '',
      lahan: json['lahan'] ?? '',
      tanggal: json['tanggal'] ?? '',
      status: json['status'] ?? 'mendatang',
      selesai: json['selesai'] == true || json['selesai'] == 1,
      catatan: json['catatan'],
      dokumentasi: json['dokumentasi'],
      fotoUrl: json['foto_url'],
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
}