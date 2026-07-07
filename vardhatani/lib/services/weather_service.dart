import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

/// Layanan cuaca sederhana pakai Open-Meteo (gratis, tanpa API key).
/// Koordinat lokasi diambil dari AppConstants.lahanLatitude/lahanLongitude
/// karena lokasi lahan pelatihan sifatnya tetap, jadi tidak perlu izin GPS.
class WeatherService {
  Future<WeatherResult> getCuacaSaatIni() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${AppConstants.lahanLatitude}'
      '&longitude=${AppConstants.lahanLongitude}'
      '&current_weather=true',
    );

    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data cuaca');
    }

    final json = jsonDecode(response.body);
    final current = json['current_weather'];

    final suhu = (current['temperature'] as num).round();
    final kode = current['weathercode'] as int;

    return WeatherResult(
      suhuCelsius: suhu,
      label: _labelDariKode(kode),
      kategori: _kategoriDariKode(kode),
    );
  }

  String _labelDariKode(int kode) {
    if (kode == 0) return 'Cerah';
    if (kode <= 2) return 'Cerah Berawan';
    if (kode == 3) return 'Berawan';
    if (kode >= 45 && kode <= 48) return 'Berkabut';
    if (kode >= 51 && kode <= 67) return 'Gerimis';
    if (kode >= 71 && kode <= 77) return 'Bersalju';
    if (kode >= 80 && kode <= 82) return 'Hujan';
    if (kode >= 95) return 'Badai Petir';
    return 'Berawan';
  }

  WeatherKategori _kategoriDariKode(int kode) {
    if (kode == 0 || kode <= 2) return WeatherKategori.cerah;
    if (kode >= 51) return WeatherKategori.hujan;
    return WeatherKategori.berawan;
  }
}

enum WeatherKategori { cerah, berawan, hujan }

class WeatherResult {
  final int suhuCelsius;
  final String label;
  final WeatherKategori kategori;

  WeatherResult({
    required this.suhuCelsius,
    required this.label,
    required this.kategori,
  });
}
