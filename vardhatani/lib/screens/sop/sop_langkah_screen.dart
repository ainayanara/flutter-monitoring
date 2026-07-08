import 'package:flutter/material.dart';
import '../../models/komoditas.dart';
import '../../models/sop.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/json_utils.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class SopLangkahScreen extends StatefulWidget {
  final Sop sop;
  final KomoditasModel komoditas;
  final bool isMentor;

  const SopLangkahScreen({
    super.key,
    required this.sop,
    required this.komoditas,
    this.isMentor = false,
  });

  @override
  State<SopLangkahScreen> createState() => _SopLangkahScreenState();
}

class _SopLangkahScreenState extends State<SopLangkahScreen> {
  final ApiService _apiService = ApiService();
  late Sop _sop;
  final Set<int> _loadingIds = {};

  @override
  void initState() {
    super.initState();
    _sop = widget.sop;
  }

  // ✅ Checkbox auto-update tanpa tombol reset
  Future<void> _toggleLangkah(SopLangkah langkah) async {
    if (widget.isMentor) return;
    if (_loadingIds.contains(langkah.id)) return;

    setState(() => _loadingIds.add(langkah.id));

    final sebelumnya = _sop;
    setState(
      () => _sop = _sop.withLangkahUpdated(langkah.id, !langkah.selesai),
    );

    try {
      final result = await _apiService.toggleSopProgress(langkah.id);
      
      // ✅ Ambil nilai selesai secara fleksibel (bisa di root, di dalam 'data', atau fallback ke toggle manual)
      final rawSelesai = result['selesai'] ?? 
                         (result['data'] is Map ? result['data']['selesai'] : result['data']);
      final selesaiServer = JsonUtils.asBool(rawSelesai) ?? !langkah.selesai;

      if (mounted) {
        setState(
          () => _sop = _sop.withLangkahUpdated(langkah.id, selesaiServer),
        );

        // ✅ Tampilkan snackbar feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              selesaiServer
                  ? '✅ Langkah "${langkah.judulLangkah}" selesai!'
                  : '↩️ Langkah "${langkah.judulLangkah}" dibatalkan',
            ),
            backgroundColor:
                selesaiServer
                    ? AppConstants.successGreen
                    : AppConstants.warningOrange,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sop = sebelumnya);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal menyimpan progress: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingIds.remove(langkah.id));
    }
  }

  void _backWithResult() {
    Navigator.pop(context, _sop);
  }

  Widget _buildStepTile(SopLangkah langkah) {
    final isLoading = _loadingIds.contains(langkah.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isMentor)
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: AppConstants.greenMain,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${langkah.urutan}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            SizedBox(
              width: 26,
              height: 26,
              child:
                  isLoading
                      ? const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppConstants.greenMain,
                        ),
                      )
                      : Checkbox(
                        value: langkah.selesai,
                        onChanged:
                            (_) => _toggleLangkah(langkah), // ✅ Auto-update
                        activeColor: AppConstants.greenMain,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: widget.isMentor ? null : () => _toggleLangkah(langkah),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${langkah.urutan}. ${langkah.judulLangkah}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color:
                          (!widget.isMentor && langkah.selesai)
                              ? AppConstants.greenDark
                              : AppConstants.textPrimary,
                      decoration:
                          (!widget.isMentor && langkah.selesai)
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                    ),
                  ),
                  if (langkah.deskripsi != null &&
                      langkah.deskripsi!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        langkah.deskripsi!,
                        style: const TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  if (langkah.hasilDiharapkan != null &&
                      langkah.hasilDiharapkan!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '🎯 Hasil diharapkan: ${langkah.hasilDiharapkan!}',
                        style: const TextStyle(
                          color: AppConstants.greenDark,
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _backWithResult();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppConstants.bgLight,
        appBar: CustomAppBar(
          // ✅ AppBar sesuai form aktivitas
          title: '${widget.komoditas.namaKomoditas} • ${_sop.namaTahapan}',
          showBack: true,
          onBack: _backWithResult,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingPage),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 14),
              Text(
                _sop.namaTahapan,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.greenDark,
                ),
              ),
              if (_sop.deskripsi.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _sop.deskripsi,
                  style: const TextStyle(color: AppConstants.textSecondary),
                ),
              ],
              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppConstants.greenMain.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                  border: Border.all(
                    color: AppConstants.greenMain.withOpacity(0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⏱️ Waktu Pelaksanaan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.greenDark,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      JsonUtils.estimasiHariText(_sop.estimasiHari),
                      style: const TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                      ),
                    ),

                    if (!widget.isMentor) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progress Tahapan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('${_sop.progressPersen}%'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _sop.progressPersen / 100,
                          color: AppConstants.greenMain,
                          backgroundColor: AppConstants.greenMain.withOpacity(
                            0.2,
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    Text(
                      '📋 Langkah-Langkah ${_sop.namaTahapan}:',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.greenDark,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_sop.langkah.isEmpty)
                      Text(
                        'Belum ada langkah untuk tahapan ini.',
                        style: TextStyle(color: AppConstants.textSecondary),
                      )
                    else
                      ..._sop.langkah.map(_buildStepTile),
                  ],
                ),
              ),
            ],
          ),
        ),
        // ✅ TAMBAHKAN BOTTOM NAV
        // bottomNavigationBar: const BottomNavWrapper(currentIndex: 4),
      ),
    );
  }
}
