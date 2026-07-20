import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../services/api_service.dart';
import '../../services/weather_service.dart';
import '../../models/dashboard.dart';
import '../../utils/image_helper.dart';

class DashboardSiswaScreen extends StatefulWidget {
  const DashboardSiswaScreen({super.key});

  @override
  State<DashboardSiswaScreen> createState() => _DashboardSiswaScreenState();
}

class _DashboardSiswaScreenState extends State<DashboardSiswaScreen> {
  final ApiService _apiService = ApiService();
  final WeatherService _weatherService = WeatherService();

  bool _isLoading = true;
  DashboardSiswaModel? _dashboard;

  String _cuacaLabel = 'Memuat...';
  int _suhu = 0;
  WeatherKategori _cuacaKategori = WeatherKategori.berawan;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _loadCuaca();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    try {
      final json = await _apiService.getDashboardSiswa();
      if (mounted) {
        setState(() {
          _dashboard = DashboardSiswaModel.fromJson(json);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error load dashboard: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCuaca() async {
    try {
      final hasil = await _weatherService.getCuacaSaatIni();
      if (mounted) {
        setState(() {
          _cuacaLabel = hasil.label;
          _suhu = hasil.suhuCelsius;
          _cuacaKategori = hasil.kategori;
        });
      }
    } catch (e) {
      debugPrint('Error load cuaca: $e');
      if (mounted) setState(() => _cuacaLabel = 'Cuaca tidak tersedia');
    }
  }

  Future<void> _konfirmasiLogout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Keluar'),
            content: const Text('Yakin ingin keluar dari akun ini?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Keluar'),
              ),
            ],
          ),
    );
    if (konfirmasi == true) {
      await _apiService.logout();
      if (mounted) Navigator.pushReplacementNamed(context, '/login');
    }
  }

  String _getSapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat Pagi';
    if (jam < 15) return 'Selamat Siang';
    if (jam < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  IconData _iconCuaca() {
    switch (_cuacaKategori) {
      case WeatherKategori.cerah:
        return Icons.wb_sunny;
      case WeatherKategori.hujan:
        return Icons.water_drop;
      case WeatherKategori.berawan:
        return Icons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: () async {
                  await _loadDashboard();
                  await _loadCuaca();
                },
                child: Column(
                  children: [
                    _buildHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_getSapaan()}, ${_dashboard?.user.namaDepan ?? 'User'}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _buildCardPerhatian(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('Menu'),
                                const SizedBox(height: 12),
                                _buildMenuGrid(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('Aktivitas'),
                                const SizedBox(height: 12),
                                _buildAktivitasHariIni(),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  // ── Header cuaca ─────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB8C9E8), Color(0xFFD4C5E2)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Tap avatar/nama → ke profil
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/profil'),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white38,
                          child: Icon(
                            Icons.person,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          (_dashboard?.user.namaDepan ?? 'user').toLowerCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: _konfirmasiLogout,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _cuacaLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$_suhu°C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.bold,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Icon(_iconCuaca(), color: Colors.white70, size: 72),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section title dengan garis hijau ─────────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Container(width: 36, height: 3, color: AppConstants.greenMain),
      ],
    );
  }

  // ── Card "Perhatian!" ─────────────────────────────────────────────────────────
  Widget _buildCardPerhatian() {
    final ringkasan = _dashboard?.ringkasanAktivitas;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.greenMain,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'Perhatian!',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatBadge(
                ringkasan?.terlewat ?? 0,
                'Terlewat',
                AppConstants.red,
              ),
              _buildStatBadge(
                ringkasan?.hariIni ?? 0,
                'Terjadwal',
                AppConstants.yellow,
              ),
              _buildStatBadge(
                ringkasan?.mendatang ?? 0,
                'Mendatang',
                AppConstants.blue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(int angka, String label, Color warna) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              '$angka',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ── Grid Menu 7 item ─────────────────────────────────────────────────────────
  // Background semua card: #F2F2F2 (abu muda selaras Figma)
  // Logo: Image.asset TANPA parameter color agar warna asli logo tampil
  Widget _buildMenuGrid() {
    const menuBg = Color(0xFFF2F2F2);

    final menus = [
      _MenuItem('Aktivitas', 'assets/logo fitur/aktivitas.png', '/aktivitas'),
      _MenuItem('Kalender', 'assets/logo fitur/Calendar.png', '/kalender'),
      _MenuItem('Kelompok', 'assets/logo fitur/kelompok.png', '/kelompok'),
      _MenuItem('Lahan', 'assets/logo fitur/lahan.png', '/lahan'),
      _MenuItem('SOP', 'assets/logo fitur/sop.png', '/sop'),
      _MenuItem('Proposal', 'assets/logo fitur/proposal.png', '/proposal'),
      _MenuItem('RAB', 'assets/logo fitur/rab.png', '/rab'),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 18,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      padding: EdgeInsets.all(0),
      children:
          menus.map((menu) {
            return GestureDetector(
              onTap: () => Navigator.pushNamed(context, menu.route),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      // F2F2F2 sesuai Figma — sama untuk semua item
                      color: menuBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        menu.assetPath,
                        // TIDAK pakai color: agar logo tampil dengan warna aslinya
                        fit: BoxFit.contain,
                        errorBuilder:
                            (_, __, ___) => const Icon(
                              Icons.folder_outlined,
                              color: AppConstants.textSecondary,
                              size: 28,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    menu.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  // ── Card Aktivitas Hari Ini ───────────────────────────────────────────────────
  Widget _buildAktivitasHariIni() {
    final items = _dashboard?.aktivitasHariIni ?? [];
    final namaKelompok = _dashboard?.kelompok?.namaKelompok ?? '-';
    final namaKomoditas =
        (_dashboard?.lahan.isNotEmpty ?? false)
            ? _dashboard!.lahan.first.komoditas.toUpperCase()
            : 'KOMODITAS';

    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8D5A3)),
        ),
        child: const Center(child: Text('Belum ada aktivitas hari ini')),
      );
    }

    return Column(
      children:
          items.map((item) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppConstants.greenMain,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            namaKomoditas,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          namaKelompok,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    height: 130,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: Colors.white38,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('Kegiatan', item.namaKegiatan),
                        const SizedBox(height: 6),
                        _buildDetailRow('Tahapan', item.namaTahapan),
                        const SizedBox(height: 6),
                        _buildDetailRow('Lahan', item.tipeLahan),
                        const SizedBox(height: 6),
                        _buildDetailRow('Status', item.status, muted: true),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool muted = false}) {
    return Text(
      '$label: $value',
      style: TextStyle(
        fontSize: 13,
        color: muted ? Colors.white70 : Colors.white,
      ),
    );
  }
}

class _MenuItem {
  final String label;
  final String assetPath;
  final String route;
  const _MenuItem(this.label, this.assetPath, this.route);
}
