import '../utils/json_utils.dart';

class KomoditasModel {
  final int id;
  final String namaKomoditas;
  final String? deskripsi;
  final String? gambar;
  final String? status;

  KomoditasModel({
    required this.id,
    required this.namaKomoditas,
    this.deskripsi,
    this.gambar,
    this.status,
  });

  factory KomoditasModel.fromJson(Map<String, dynamic> json) => KomoditasModel(
    id: JsonUtils.asInt(json['id']) ?? 0,
    namaKomoditas: JsonUtils.asString(json['nama_komoditas']) ?? '-',
    deskripsi: JsonUtils.asString(json['deskripsi']),
    gambar: JsonUtils.asString(json['gambar']),
    status: JsonUtils.asString(json['status']),
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_komoditas': namaKomoditas,
      if (deskripsi != null) 'deskripsi': deskripsi,
      if (gambar != null) 'gambar': gambar,
      if (status != null) 'status': status,
    };
  }
}