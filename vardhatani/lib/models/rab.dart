import '../utils/json_parser.dart';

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

  factory RabModel.fromJson(Map<String, dynamic> json) {
    // Gunakan toDouble untuk volume jika ingin seragam,
    // atau biarkan num jika volume bisa int/double via fungsi parser lokal jika dibutuhkan.
    // Di sini kita langsung gunakan helper global yang kamu miliki.
    final volumeValue = json['volume'];
    final parsedVolume =
        volumeValue is num
            ? volumeValue
            : (num.tryParse(volumeValue?.toString() ?? '') ?? 0);

    return RabModel(
      id: toInt(json['id']),
      idProposal: toInt(json['id_proposal']),
      jenisBiaya: json['jenis_biaya']?.toString() ?? 'tetap',
      namaItem: json['nama_item']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? '',
      volume: parsedVolume,
      harga: toDouble(json['harga']),
      total: toDouble(json['total']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, // Ditambahkan agar data object lengkap saat di-serialize
    'id_proposal': idProposal,
    'jenis_biaya': jenisBiaya,
    'nama_item': namaItem,
    'satuan': satuan,
    'volume': volume,
    'harga': harga,
    'total': total, // Ditambahkan total agar simetris dengan dariJson
  };

  String get jenisBiayaLabel =>
      jenisBiaya == 'tetap' ? 'Biaya Tetap' : 'Biaya Tidak Tetap';
}
