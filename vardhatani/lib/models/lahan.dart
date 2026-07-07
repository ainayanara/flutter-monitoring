class LahanModel {
  final int id;
  // id_kelompok dan id_mentor dihapus — backend tidak lagi mengembalikan
  // relasi kelompok/mentor (model Lahan sudah tidak bergantung keduanya).
  final int idKomoditas;
  final String namaKomoditas;
  final String tipeLahan;
  final String jenisLahan;
  final DateTime tanggalMulai;
  final double luas;
  final double longitude;
  final double latitude;
  final String? dokumentasi;
  final String? catatanAwal;
  final int umurTanam;
  final String? estimasiSelesai;

  LahanModel({
    required this.id,
    required this.idKomoditas,
    required this.namaKomoditas,
    required this.tipeLahan,
    required this.jenisLahan,
    required this.tanggalMulai,
    required this.luas,
    required this.longitude,
    required this.latitude,
    this.dokumentasi,
    this.catatanAwal,
    required this.umurTanam,
    this.estimasiSelesai,
  });

  factory LahanModel.fromJson(Map<String, dynamic> json) => LahanModel(
        id: json['id'] as int,
        idKomoditas: json['id_komoditas'] as int? ?? 0,
        namaKomoditas: json['komoditas']?.toString() ?? '-',
        tipeLahan: json['tipe_lahan']?.toString() ?? 'greenhouse',
        jenisLahan: json['jenis_lahan']?.toString() ?? 'individu',
        tanggalMulai:
            DateTime.tryParse(json['tanggal_mulai']?.toString() ?? '') ??
                DateTime.now(),
        luas: double.tryParse(json['luas']?.toString() ?? '0') ?? 0,
        longitude:
            double.tryParse(json['longitude']?.toString() ?? '0') ?? 0,
        latitude:
            double.tryParse(json['latitude']?.toString() ?? '0') ?? 0,
        dokumentasi: json['dokumentasi']?.toString(),
        catatanAwal: json['catatan_awal']?.toString(),
        umurTanam: json['umur_tanam'] as int? ?? 0,
        estimasiSelesai: json['estimasi_selesai']?.toString(),
      );

  bool get isKelompok => jenisLahan == 'kelompok';

  String get tipeLahanLabel =>
      tipeLahan == 'greenhouse' ? 'Greenhouse' : 'Open Field';

  String get jenisLahanLabel =>
      isKelompok ? 'Lahan Kelompok' : 'Lahan Individu';

  // ✅ DISPLAY NAME UNTUK DROPDOWN
  String get displayName {
    if (namaKomoditas != '-' && namaKomoditas.isNotEmpty) {
      return '$namaKomoditas (${jenisLahanLabel})';
    }
    return 'Lahan #$id';
  }

  // ✅ LABEL TIPE LAHAN (alias dari jenisLahanLabel)
  String get labelTipe => jenisLahanLabel;
}