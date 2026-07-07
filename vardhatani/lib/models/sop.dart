import '../utils/json_utils.dart';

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

  factory Sop.fromJson(Map<String, dynamic> json) => Sop(
    id: JsonUtils.asInt(json['id']) ?? 0,
    idKomoditas: JsonUtils.asInt(json['id_komoditas']) ?? 0,
    namaTahapan: json['nama_tahapan']?.toString() ?? '-',
    estimasiHari: JsonUtils.asInt(json['estimasi_hari']) ?? 0,
    deskripsi: json['deskripsi']?.toString() ?? '',
    progressPersen: JsonUtils.asInt(json['progress_persen']) ?? 0,
    langkah: (json['langkah'] as List<dynamic>?)
            ?.map((item) => SopLangkah.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList() ??
        [],
  );

  Sop withLangkahUpdated(int idLangkah, bool selesai) {
    final updatedLangkah = langkah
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

  factory SopLangkah.fromJson(Map<String, dynamic> json) => SopLangkah(
    id: JsonUtils.asInt(json['id']) ?? 0,
    idSop: JsonUtils.asInt(json['id_sop']) ?? 0,
    urutan: JsonUtils.asInt(json['urutan']) ?? 0,
    judulLangkah: json['judul_langkah']?.toString() ?? '-',
    deskripsi: json['deskripsi']?.toString(),
    hasilDiharapkan: json['hasil_diharapkan']?.toString(),
    selesai: json['selesai'] == true || json['selesai'] == 1,
  );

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