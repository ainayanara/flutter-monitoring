import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class AktivitasFormScreen extends StatefulWidget {
  const AktivitasFormScreen({super.key});

  @override
  State<AktivitasFormScreen> createState() => _AktivitasFormScreenState();
}

class _AktivitasFormScreenState extends State<AktivitasFormScreen> {
  final ApiService _apiService = ApiService();
  final _catatanController = TextEditingController();

  // ── State ────────────────────────────────────────────────────────────────────
  bool _isLoadingForm = true;
  bool _isSubmitting = false;

  // Data dari /api/aktivitas/form-data
  List<Map<String, dynamic>> _lahanList = [];
  Map<String, dynamic>? _selectedLahan;

  // Data dari /api/sop/{id_komoditas}
  List<Map<String, dynamic>> _kegiatanList = [];
  Map<String, dynamic>? _selectedKegiatan;
  bool _isLoadingSop = false;

  // Foto dokumentasi
  File? _fotoFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  // ── Load dropdown Lahan dari /api/aktivitas/form-data ────────────────────────
  Future<void> _loadFormData() async {
    setState(() => _isLoadingForm = true);
    try {
      final result = await _apiService.getAktivitasFormData();
      final data = result['data'] as Map<String, dynamic>? ?? {};
      final lahanRaw = data['lahan'] as List<dynamic>? ?? [];
      if (mounted) {
        setState(() {
          _lahanList = lahanRaw.cast<Map<String, dynamic>>();
          _isLoadingForm = false;
        });
      }
    } catch (e) {
      debugPrint('Error load form data: $e');
      if (mounted) setState(() => _isLoadingForm = false);
    }
  }

  // ── Saat lahan dipilih, load SOP berdasarkan id_komoditas lahan ──────────────
  Future<void> _onLahanChanged(Map<String, dynamic>? lahan) async {
    setState(() {
      _selectedLahan = lahan;
      _selectedKegiatan = null;
      _kegiatanList = [];
    });

    if (lahan == null) return;

    // id_komoditas ada di dalam objek lahan dari form-data
    // field: { id, label, komoditas, jenis_lahan, tipe_lahan }
    // kita perlu id_komoditas → ambil dari lahan.id lalu cek SOP
    // Karena form-data tidak return id_komoditas langsung, kita kirim
    // id_lahan ke SOP endpoint via getAktivitasFormData yang sudah
    // menyertakan field komoditas. Gunakan nama komoditas untuk label,
    // tapi butuh id_komoditas → perlu tambahkan ke response form-data.
    //
    // WORKAROUND: simpan id_komoditas di dalam map lahan saat dipass dari API.
    // Pastikan ApiService.getAktivitasFormData() menyertakan 'id_komoditas'
    // di setiap item lahan (tambahkan field ini di AktivitasController::formData).

    final idKomoditas = lahan['id_komoditas'];
    if (idKomoditas == null) {
      debugPrint('id_komoditas tidak ada di response form-data. '
          'Tambahkan field id_komoditas di AktivitasController::formData().');
      return;
    }

    setState(() => _isLoadingSop = true);
    try {
      final result = await _apiService.getSopByKomoditas(idKomoditas as int);
      final sopList = result['data'] as List<dynamic>? ?? [];
      if (mounted) {
        setState(() {
          // Flatten: setiap SOP punya nama_tahapan → dijadikan opsi kegiatan
          _kegiatanList = sopList
              .map((s) => {
                    'id': s['id'],
                    'label': s['nama_tahapan'] as String? ?? '-',
                    'estimasi_hari': s['estimasi_hari'],
                  })
              .toList()
              .cast<Map<String, dynamic>>();
          _isLoadingSop = false;
        });
      }
    } catch (e) {
      debugPrint('Error load SOP: $e');
      if (mounted) setState(() => _isLoadingSop = false);
    }
  }

  // ── Pilih foto dari galeri atau kamera ───────────────────────────────────────
  Future<void> _pilihFoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto dari kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1280,
    );

    if (picked != null && mounted) {
      setState(() => _fotoFile = File(picked.path));
    }
  }

  // ── Submit form ──────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (_selectedLahan == null) {
      _showSnack('Pilih lahan terlebih dahulu');
      return;
    }
    if (_selectedKegiatan == null) {
      _showSnack('Pilih kegiatan terlebih dahulu');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _apiService.createAktivitas(
        idLahan: _selectedLahan!['id'] as int,
        namaKegiatan: _selectedKegiatan!['label'] as String,
        catatan: _catatanController.text.trim().isEmpty
            ? null
            : _catatanController.text.trim(),
        dokumentasi: _fotoFile,
      );

      if (mounted) {
        _showSnack('Aktivitas berhasil dicatat', success: true);
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _showSnack('Gagal menambah aktivitas: $e');
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? AppConstants.greenMain : Colors.red[700],
    ));
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppConstants.textPrimary,
        title: const Text(
          'Aktivitas harian',
          style: TextStyle(
            color: AppConstants.greenMain,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: _isLoadingForm
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sub-judul
                  const Text(
                    'Apa yang mau anda input?',
                    style: TextStyle(color: AppConstants.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 20),

                  // ── Card form hijau ──────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppConstants.greenMain,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dropdown Kegiatan
                        _buildLabel('Kegiatan'),
                        const SizedBox(height: 6),
                        _buildDropdownKegiatan(),
                        const SizedBox(height: 16),

                        // Dropdown Lahan
                        _buildLabel('Lahan'),
                        const SizedBox(height: 6),
                        _buildDropdownLahan(),
                        const SizedBox(height: 16),

                        // Catatan
                        _buildLabel('Catatan'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: _catatanController,
                          hint: 'Tulis catatan aktivitas...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Dokumentasi (foto)
                        _buildLabel('Dokumentasi'),
                        const SizedBox(height: 6),
                        _buildFotoPicker(),
                        const SizedBox(height: 24),

                        // Tombol Simpan
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4CAF50).withAlpha(200),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    'Simpan',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            bottomNavigationBar: BottomNavWrapper(currentIndex: 1),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      
    );
  }

  // ── Dropdown Kegiatan (dari SOP) ─────────────────────────────────────────────
  Widget _buildDropdownKegiatan() {
    if (_isLoadingSop) {
      return _buildDropdownBox(
        child: const Row(
          children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            Text('Memuat kegiatan...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_selectedLahan == null) {
      return _buildDropdownBox(
        child: const Text('Pilih lahan dulu', style: TextStyle(color: Colors.grey)),
      );
    }

    if (_kegiatanList.isEmpty) {
      return _buildDropdownBox(
        child: const Text('Tidak ada SOP untuk lahan ini', style: TextStyle(color: Colors.grey)),
      );
    }

    return _buildDropdownBox(
      child: DropdownButton<Map<String, dynamic>>(
        value: _selectedKegiatan,
        hint: const Text('Pilih kegiatan'),
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: _kegiatanList.map((k) {
          return DropdownMenuItem(
            value: k,
            child: Text(k['label'] as String),
          );
        }).toList(),
        onChanged: (v) => setState(() => _selectedKegiatan = v),
      ),
    );
  }

  // ── Dropdown Lahan ───────────────────────────────────────────────────────────
  Widget _buildDropdownLahan() {
    if (_lahanList.isEmpty) {
      return _buildDropdownBox(
        child: const Text(
          'Belum ada lahan. Tambahkan di fitur Lahan.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return _buildDropdownBox(
      child: DropdownButton<Map<String, dynamic>>(
        value: _selectedLahan,
        hint: const Text('Pilih lahan'),
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: _lahanList.map((l) {
          return DropdownMenuItem(
            value: l,
            child: Text(l['label'] as String? ?? '-'),
          );
        }).toList(),
        onChanged: _onLahanChanged,
      ),
    );
  }

  Widget _buildDropdownBox({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // ── Foto picker ──────────────────────────────────────────────────────────────
  Widget _buildFotoPicker() {
    return GestureDetector(
      onTap: _pilihFoto,
      child: Container(
        height: _fotoFile != null ? 160 : 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: _fotoFile != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(_fotoFile!, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => setState(() => _fotoFile = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.add_photo_alternate_outlined, color: Colors.grey),
                  SizedBox(width: 8),
                  Text('Tambah foto dokumentasi', style: TextStyle(color: Colors.grey)),
                ],
              ),
      ),
    );
  }
}