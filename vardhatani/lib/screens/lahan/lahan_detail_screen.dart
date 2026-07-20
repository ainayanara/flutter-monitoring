import 'package:flutter/material.dart';
import '../../models/lahan.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';
import '../../utils/image_helper.dart';

class LahanDetailScreen extends StatefulWidget {
  final LahanModel lahan;
  const LahanDetailScreen({super.key, required this.lahan});

  @override
  State<LahanDetailScreen> createState() => _LahanDetailScreenState();
}

class _LahanDetailScreenState extends State<LahanDetailScreen> {
  final ApiService _api = ApiService();
  late LahanModel _lahan;
  String _role = 'siswa';

  @override
  void initState() {
    super.initState();
    _lahan = widget.lahan;
    _loadRole();
  }

  Future<void> _loadRole() async {
    final r = await _api.getRole();
    if (mounted) setState(() { _role = r ?? 'siswa'; });
  }

  Future<void> _hapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusCard)),
        title: const Text('Hapus Lahan'),
        content: const Text('Yakin ingin menghapus lahan ini? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus',
                style: TextStyle(color: AppConstants.errorRed)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _api.deleteLahan(_lahan.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('✅ Lahan berhasil dihapus'),
              backgroundColor: AppConstants.successGreen),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(
              content: Text('❌ Gagal hapus: $e'),
              backgroundColor: AppConstants.errorRed,
            ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _lahan;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Detail Lahan',
        showBack: true,
        actions: _role == 'siswa'
            ? [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (v) { if (v == 'hapus') _hapus(); },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'hapus',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              color: AppConstants.errorRed, size: 18),
                          SizedBox(width: 8),
                          Text('Hapus',
                              style: TextStyle(color: AppConstants.errorRed)),
                        ],
                      ),
                    ),
                  ],
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              decoration: BoxDecoration(
                color: l.isKelompok
                    ? AppConstants.greenMain
                    : AppConstants.greenAccent,
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.landscape,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.jenisLahanLabel,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          Text(l.tipeLahanLabel,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _statRow('Komoditas', l.namaKomoditas),
                  _statRow('Luas Lahan', '${l.luas.toStringAsFixed(0)} m²'),
                  _statRow('Umur Tanam', '${l.umurTanam} hari'),
                  if (l.estimasiSelesai != null)
                    _statRow('Est. Selesai', l.estimasiSelesai!),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _sectionCard(
              title: 'IDENTITAS LAHAN',
              children: [
                _row('Jenis', l.jenisLahanLabel),
                _row('Tipe', l.tipeLahanLabel),
                _row('Komoditas', l.namaKomoditas),
                _row('Tanggal Mulai',
                    '${l.tanggalMulai.day} ${_bulan(l.tanggalMulai.month)} ${l.tanggalMulai.year}'),
                _row('Luas', '${l.luas.toStringAsFixed(0)} m²'),
                _row('Umur Tanam', '${l.umurTanam} hari'),
                if (l.estimasiSelesai != null)
                  _row('Est. Selesai', l.estimasiSelesai!),
              ],
            ),
            const SizedBox(height: 12),

            _sectionCard(
              title: 'LOKASI',
              children: [
                _row('Koordinat',
                    '${l.latitude.toStringAsFixed(6)}, ${l.longitude.toStringAsFixed(6)}'),
              ],
            ),

            if (l.catatanAwal != null && l.catatanAwal!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _sectionCard(
                title: 'CATATAN AWAL',
                children: [
                  Text(l.catatanAwal!,
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppConstants.textPrimary,
                          height: 1.5)),
                ],
              ),
            ],

            if (l.dokumentasi != null && l.dokumentasi!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Dokumentasi',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppConstants.greenMain)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusCard),
                child: Image.network(
                  l.dokumentasi!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) =>
                      progress == null
                          ? child
                          : const SizedBox(
                              height: 200,
                              child:
                                  Center(child: CircularProgressIndicator())),
                  errorBuilder: (_, __, ___) => Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppConstants.bgCard,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusCard),
                      border: Border.all(color: AppConstants.borderColor),
                    ),
                    child: const Center(
                      child: Text('Dokumentasi tidak tersedia',
                          style: TextStyle(
                              color: AppConstants.textSecondary)),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _statRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Text('$label: ',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: AppConstants.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: AppConstants.greenMain,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppConstants.radiusCard)),
              ),
              child: Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      fontSize: 12)),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children),
            ),
          ],
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      color: AppConstants.textSecondary, fontSize: 13)),
            ),
            const Text(': ',
                style: TextStyle(color: AppConstants.textSecondary)),
            Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      );

  String _bulan(int m) {
    const b = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return b[m - 1];
  }
}