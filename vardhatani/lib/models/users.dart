import '../utils/json_parser.dart';

class UserModel {
  final int id;
  final String username;
  final String namaDepan;
  final String namaBelakang;
  final String email;
  final String peran; // 'siswa' atau 'mentor'

  UserModel({
    required this.id,
    required this.username,
    required this.namaDepan,
    required this.namaBelakang,
    required this.email,
    required this.peran,
  });

  String get namaLengkap => '$namaDepan $namaBelakang'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: toInt(json['id']),
      username: json['username']?.toString() ?? '',
      namaDepan: json['nama_depan']?.toString() ?? '',
      namaBelakang: json['nama_belakang']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      peran: json['peran']?.toString() ?? 'siswa',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'nama_depan': namaDepan,
    'nama_belakang': namaBelakang,
    'email': email,
    'peran': peran,
  };
}
