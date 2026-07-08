import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import 'aktivitas_form_screen.dart';
import 'aktivitas_update_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';

class AktivitasScreen extends StatefulWidget {
  final bool showBack;
  const AktivitasScreen({super.key, required this.showBack});

  @override
  State<AktivitasScreen> createState() => _AktivitasScreenState();
}

class _AktivitasScreenState extends State<AktivitasScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  List<dynamic> _allItems = [];
  Map<String, int> _ringkasan = {
    'terlewat': 0,
    'terjadwal': 0,
    'hari_ini': 0,
    'selesai': 0,
  };
  String _selectedFilter = 'terlewat';

  @override
  void initState() {
    super.initState();
    _loadAktivitas();
  }

  Future<void> _loadAktivitas() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.getAktivitas();
      // API return: { status, data: [...], ringkasan: {...} }
      if (mounted) {
        setState(() {
          _allItems = result['data'] as List<dynamic>? ?? [];
          print(result['data']);
          final r = result['ringkasan'] as Map<String, dynamic>? ?? {};
          _ringkasan = {
            'terlewat': r['terlewat'] ?? 0,
            'terjadwal': r['terjadwal'] ?? 0,
            'hari_ini': r['hari_ini'] ?? 0,
            'selesai': r['selesai'] ?? 0,
          };
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error load aktivitas: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredItems {
    // Tab 'terjadwal' hanya menampilkan status 'terjadwal' (bukan hari_ini)
    // Tab 'mendatang' menampilkan status 'terjadwal' dan 'hari_ini' (aktivitas yang belum lewat)
    if (_selectedFilter == 'mendatang') {
      return _allItems
          .where((i) => i['status'] == 'terjadwal' || i['status'] == 'hari_ini')
          .toList();
    }
    return _allItems.where((i) => i['status'] == _selectedFilter).toList();
  }

  // ── Warna per kategori ───────────────────────────────────────────────────────
  Color _colorFor(String cat) {
    switch (cat) {
      case 'terlewat':
        return const Color(0xFFBD2130);
      case 'terjadwal':
        return const Color(0xFFEEB902);
      case 'mendatang':
        return const Color(0xFF1D4B91);
      default:
        return AppConstants.greenMain;
    }
  }

  String _labelFor(String cat) {
    switch (cat) {
      case 'terlewat':
        return 'Terlewat';
      case 'terjadwal':
        return 'Terjadwal';
      case 'mendatang':
        return 'Mendatang';
      default:
        return cat;
    }
  }

  int _countFor(String cat) {
    if (cat == 'mendatang') {
      // Mendatang = terjadwal + hari_ini (semua yang belum terlewat)
      return (_ringkasan['terjadwal'] ?? 0) + (_ringkasan['hari_ini'] ?? 0);
    }
    return _ringkasan[cat] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      // ── AppBar mirip Figma: putih, judul kiri ────────────────────────────────
      appBar: CustomAppBar(
        title: 'Aktivitas Budidaya',
        showBack: widget.showBack,
      ),
      body: Column(
        children: [
          const PageLabel(title: 'Aktivitas Budidaya'),
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                      onRefresh: _loadAktivitas,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 16),
                            _buildFilterCards(),
                            const SizedBox(height: 20),
                            _buildAktivitasList(),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  // ── Header: judul + tombol Tambah ───────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppConstants.greenMain,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catat Aktivitas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Sudah melakukan aktivitas apa saja hari ini? Catat supaya progres budidayamu tercatat dengan baik.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () async {
              final added = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const AktivitasFormScreen()),
              );
              if (added == true) _loadAktivitas();
            },
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Tambah'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppConstants.greenMain,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  // ── 3 card filter: Terlewat / Terjadwal / Mendatang ─────────────────────────
  Widget _buildFilterCards() {
    final cats = ['terlewat', 'terjadwal', 'mendatang'];
    return Row(
      children:
          cats.asMap().entries.map((e) {
            final i = e.key;
            final cat = e.value;
            return Expanded(
              child: Row(
                children: [
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _buildFilterCard(cat)),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildFilterCard(String cat) {
    final color = _colorFor(cat);
    final isSelected = _selectedFilter == cat;
    final count = _countFor(cat);

    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.10) : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _labelFor(cat),
              style: TextStyle(
                color: isSelected ? color : AppConstants.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$count kegiatan',
              style: TextStyle(
                color: isSelected ? color : AppConstants.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── List aktivitas sesuai filter aktif ──────────────────────────────────────
  Widget _buildAktivitasList() {
    final items = _filteredItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sub-header sesuai Figma (bold, underline warna filter)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: _colorFor(_selectedFilter),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _labelFor(_selectedFilter),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text(
                'Tidak ada aktivitas pada kategori ini.',
                style: TextStyle(color: AppConstants.textSecondary),
              ),
            ),
          )
        else
          ...items.map(
            (item) => _buildAktivitasRow(item as Map<String, dynamic>),
          ),

        // ── Card Aktivitas Hari Ini (hanya tampil di tab Mendatang) ─────
        if (_selectedFilter == 'mendatang' &&
            _allItems.any((i) => i['status'] == 'hari_ini')) ...[
          const SizedBox(height: 20),
          const Text(
            'Aktivitas Hari Ini',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ..._allItems
              .where((i) => i['status'] == 'hari_ini')
              .map((item) => _buildCardHariIni(item as Map<String, dynamic>)),
        ],
      ],
    );
  }

  Widget _buildCardHariIni(Map<String, dynamic> item) {
    final namaKegiatan = item['nama_kegiatan'] ?? item['jenis_kegiatan'] ?? '-';
    final namaKelompok = item['nama_kelompok'] ?? 'Individu';
    final namaKomoditas = item['nama_komoditas'] ?? '-';
    final catatan = item['catatan'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppConstants.greenMain,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  namaKomoditas.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  namaKelompok.toUpperCase(),
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            height: 120,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(
                Icons.image_outlined,
                size: 40,
                color: Colors.white38,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRowHariIni('Kegiatan', namaKegiatan),
                if (catatan.isNotEmpty) _detailRowHariIni('Catatan', catatan),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRowHariIni(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.white, fontSize: 13),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );

  // ── Baris aktivitas per item (checkbox + nama + tanggal) ────────────────────
  Widget _buildAktivitasRow(Map<String, dynamic> item) {
    final namaKegiatan = item['nama_kegiatan'] ?? item['jenis_kegiatan'] ?? '-';
    final tanggal = item['tanggal'] ?? '-';
    final status = item['status'] ?? '';

    return GestureDetector(
      onTap: () async {
        final updated = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => AktivitasUpdateScreen(item: item)),
        );
        if (updated == true) _loadAktivitas();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppConstants.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: _colorFor(_selectedFilter),
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Text(
                namaKegiatan,
                style: const TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              status == 'hari_ini' ? 'Hari Ini' : tanggal,
              style: const TextStyle(
                color: AppConstants.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              size: 16,
              color: AppConstants.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
