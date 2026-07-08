import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class KelompokFormScreen extends StatefulWidget {
  const KelompokFormScreen({super.key});

  @override
  State<KelompokFormScreen> createState() => _KelompokFormScreenState();
}

class _KelompokFormScreenState extends State<KelompokFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  final _namaKelompokController = TextEditingController();

  List<Map<String, dynamic>> _mentorList = [];
  List<Map<String, dynamic>> _siswaTersediaList = [];
  final Set<int> _anggotaTambahanTerpilih = {};

  int? _selectedMentorId;
  int? _selectedKomoditasId;
  List<Map<String, dynamic>> _komoditasList = [];
  String _tipeLahan = 'open_field';

  String _namaUser = 'Pengguna';
  int? _userId;

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _namaKelompokController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();

      // Ambil data paralel
      final results = await Future.wait([
        _apiService.getMentorList(),
        _apiService.getKomoditas(),
        _apiService.getSiswaTersedia(),
      ]);

      if (!mounted) return;
      setState(() {
        // FIX: pakai AppConstants.keyUserId dan AppConstants.keyNama
        _userId = prefs.getInt(AppConstants.keyUserId);
        _namaUser =
            prefs.getString(AppConstants.keyNamaDepan) ??
            prefs.getString(AppConstants.keyUsername) ??
            'Pengguna';

        _mentorList =
            (results[0])
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .where((m) => m['id'] != null)
                .toList();

        _komoditasList =
            (results[1])
                .whereType<Map>()
                .map((k) => Map<String, dynamic>.from(k))
                .where((k) => k['id'] != null)
                .toList();

        // Exclude diri sendiri dari anggota tambahan (dia otomatis ketua)
        _siswaTersediaList =
            (results[2])
                .whereType<Map>()
                .map((s) => Map<String, dynamic>.from(s))
                .where((s) => s['id'] != null && s['id'] != _userId)
                .toList();

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = _clean(e);
        });
      }
    }
  }

  String _namaLengkap(Map<String, dynamic> user) {
    final depan = user['nama_depan']?.toString() ?? '';
    final belakang = user['nama_belakang']?.toString() ?? '';
    final nama = '$depan $belakang'.trim();
    return nama.isEmpty ? (user['username']?.toString() ?? 'Pengguna') : nama;
  }

  String _clean(Object e) {
    final s = e.toString();
    return s.startsWith('Exception: ') ? s.substring(11) : s;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMentorId == null) {
      _snack('Pilih mentor terlebih dahulu', error: true);
      return;
    }
    if (_selectedKomoditasId == null) {
      _snack('Pilih komoditas terlebih dahulu', error: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _apiService.buatKelompok(
        namaKelompok: _namaKelompokController.text.trim(),
        tipeLahan: _tipeLahan,
        idMentor: _selectedMentorId!,
        idKomoditas: _selectedKomoditasId!,
        anggotaTambahan: _anggotaTambahanTerpilih.toList(),
      );
      if (mounted) {
        _snack('Kelompok berhasil dibuat! Kamu menjadi ketua kelompok.');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _snack(_clean(e), error: true);
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            error ? AppConstants.errorRed : AppConstants.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF4F6F8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Tambah Kelompok', showBack: true),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingPage),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Banner error load data
                      if (_loadError != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppConstants.errorRed.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _loadError!,
                            style: const TextStyle(
                              color: AppConstants.errorRed,
                            ),
                          ),
                        ),

                      // Banner peringatan
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppConstants.warningOrange.withAlpha(35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppConstants.warningOrange.withAlpha(90),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppConstants.warningOrange,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pastikan kamu dan tim sudah sepakat sebelum membuat kelompok. '
                                'Kamu otomatis menjadi ketua. Satu siswa hanya boleh berada di satu kelompok. '
                                'Jika tim kamu sudah punya kelompok, gunakan tombol "Gabung" saja.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.brown.shade800,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Form card
                      Container(
                        padding: const EdgeInsets.all(AppConstants.paddingCard),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusCard,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Buat Kelompok Budidaya',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Isi informasi kelompok agar kegiatan budidaya dapat dipantau.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppConstants.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Nama kelompok
                            TextFormField(
                              controller: _namaKelompokController,
                              decoration: _dec(
                                'Nama Kelompok',
                                hint: 'Contoh: Kelompok Timun A',
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Nama kelompok wajib diisi'
                                          : null,
                            ),
                            const SizedBox(height: 14),

                            // Dropdown mentor
                            DropdownButtonFormField<int>(
                              value: _selectedMentorId,
                              decoration: _dec('Pilih Mentor'),
                              hint: Text(
                                _mentorList.isEmpty
                                    ? 'Tidak ada mentor tersedia'
                                    : 'Pilih mentor',
                              ),
                              items:
                                  _mentorList.map((m) {
                                    final id =
                                        m['id'] is int
                                            ? m['id'] as int
                                            : int.tryParse('${m['id']}') ?? 0;
                                    return DropdownMenuItem<int>(
                                      value: id,
                                      child: Text(_namaLengkap(m)),
                                    );
                                  }).toList(),
                              onChanged:
                                  _mentorList.isEmpty
                                      ? null
                                      : (v) =>
                                          setState(() => _selectedMentorId = v),
                              validator:
                                  (v) => v == null ? 'Pilih mentor' : null,
                            ),
                            if (_mentorList.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'Belum ada mentor terdaftar. Hubungi admin.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppConstants.warningOrange,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 14),

                            // Dropdown komoditas
                            DropdownButtonFormField<int>(
                              value: _selectedKomoditasId,
                              decoration: _dec('Pilih Komoditas'),
                              hint: Text(
                                _komoditasList.isEmpty
                                    ? 'Belum ada komoditas'
                                    : 'Pilih komoditas',
                              ),
                              items:
                                  _komoditasList.map((item) {
                                    final id =
                                        item['id'] is int
                                            ? item['id'] as int
                                            : int.tryParse('${item['id']}') ??
                                                0;
                                    return DropdownMenuItem<int>(
                                      value: id,
                                      child: Text(
                                        item['nama_komoditas']?.toString() ??
                                            '-',
                                      ),
                                    );
                                  }).toList(),
                              onChanged:
                                  _komoditasList.isEmpty
                                      ? null
                                      : (v) => setState(
                                        () => _selectedKomoditasId = v,
                                      ),
                              validator:
                                  (v) => v == null ? 'Pilih komoditas' : null,
                            ),
                            if (_komoditasList.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'Data komoditas kosong. Jalankan seeder terlebih dahulu.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppConstants.warningOrange,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 14),

                            // Tipe lahan
                            DropdownButtonFormField<String>(
                              value: _tipeLahan,
                              decoration: _dec('Tipe Lahan'),
                              items: const [
                                DropdownMenuItem(
                                  value: 'open_field',
                                  child: Text('Open Field'),
                                ),
                                DropdownMenuItem(
                                  value: 'greenhouse',
                                  child: Text('Greenhouse'),
                                ),
                              ],
                              onChanged:
                                  (v) => setState(
                                    () => _tipeLahan = v ?? 'open_field',
                                  ),
                            ),
                            const SizedBox(height: 16),

                            // Ketua info
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppConstants.greenMain.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppConstants.greenMain
                                        .withAlpha(40),
                                    child: Text(
                                      _namaUser.isNotEmpty
                                          ? _namaUser[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: AppConstants.greenMain,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Ketua kelompok',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          '$_namaUser (akun yang sedang login)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppConstants.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Anggota tambahan
                            _buildAnggotaTambahanPicker(),
                            const SizedBox(height: 24),

                            // Tombol simpan
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed:
                                    (_isSubmitting ||
                                            _mentorList.isEmpty ||
                                            _komoditasList.isEmpty)
                                        ? null
                                        : _submitForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.greenMain,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusBtn,
                                    ),
                                  ),
                                ),
                                child:
                                    _isSubmitting
                                        ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                        : const Text(
                                          'Simpan Kelompok',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildAnggotaTambahanPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tambah Anggota (opsional)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          'Pilih teman yang belum punya kelompok, atau kosongkan dan biarkan mereka gabung sendiri nanti.',
          style: TextStyle(fontSize: 12, color: AppConstants.textSecondary),
        ),
        const SizedBox(height: 10),
        if (_siswaTersediaList.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Belum ada siswa lain yang tersedia untuk ditambahkan.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppConstants.textSecondary,
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppConstants.borderColor),
              borderRadius: BorderRadius.circular(10),
            ),
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _siswaTersediaList.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final siswa = _siswaTersediaList[index];
                final id =
                    siswa['id'] is int
                        ? siswa['id'] as int
                        : int.tryParse('${siswa['id']}') ?? 0;
                return CheckboxListTile(
                  dense: true,
                  value: _anggotaTambahanTerpilih.contains(id),
                  activeColor: AppConstants.greenMain,
                  title: Text(
                    _namaLengkap(siswa),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  subtitle:
                      siswa['username'] != null
                          ? Text(
                            '@${siswa['username']}',
                            style: const TextStyle(fontSize: 11.5),
                          )
                          : null,
                  onChanged:
                      (checked) => setState(() {
                        if (checked == true) {
                          _anggotaTambahanTerpilih.add(id);
                        } else {
                          _anggotaTambahanTerpilih.remove(id);
                        }
                      }),
                );
              },
            ),
          ),
        if (_anggotaTambahanTerpilih.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${_anggotaTambahanTerpilih.length} anggota terpilih',
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.greenMain,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
