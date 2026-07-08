import 'package:flutter/material.dart';
import '../../models/komoditas.dart';
import '../../models/sop.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/json_utils.dart';
import '../../widgets/bounce_tap.dart';
import 'sop_langkah_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class SopTahapanScreen extends StatefulWidget {
  final KomoditasModel komoditas;
  final bool isMentor;

  const SopTahapanScreen({
    super.key,
    required this.komoditas,
    this.isMentor = false,
  });

  @override
  State<SopTahapanScreen> createState() => _SopTahapanScreenState();
}

class _SopTahapanScreenState extends State<SopTahapanScreen> {
  final ApiService _apiService = ApiService();
  List<Sop> _sopList = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSop();
  }

  Future<void> _loadSop() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getSopByKomoditas(widget.komoditas.id);
      final list = JsonUtils.asMapList(response);
      setState(() {
        _sopList = list.map((json) => Sop.fromJson(json)).toList();
      });
    } catch (e) {
      setState(() => _errorMessage = 'Gagal memuat tahapan SOP: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openLangkah(Sop sop, int index) async {
    final result = await Navigator.of(context).push<Sop>(
      MaterialPageRoute<Sop>(
        builder:
            (_) => SopLangkahScreen(
              sop: sop,
              komoditas: widget.komoditas,
              isMentor: widget.isMentor,
            ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _sopList[index] = result);
    }
  }

  // ✅ UBAH: Reset → Hapus Progress
  Future<void> _hapusProgress() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Hapus Progress'),
            content: const Text(
              'Semua progress SOP akan dihapus. '
              'Kamu bisa mengulang SOP dari awal. Lanjutkan?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorRed,
                ),
                child: const Text(
                  'Hapus',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (konfirmasi != true) return;

    // Hapus semua progress dengan mengirim toggle untuk setiap langkah
    try {
      setState(() => _isLoading = true);

      for (final sop in _sopList) {
        for (final langkah in sop.langkah) {
          if (langkah.selesai) {
            await _apiService.toggleSopProgress(langkah.id);
          }
        }
      }

      await _loadSop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Progress SOP berhasil dihapus'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal menghapus progress: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildTahapanRow(Sop sop, int index) {
    final isLast = index == _sopList.length - 1;

    return BounceTap(
      onTap: () => _openLangkah(sop, index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          border:
              isLast
                  ? null
                  : Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.25),
                      width: 1,
                    ),
                  ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                sop.namaTahapan.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            if (!widget.isMentor)
              Text(
                '${sop.progressPersen}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              )
            else
              const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        // ✅ AppBar sesuai form aktivitas
        title: '${widget.komoditas.namaKomoditas} Budidaya',
        showBack: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppConstants.errorRed,
                      ),
                      const SizedBox(height: 16),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadSop,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.greenMain,
                        ),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppConstants.greenMain,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Tahapan SOP',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (!widget.isMentor)
                          TextButton.icon(
                            // ✅ UBAH: Reset → Hapus Progress
                            onPressed: _hapusProgress,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppConstants.errorRed,
                              size: 18,
                            ),
                            label: const Text(
                              'Hapus Progress',
                              style: TextStyle(color: AppConstants.errorRed),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.isMentor
                          ? 'Tekan salah satu tahapan untuk membaca materi SOP.'
                          : 'Tekan salah satu tahapan untuk mulai melihat SOP budidaya.',
                      style: TextStyle(color: AppConstants.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child:
                          _sopList.isEmpty
                              ? Center(
                                child: Text(
                                  'Belum ada tahapan SOP untuk komoditas ini.',
                                  style: TextStyle(
                                    color: AppConstants.textSecondary,
                                  ),
                                ),
                              )
                              : RefreshIndicator(
                                onRefresh: _loadSop,
                                color: AppConstants.greenMain,
                                child: SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: AppConstants.greenMain,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.08),
                                          blurRadius: 16,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        for (
                                          int i = 0;
                                          i < _sopList.length;
                                          i++
                                        )
                                          _buildTahapanRow(_sopList[i], i),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                    ),
                  ],
                ),
      ),
      // ✅ TAMBAHKAN BOTTOM NAV
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 4),
    );
  }
}
