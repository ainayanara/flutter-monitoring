import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vardhatani/utils/constants.dart';

class ApiService {
  final String baseUrl = AppConstants.baseUrl;

  // ── Token helpers ────────────────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyToken);
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Header tanpa Content-Type (untuk multipart request)
  Future<Map<String, String>> _getAuthHeader() async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── HTTP Helpers ──────────────────────────────────────────────────────────────

  Future<http.Response> get(Uri uri) async {
    final headers = await _getHeaders();
    return http.get(uri, headers: headers);
  }

  Future<http.Response> post(Uri uri, {Object? body}) async {
    final headers = await _getHeaders();

    return http.post(uri, headers: headers, body: body);
  }

  Future<http.Response> put(Uri uri, {Object? body}) async {
    final headers = await _getHeaders();

    return http.put(uri, headers: headers, body: body);
  }

  Future<http.Response> delete(Uri uri) async {
    final headers = await _getHeaders();

    return http.delete(uri, headers: headers);
  }

  Map<String, dynamic> jsonDecodeBody(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {'data': decoded};
  }

  // ── Response handler ─────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final decoded = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi habis, silakan login kembali');
    }
    if (response.statusCode == 403) {
      final msg =
          (decoded is Map)
              ? (decoded['message'] ?? 'Akses ditolak')
              : 'Akses ditolak';
      throw Exception(msg);
    }
    if (response.statusCode == 404) {
      throw Exception('Data tidak ditemukan');
    }
    if (response.statusCode == 422) {
      final msg = (decoded is Map) ? (decoded['message'] ?? '') : '';
      final errors =
          (decoded is Map)
              ? (decoded['errors'] ?? decoded['message'])
              : decoded;
      if (msg is String && msg.isNotEmpty && (decoded['errors'] == null)) {
        throw Exception(msg);
      }
      throw Exception(_formatValidationErrors(errors));
    }
    if (response.statusCode == 500) {
      final msg =
          (decoded is Map)
              ? (decoded['message'] ??
                  decoded['error'] ??
                  'Terjadi kesalahan pada server')
              : 'Terjadi kesalahan pada server (500)';
      throw Exception(msg);
    }
    throw Exception('Server error (${response.statusCode})');
  }

  String _formatValidationErrors(dynamic errors) {
    if (errors is Map) {
      final pesanList = <String>[];
      errors.forEach((key, value) {
        if (value is List) {
          pesanList.addAll(value.map((e) => e.toString()));
        } else {
          pesanList.add(value.toString());
        }
      });
      if (pesanList.isNotEmpty) return pesanList.first;
    }
    return errors?.toString() ?? 'Validasi gagal';
  }

  // ── Helper: kirim multipart request (untuk upload foto) ──────────────────────
  Future<Map<String, dynamic>> _multipart({
    required String method,
    required String endpoint,
    required Map<String, String> fields,
    File? file,
    String fileField = 'dokumentasi',
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final request = http.MultipartRequest(method, uri);

    final headers = await _getAuthHeader();
    request.headers.addAll(headers);

    request.fields.addAll(fields);

    if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(fileField, file.path),
      );
    }

    final streamed = await request.send();

    final response = await http.Response.fromStream(streamed);

    return _handleResponse(response);
  }

  // ============================================================
  // AUTH
  // ============================================================

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, data['token']);
        await prefs.setString(AppConstants.keyRole, data['user']['peran']);
        await prefs.setInt(AppConstants.keyUserId, data['user']['id']);
        await prefs.setString(
          AppConstants.keyUsername,
          data['user']['username'],
        );
        await prefs.setString(
          AppConstants.keyNamaDepan,
          data['user']['nama_depan'],
        );
        await prefs.setString(
          AppConstants.keyNamaBelakang,
          data['user']['nama_belakang'],
        );
        return {
          'success': true,
          'role': data['user']['peran'],
          'user': data['user'],
        };
      }

      final error = jsonDecode(response.body);
      return {'success': false, 'message': error['message'] ?? 'Login gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': data['username'],
          'nama_depan': data['nama_depan'],
          'nama_belakang': data['nama_belakang'],
          'email': data['email'],
          'password': data['password'],
          'password_confirmation': data['password_confirmation'],
          'peran': data['role'],
        }),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final headers = await _getHeaders();
      await http.post(Uri.parse('$baseUrl/logout'), headers: headers);
    } catch (_) {
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    }
  }

  // ============================================================
  // DASHBOARD
  // ============================================================

  Future<Map<String, dynamic>> getDashboardSiswa() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/siswa'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getDashboardMentor() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/mentor'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // ============================================================
  // AKTIVITAS
  // ============================================================

  Future<Map<String, dynamic>> getAktivitas({String? status}) async {
    final headers = await _getHeaders();
    print(headers);
    final uri = Uri.parse(
      '$baseUrl/aktivitas',
    ).replace(queryParameters: status != null ? {'status': status} : null);
    final response = await http.get(uri, headers: headers);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getAktivitasById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/aktivitas/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getAktivitasFormData() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/aktivitas/form-data'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createAktivitas({
    required int idLahan,
    required String namaKegiatan,
    String? namaTahapan,
    String? catatan,
    File? dokumentasi,
  }) async {
    final fields = <String, String>{
      'id_lahan': idLahan.toString(),
      'nama_kegiatan': namaKegiatan,
      if (namaTahapan != null) 'nama_tahapan': namaTahapan,
      if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
    };

    return _multipart(
      method: 'POST',
      endpoint: '/aktivitas',
      fields: fields,
      file: dokumentasi,
    );
  }

  Future<Map<String, dynamic>> updateAktivitas(
    int id, {
    String? namaKegiatan,
    String? catatan,
    File? dokumentasi,
  }) async {
    final fields = <String, String>{
      '_method': 'PUT',
      if (namaKegiatan != null) 'nama_kegiatan': namaKegiatan,
      if (catatan != null) 'catatan': catatan,
    };

    return _multipart(
      method: 'POST',
      endpoint: '/aktivitas/$id',
      fields: fields,
      file: dokumentasi,
    );
  }

  Future<Map<String, dynamic>> updateProgressAktivitas({
    required int id,
    String? catatan,
    File? dokumentasi,
  }) async {
    final fields = <String, String>{
      '_method': 'PUT',
      if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
    };

    return _multipart(
      method: 'POST',
      endpoint: '/aktivitas/$id/update',
      fields: fields,
      file: dokumentasi,
    );
  }

  Future<Map<String, dynamic>> deleteAktivitas(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/aktivitas/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> verifikasiAktivitas(
    int id, {
    required String statusVerifikasi,
    String? catatanMentor,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/aktivitas/$id/verifikasi'),
      headers: headers,
      body: jsonEncode({
        'status_verifikasi': statusVerifikasi,
        if (catatanMentor != null && catatanMentor.isNotEmpty)
          'catatan_mentor': catatanMentor,
      }),
    );
    return _handleResponse(response);
  }

  // ============================================================
  // SOP
  // ============================================================

  Future<Map<String, dynamic>> getSopByKomoditas(int idKomoditas) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/sop/$idKomoditas'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> toggleSopProgress(int idSopLangkah) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/sop/progress'),
      headers: headers,
      body: jsonEncode({'id_sop_langkah': idSopLangkah}),
    );
    return _handleResponse(response);
  }

  // ============================================================
  // KOMODITAS
  // ============================================================

  Future<List<dynamic>> getKomoditas() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/komoditas'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  // ============================================================
  // USERS
  // ============================================================

  /// GET /api/users/mentor - List semua mentor
  Future<List<dynamic>> getMentorList() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/users/mentor'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  /// GET /api/users/siswa-tersedia - List siswa belum punya kelompok
  Future<List<dynamic>> getSiswaTersedia() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/users/siswa-tersedia'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  // ============================================================
  // KELOMPOK
  // ============================================================

  /// GET /api/kelompok - List kelompok user
  Future<List<dynamic>> getKelompok() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/kelompok'),
        headers: headers,
      );

      print('========== GET KELOMPOK ==========');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      print('===================================');

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat kelompok: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('data')) {
          final data = decoded['data'];
          if (data is List) {
            return data;
          } else if (data is Map) {
            return [data];
          } else {
            return [];
          }
        }
        return [decoded];
      }

      return [];
    } catch (e) {
      print('Error getKelompok: $e');
      return [];
    }
  }

  /// GET /api/kelompok/{id} - Detail kelompok
  Future<Map<String, dynamic>> getKelompokById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/kelompok/$id'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as Map<String, dynamic>? ?? {};
  }

  /// GET /api/kelompok/{id}/progress - Progress kelompok
  Future<List<dynamic>> getKelompokProgress(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/kelompok/$id/progress'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  /// POST /api/kelompok/buat - Buat kelompok (siswa jadi ketua)
  Future<Map<String, dynamic>> buatKelompok({
    required String namaKelompok,
    required String tipeLahan,
    required int idMentor,
    required int idKomoditas,
    List<int> anggotaTambahan = const [],
  }) async {
    final headers = await _getHeaders();

    final body = <String, dynamic>{
      'nama_kelompok': namaKelompok,
      'tipe_lahan': tipeLahan,
      'id_mentor': idMentor,
      'id_komoditas': idKomoditas,
    };

    if (anggotaTambahan.isNotEmpty) {
      body['anggota_tambahan'] = anggotaTambahan;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/kelompok/buat'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  /// POST /api/kelompok - Create kelompok (via apiResource)
  Future<Map<String, dynamic>> createKelompok(Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/kelompok'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  /// GET /api/kelompok/tersedia - Kelompok yang bisa digabung
  Future<List<dynamic>> getKelompokTersedia() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/kelompok/tersedia'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  /// POST /api/kelompok/{id}/gabung - Gabung ke kelompok
  Future<Map<String, dynamic>> gabungKelompok(int idKelompok) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/kelompok/$idKelompok/gabung'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  /// PUT /api/kelompok/{id} - Update kelompok
  Future<Map<String, dynamic>> updateKelompok(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/kelompok/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  /// DELETE /api/kelompok/{id} - Hapus kelompok
  Future<Map<String, dynamic>> deleteKelompok(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/kelompok/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // ============================================================
  // LAHAN
  // ============================================================

  Future<List<dynamic>> getLahan() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/lahan'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  Future<Map<String, dynamic>> getLahanById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/lahan/$id'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as Map<String, dynamic>? ?? result;
  }

  Future<Map<String, dynamic>> createLahan(
    Map<String, dynamic> data, {
    File? dokumentasi,
  }) async {
    final fields = <String, String>{};
    data.forEach((k, v) {
      if (v != null) fields[k] = v.toString();
    });

    return _multipart(
      method: 'POST',
      endpoint: '/lahan',
      fields: fields,
      file: dokumentasi,
      fileField: 'dokumentasi',
    );
  }

  Future<Map<String, dynamic>> updateLahan(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/lahan/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteLahan(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/lahan/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // ============================================================
  // KALENDER
  // ============================================================

  Future<List<dynamic>> getKalender() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/kalender'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  Future<Map<String, dynamic>> getKalenderById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/kalender/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createKalender(Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/kalender'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateKalender(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/kalender/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteKalender(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/kalender/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<List<dynamic>> getKalenderFiltered({
    int? idLahan,
    int? bulan,
    int? tahun,
  }) async {
    final headers = await _getHeaders();

    final params = <String, String>{};

    if (idLahan != null) {
      params['id_lahan'] = idLahan.toString();
    }

    if (bulan != null) {
      params['bulan'] = bulan.toString();
    }

    if (tahun != null) {
      params['tahun'] = tahun.toString();
    }

    final uri = Uri.parse(
      '$baseUrl/kalender',
    ).replace(queryParameters: params.isEmpty ? null : params);

    final response = await http.get(uri, headers: headers);

    final result = await _handleResponse(response);

    return result['data'] as List<dynamic>? ?? [];
  }

  // ============================================================
  // PROPOSAL
  // ============================================================

  Future<List<dynamic>> getProposal() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/proposal'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  Future<Map<String, dynamic>> getProposalById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/proposal/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createProposal(Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/proposal'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateProposal(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/proposal/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> submitProposal(int id) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/proposal/$id/submit'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> reviewProposal(
    int id,
    String status, [
    String? catatan,
    double? nilai,
  ]) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/proposal/$id/review'),
      headers: headers,
      body: jsonEncode({
        'status': status,
        if (catatan != null && catatan.isNotEmpty) 'catatan_mentor': catatan,
        if (nilai != null) 'nilai_proposal': nilai,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> reviewRab(
    int id, {
    required String statusRab,
    String? catatanRabMentor,
    double? nilaiRab,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/proposal/$id/review-rab'),
      headers: headers,
      body: jsonEncode({
        'status_rab': statusRab,
        if (catatanRabMentor != null && catatanRabMentor.isNotEmpty)
          'catatan_rab_mentor': catatanRabMentor,
        if (nilaiRab != null) 'nilai_rab': nilaiRab,
      }),
    );
    return _handleResponse(response);
  }

  // ============================================================
  // RAB
  // ============================================================

  Future<List<dynamic>> getRab({int? idProposal}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('$baseUrl/rab').replace(
      queryParameters:
          idProposal != null ? {'id_proposal': idProposal.toString()} : null,
    );
    final response = await http.get(uri, headers: headers);
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  Future<Map<String, dynamic>> getRabDetail(int idProposal) async {
    final headers = await _getHeaders();
    final uri = Uri.parse(
      '$baseUrl/rab',
    ).replace(queryParameters: {'id_proposal': idProposal.toString()});
    final response = await http.get(uri, headers: headers);
    return _handleResponse(response);
  }

  Future<List<dynamic>> getRabByProposal(int idProposal) async {
    return getRab(idProposal: idProposal);
  }

  Future<Map<String, dynamic>> getRabById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/rab/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createRab(Map<String, dynamic> data) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/rab'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateRab(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/rab/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteRab(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/rab/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // ============================================================
  // DISKUSI
  // ============================================================

  Future<List<dynamic>> getDiskusi({int? idKelompok}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('$baseUrl/diskusi').replace(
      queryParameters:
          idKelompok != null ? {'id_kelompok': idKelompok.toString()} : null,
    );
    final response = await http.get(uri, headers: headers);
    final result = await _handleResponse(response);
    return result['data'] as List<dynamic>? ?? [];
  }

  Future<Map<String, dynamic>> getDiskusiById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/diskusi/$id'),
      headers: headers,
    );
    final result = await _handleResponse(response);
    return result['data'] as Map<String, dynamic>? ?? result;
  }

  Future<Map<String, dynamic>> createDiskusi({
    int? idKelompok,
    String? judul,
    required String pesan,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/diskusi'),
      headers: headers,
      body: jsonEncode({
        if (idKelompok != null) 'id_kelompok': idKelompok,
        if (judul != null && judul.isNotEmpty) 'judul': judul,
        'pesan': pesan,
      }),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateDiskusi(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/diskusi/$id'),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deleteDiskusi(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/diskusi/$id'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> replyDiskusi(int id, String pesan) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/diskusi/$id/reply'),
      headers: headers,
      body: jsonEncode({'pesan': pesan}),
    );
    return _handleResponse(response);
  }

  // ============================================================
  // GETTER HELPERS
  // ============================================================

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyRole);
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(AppConstants.keyUserId);
  }

  Future<String?> getNamaDepan() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyNamaDepan);
  }

  Future<String?> getNamaBelakang() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyNamaBelakang);
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyUsername);
  }
}