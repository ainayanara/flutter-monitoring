import '../utils/json_parser.dart';

class Sop {
  final int id;
  final int idKomoditas;
  final String namaTahapan;
  final int estimasiHari;
  final String deskripsi;
  final int progressPersen;
  final List<SopLangkah> langkah;

  Sop({
    required this.id,
    required this.idKomoditas,
    required this.namaTahapan,
    required this.estimasiHari,
    required this.deskripsi,
    required this.progressPersen,
    required this.langkah,
  });

  factory Sop.fromJson(Map<String, dynamic> json) {
    final langkahList = json['langkah'] as List? ?? [];

    return Sop(
      id: toInt(json['id']),
      idKomoditas: toInt(json['id_komoditas']),
      namaTahapan: json['nama_tahapan']?.toString() ?? '-',
      estimasiHari: toInt(json['estimasi_hari']),
      deskripsi: json['deskripsi']?.toString() ?? '',
      progressPersen: toInt(json['progress_persen']),
      langkah:
          langkahList
              .whereType<
                Map<String, dynamic>
              >() // Memastikan item adalah Map sebelum di-parse
              .map((item) => SopLangkah.fromJson(item))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_komoditas': idKomoditas,
    'nama_tahapan': namaTahapan,
    'estimasi_hari': estimasiHari,
    'deskripsi': deskripsi,
    'progress_percent': progressPersen,
    'langkah': langkah.map((l) => l.toJson()).toList(),
  };

  Sop withLangkahUpdated(int idLangkah, bool selesai) {
    final updatedLangkah =
        langkah
            .map((l) => l.id == idLangkah ? l.copyWith(selesai: selesai) : l)
            .toList();

    final total = updatedLangkah.length;
    final done = updatedLangkah.where((l) => l.selesai).length;
    final persen = total > 0 ? ((done / total) * 100).round() : 0;

    return Sop(
      id: id,
      idKomoditas: idKomoditas,
      namaTahapan: namaTahapan,
      estimasiHari: estimasiHari,
      deskripsi: deskripsi,
      progressPersen: persen,
      langkah: updatedLangkah,
    );
  }
}

class SopLangkah {
  final int id;
  final int idSop;
  final int urutan;
  final String judulLangkah;
  final String? deskripsi;
  final String? hasilDiharapkan;
  final bool selesai;

  SopLangkah({
    required this.id,
    required this.idSop,
    required this.urutan,
    required this.judulLangkah,
    this.deskripsi,
    this.hasilDiharapkan,
    required this.selesai,
  });

  factory SopLangkah.fromJson(Map<String, dynamic> json) {
    final statusSelesai = json['selesai'];

    return SopLangkah(
      id: toInt(json['id']),
      idSop: toInt(json['id_sop']),
      urutan: toInt(json['urutan']),
      judulLangkah: json['judul_langkah']?.toString() ?? '-',
      deskripsi: json['deskripsi']?.toString(),
      hasilDiharapkan: json['hasil_diharapkan']?.toString(),
      // Menangani status boolean jika backend mengirim true/false, 1/0, atau string "true"/"1"
      selesai:
          statusSelesai == true ||
          statusSelesai == 1 ||
          statusSelesai?.toString() == 'true' ||
          statusSelesai?.toString() == '1',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_sop': idSop,
    'urutan': urutan,
    'judul_langkah': judulLangkah,
    'deskripsi': deskripsi,
    'hasil_diharapkan': hasilDiharapkan,
    'selesai': selesai,
  };

  SopLangkah copyWith({bool? selesai}) => SopLangkah(
    id: id,
    idSop: idSop,
    urutan: urutan,
    judulLangkah: judulLangkah,
    deskripsi: deskripsi,
    hasilDiharapkan: hasilDiharapkan,
    selesai: selesai ?? this.selesai,
  );
}
