class RabModel {
  final int id;
  final int idProposal;
  final String jenisBiaya; // tetap | tidak_tetap
  final String namaItem;
  final String satuan;
  final num volume;
  final double harga;
  final double total;

  RabModel({
    required this.id,
    required this.idProposal,
    required this.jenisBiaya,
    required this.namaItem,
    required this.satuan,
    required this.volume,
    required this.harga,
    required this.total,
  });

  static num _num(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse(v.toString()) ?? 0;
  }

  factory RabModel.fromJson(Map<String, dynamic> json) => RabModel(
        id: _num(json['id']).toInt(),
        idProposal: _num(json['id_proposal']).toInt(),
        jenisBiaya: json['jenis_biaya']?.toString() ?? 'tetap',
        namaItem: json['nama_item']?.toString() ?? '',
        satuan: json['satuan']?.toString() ?? '',
        volume: _num(json['volume']),
        harga: _num(json['harga']).toDouble(),
        total: _num(json['total']).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'id_proposal': idProposal,
        'jenis_biaya': jenisBiaya,
        'nama_item': namaItem,
        'satuan': satuan,
        'volume': volume,
        'harga': harga,
      };

  String get jenisBiayaLabel =>
      jenisBiaya == 'tetap' ? 'Biaya Tetap' : 'Biaya Tidak Tetap';
}