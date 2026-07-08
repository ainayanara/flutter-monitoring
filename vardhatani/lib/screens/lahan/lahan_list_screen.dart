import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/lahan.dart';
import '../../utils/constants.dart';
import 'lahan_detail_screen.dart';
import 'lahan_form_identitas.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class LahanListScreen extends StatefulWidget {
  const LahanListScreen({super.key});

  @override
  State<LahanListScreen> createState() => _LahanListScreenState();
}

class _LahanListScreenState extends State<LahanListScreen> {
  final ApiService _api = ApiService();
  List<LahanModel> _all = [];
  List<LahanModel> _filtered = [];
  String _filter = 'semua';
  String _role = 'siswa';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _role = await _api.getRole() ?? 'siswa';
    try {
      final raw = await _api.getLahan();
      _all =
          raw
              .map((e) => LahanModel.fromJson(e as Map<String, dynamic>))
              .toList();
      _applyFilter();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat lahan: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilter() {
    setState(() {
      _filtered =
          _filter == 'semua'
              ? _all
              : _all.where((l) => l.jenisLahan == _filter).toList();
    });
  }

  void _bukaForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LahanFormIdentitasScreen()),
    ).then((result) {
      if (result == true) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Lahan', showBack: true),
      body: Column(
        children: [
          const PageLabel(title: 'Lahan Budidaya'),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppConstants.paddingPage,
                            AppConstants.paddingPage,
                            AppConstants.paddingPage,
                            0,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(
                              AppConstants.paddingCard,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.greenMain,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusCard,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text(
                                  '📋 Catat Identitas Lahan',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Catat kondisi lahan sebelum memulai budidaya',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                if (_role == 'siswa')
                                  ElevatedButton.icon(
                                    onPressed: _bukaForm,
                                    icon: const Icon(Icons.add, size: 18),
                                    label: const Text('Tambah Lahan'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppConstants.greenMain,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppConstants.paddingPage,
                            12,
                            AppConstants.paddingPage,
                            0,
                          ),
                          child: Row(
                            children: [
                              _chip('semua', 'Semua'),
                              const SizedBox(width: 8),
                              _chip('kelompok', 'Kelompok'),
                              const SizedBox(width: 8),
                              _chip('individu', 'Individu'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child:
                              _filtered.isEmpty
                                  ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.agriculture,
                                          size: 64,
                                          color: AppConstants.greenPale,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _filter == 'semua'
                                              ? 'Belum ada data lahan'
                                              : 'Tidak ada lahan ${_filter == 'kelompok' ? 'kelompok' : 'individu'}',
                                          style: const TextStyle(
                                            color: AppConstants.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  : RefreshIndicator(
                                    onRefresh: _load,
                                    child: ListView.builder(
                                      padding: const EdgeInsets.fromLTRB(
                                        AppConstants.paddingPage,
                                        0,
                                        AppConstants.paddingPage,
                                        90,
                                      ),
                                      itemCount: _filtered.length,
                                      itemBuilder:
                                          (_, i) => _lahanCard(_filtered[i]),
                                    ),
                                  ),
                        ),
                      ],
                    ),
          ),
        ],
      ),
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _chip(String value, String label) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () {
        _filter = value;
        _applyFilter();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppConstants.greenMain : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppConstants.greenMain : AppConstants.borderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppConstants.textSecondary,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _lahanCard(LahanModel l) {
    final isKelompok = l.isKelompok;
    final headerColor =
        isKelompok ? AppConstants.greenMain : AppConstants.greenAccent;

    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LahanDetailScreen(lahan: l)),
          ).then((_) => _load()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusCard),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.landscape, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isKelompok ? 'LAHAN KELOMPOK' : 'LAHAN INDIVIDU',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l.tipeLahanLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              child: Column(
                children: [
                  _infoRow(Icons.eco_outlined, 'Komoditas', l.namaKomoditas),
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.straighten_outlined,
                    'Luas',
                    '${l.luas.toStringAsFixed(0)} m²',
                  ),
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.calendar_today_outlined,
                    'Tgl Mulai',
                    '${l.tanggalMulai.day} ${_bulan(l.tanggalMulai.month)} ${l.tanggalMulai.year}',
                  ),
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.timer_outlined,
                    'Umur Tanam',
                    '${l.umurTanam} hari',
                  ),
                  if (l.estimasiSelesai != null) ...[
                    const SizedBox(height: 5),
                    _infoRow(
                      Icons.flag_outlined,
                      'Est. Selesai',
                      l.estimasiSelesai!,
                    ),
                  ],
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.location_on_outlined,
                    'Koordinat',
                    '${l.latitude.toStringAsFixed(4)}, ${l.longitude.toStringAsFixed(4)}',
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF4F6F8),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppConstants.radiusCard),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat Detail',
                    style: TextStyle(
                      color: AppConstants.greenMain,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    color: AppConstants.greenMain,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, size: 13, color: AppConstants.textSecondary),
      const SizedBox(width: 6),
      Text(
        '$label: ',
        style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
      ),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  String _bulan(int m) {
    const b = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return b[m - 1];
  }
}
