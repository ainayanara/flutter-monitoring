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

  String get namaLengkap => '$namaDepan $namaBelakang';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:           json['id'] ?? 0,
      username:     json['username'] ?? '',
      namaDepan:    json['nama_depan'] ?? '',
      namaBelakang: json['nama_belakang'] ?? '',
      email:        json['email'] ?? '',
      peran:        json['peran'] ?? 'siswa',
    );
  }

  Map<String, dynamic> toJson() => {
    'id':            id,
    'username':      username,
    'nama_depan':    namaDepan,
    'nama_belakang': namaBelakang,
    'email':         email,
    'peran':         peran,
  };
}