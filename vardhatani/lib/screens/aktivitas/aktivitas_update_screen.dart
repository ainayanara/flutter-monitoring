import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/image_helper.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';
import '../../utils/image_helper.dart';

class AktivitasUpdateScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  const AktivitasUpdateScreen({super.key, required this.item});

  @override
  State<AktivitasUpdateScreen> createState() => _AktivitasUpdateScreenState();
}

class _AktivitasUpdateScreenState extends State<AktivitasUpdateScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _catatanController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _fotoFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill catatan yang sudah ada
    _catatanController.text = widget.item['catatan'] ?? '';
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  // ── Getter data aktivitas ────────────────────────────────────────────────────
  String get _namaKegiatan =>
      widget.item['nama_kegiatan'] ?? widget.item['jenis_kegiatan'] ?? '-';

  String get _namaLahan =>
      widget.item['nama_lahan'] ?? widget.item['tipe_lahan'] ?? '-';


  String? get _fotoLama => widget.item['dokumentasi'] as String?;

  String? get _statusVerifikasi =>
    widget.item['status_verifikasi']?.toString();

  String? get _catatanMentor =>
      widget.item['catatan_mentor']?.toString();

  double? get _nilai {
    final n = widget.item['nilai'];
    if (n == null) return null;
    return double.tryParse(n.toString());
  }

  bool get _sudahDireview =>
      _statusVerifikasi == 'disetujui' ||
      _statusVerifikasi == 'revisi';

  // ── Pilih foto ───────────────────────────────────────────────────────────────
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
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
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

  // ── Submit: updateProgress → status jadi 'selesai', pending verifikasi ───────
  Future<void> _submit() async {
    final catatan = _catatanController.text.trim();
    if (catatan.isEmpty && _fotoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi catatan atau tambahkan foto terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _apiService.updateProgressAktivitas(
        id: widget.item['id'] as int,
        catatan: catatan.isEmpty ? null : catatan,
        dokumentasi: _fotoFile,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan aktivitas terkirim, menunggu verifikasi mentor'),
            backgroundColor: AppConstants.greenMain,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal kirim laporan: $e')),
        );
      }
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: 'Aktivitas harian', showBack: true),
      body: SingleChildScrollView(
        
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apa yang mau anda input?',
              style: TextStyle(color: AppConstants.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            if (_sudahDireview) ...[
              _buildReviewCard(),
              const SizedBox(height: 20),
            ],
            
            
            // ── Card hijau (sama persis dengan form tambah) ──────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppConstants.greenMain,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kegiatan (read-only, tampil sebagai "dropdown" non-editable)
                  _buildLabel('Kegiatan'),
                  const SizedBox(height: 6),
                  _buildReadonlyBox(_namaKegiatan),
                  const SizedBox(height: 16),

                  // Lahan (read-only)
                  _buildLabel('Lahan'),
                  const SizedBox(height: 6),
                  _buildReadonlyBox(_namaLahan),
                  const SizedBox(height: 16),

                  // Catatan
                  _buildLabel('Catatan'),
                  const SizedBox(height: 6),
                  _buildTextField(),
                  const SizedBox(height: 16),

                  // Dokumentasi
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
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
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
    Widget _buildReviewCard() {
      Color color;

      switch (_statusVerifikasi) {
        case 'disetujui':
          color = Colors.green;
          break;
        case 'revisi':
          color = Colors.orange;
          break;
        default:
          color = Colors.grey;
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [
                Icon(Icons.verified,color: color),
                const SizedBox(width:8),

                Text(
                  _statusVerifikasi == 'disetujui'
                      ? "Aktivitas Disetujui"
                      : "Perlu Revisi",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            if (_nilai != null) ...[
              const SizedBox(height:16),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal:14,
                  vertical:10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [

                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),

                    const SizedBox(width:10),

                    Text(
                      "Nilai : ${_nilai!.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if ((_catatanMentor ?? '').isNotEmpty) ...[
              const SizedBox(height:16),

              const Text(
                "Catatan Mentor",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height:6),

              Text(_catatanMentor!),
            ],
          ],
        ),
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

  // Kotak putih read-only (mirip dropdown tapi tidak bisa diubah)
  Widget _buildReadonlyBox(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        value,
        style: const TextStyle(fontSize: 14, color: AppConstants.textPrimary),
      ),
    );
  }

  Widget _buildTextField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _catatanController,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Tulis catatan aktivitas...',
          hintStyle: TextStyle(color: Colors.grey),
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // ── Foto picker: tampilkan preview foto baru, atau foto lama dari server ─────
  Widget _buildFotoPicker() {
    final bool adaFotoBaru = _fotoFile != null;
    final bool adaFotoLama = _fotoLama != null && _fotoLama!.isNotEmpty;
    final bool adaFoto = adaFotoBaru || adaFotoLama;

    return GestureDetector(
      onTap: _pilihFoto,
      child: Container(
        height: adaFoto ? 180 : 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: adaFoto
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: adaFotoBaru
                        ? Image.file(_fotoFile!, fit: BoxFit.cover)
                        : ImageHelper.networkImage(
                            url: _fotoLama,
                            fit: BoxFit.cover,
                            height: 180,
                          ),
                  ),
                  // Overlay "ganti foto"
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Tap untuk ganti foto',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Tombol hapus foto baru
                  if (adaFotoBaru)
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