// Model untuk forum diskusi kelompok.
// Mengikuti bentuk response DiskusiController::formatThread() &
// formatReply() di Laravel — field flat 'nama_pengirim' (string),
// bukan objek 'pengirim': {...}.
class DiskusiModel {
  final int id;
  final int? idKelompok;
  final String? namaKelompok;
  final String? judul;
  final String pesan;
  final int idPengguna;
  final String namaPengirim;
  final String? peranPengirim; // 'siswa' atau 'mentor'
  final DateTime? createdAt;
  final String? waktuRelatif;  // contoh: "5 menit yang lalu"
  final int jumlahReply;
  final List<DiskusiReplyModel> replies;

  DiskusiModel({
    required this.id,
    required this.pesan,
    required this.idPengguna,
    required this.namaPengirim,
    this.idKelompok,
    this.namaKelompok,
    this.judul,
    this.peranPengirim,
    this.createdAt,
    this.waktuRelatif,
    this.jumlahReply = 0,
    this.replies = const [],
  });

  factory DiskusiModel.fromJson(Map<String, dynamic> json) {
    List<DiskusiReplyModel> repliesList = [];
    if (json['replies'] != null && json['replies'] is List) {
      repliesList = (json['replies'] as List)
          .map((r) => DiskusiReplyModel.fromJson(r as Map<String, dynamic>))
          .toList();
    }

    return DiskusiModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      idKelompok: json['id_kelompok'] is int
          ? json['id_kelompok']
          : int.tryParse('${json['id_kelompok']}'),
      namaKelompok: json['nama_kelompok']?.toString(),
      judul: json['judul']?.toString(),
      pesan: json['pesan']?.toString() ?? '',
      idPengguna: json['id_pengguna'] is int
          ? json['id_pengguna']
          : int.tryParse('${json['id_pengguna']}') ?? 0,
      // Laravel mengembalikan 'nama_pengirim' sebagai string flat,
      // BUKAN objek nested 'pengirim': {'nama_depan': ...}
      namaPengirim: json['nama_pengirim']?.toString() ?? 'Pengguna',
      peranPengirim: json['peran']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      waktuRelatif: json['waktu']?.toString(),
      jumlahReply: json['jumlah_reply'] is int
          ? json['jumlah_reply']
          : int.tryParse('${json['jumlah_reply']}') ?? repliesList.length,
      replies: repliesList,
    );
  }

  bool get isDariMentor => peranPengirim == 'mentor';

  String get inisial =>
      namaPengirim.isNotEmpty ? namaPengirim[0].toUpperCase() : '?';
}

class DiskusiReplyModel {
  final int id;
  final int? idParent;
  final String pesan;
  final int idPengguna;
  final String namaPengirim;
  final String? peranPengirim;
  final DateTime? createdAt;
  final String? waktuRelatif;

  DiskusiReplyModel({
    required this.id,
    required this.pesan,
    required this.idPengguna,
    required this.namaPengirim,
    this.idParent,
    this.peranPengirim,
    this.createdAt,
    this.waktuRelatif,
  });

  factory DiskusiReplyModel.fromJson(Map<String, dynamic> json) {
    return DiskusiReplyModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      idParent: json['id_parent'] is int
          ? json['id_parent']
          : int.tryParse('${json['id_parent']}'),
      pesan: json['pesan']?.toString() ?? '',
      idPengguna: json['id_pengguna'] is int
          ? json['id_pengguna']
          : int.tryParse('${json['id_pengguna']}') ?? 0,
      namaPengirim: json['nama_pengirim']?.toString() ?? 'Pengguna',
      peranPengirim: json['peran']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      waktuRelatif: json['waktu']?.toString(),
    );
  }

  bool get isDariMentor => peranPengirim == 'mentor';

  String get inisial =>
      namaPengirim.isNotEmpty ? namaPengirim[0].toUpperCase() : '?';
}