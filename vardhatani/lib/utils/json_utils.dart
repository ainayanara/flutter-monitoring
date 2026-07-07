class JsonUtils {
  static int? asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.round();
    // PERBAIKAN: sebelumnya pakai int.tryParse() langsung, yang selalu
    // mengembalikan null untuk string desimal seperti "42.0" (hasil
    // round() di PHP). num.tryParse() bisa menangani keduanya.
    final parsed = num.tryParse(value.toString());
    return parsed?.round();
  }

  // ✅ TAMBAHKAN INI
  static String? asString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  // ✅ TAMBAHKAN INI
  static double? asDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    final parsed = double.tryParse(value.toString());
    return parsed;
  }

  // ✅ TAMBAHKAN INI
  static bool? asBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
      return null;
    }
    return null;
  }

  // ✅ TAMBAHKAN INI
  static DateTime? asDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> asMapList(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    if (data is Map && data.containsKey('data')) {
      return asMapList(data['data']);
    }
    return [];
  }

  static int? idFromMap(Map<String, dynamic> map) {
    return asInt(map['id']) ?? asInt(map['user']?['id']);
  }

  static String mentorLabel(Map<String, dynamic> map) {
    final depan = map['nama_depan'] ?? map['user']?['nama_depan'] ?? '';
    final belakang = map['nama_belakang'] ?? map['user']?['nama_belakang'] ?? '';
    final username = map['username'] ?? map['user']?['username'] ?? '';
    final name = '$depan $belakang'.trim();
    if (name.isNotEmpty) return name;
    if (username.isNotEmpty) return username;
    return 'Mentor #${idFromMap(map) ?? '-'}';
  }

  static String komoditasLabel(Map<String, dynamic> map) {
    return map['nama_komoditas']?.toString() ??
        map['nama']?.toString() ??
        'Komoditas #${idFromMap(map) ?? '-'}';
  }

  /// Ubah jumlah hari jadi teks perkiraan waktu yang mudah dibaca,
  /// dipakai di kartu "Waktu Pelaksanaan" pada layar detail SOP.
  static String estimasiHariText(int hari) {
    if (hari <= 0) return 'Tidak ditentukan';
    if (hari >= 30 && hari % 30 == 0) {
      final bulan = hari ~/ 30;
      return '± $bulan bulan ($hari hari)';
    }
    if (hari >= 7 && hari % 7 == 0) {
      final minggu = hari ~/ 7;
      return '± $minggu minggu ($hari hari)';
    }
    return '$hari hari';
  }
}