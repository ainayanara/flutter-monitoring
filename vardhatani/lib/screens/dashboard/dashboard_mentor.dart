import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/weather_service.dart';
import '../../utils/constants.dart';

class DashboardMentorScreen extends StatefulWidget {
  const DashboardMentorScreen({super.key});

  @override
  State<DashboardMentorScreen> createState() => _DashboardMentorScreenState();
}

class _DashboardMentorScreenState extends State<DashboardMentorScreen> {
  final ApiService _apiService = ApiService();
  final WeatherService _weatherService = WeatherService();

  bool _isLoading = true;
  String _namaMentor = 'Mentor';
  int _proposalDitolak = 0;
  int _proposalAntrian = 0;
  int _proposalDisetujui = 0;
  List<Map<String, dynamic>> _aktivitasSiswa = [];
  List<Map<String, dynamic>> _antrianProposal = [];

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
      final json = await _apiService.getDashboardMentor();
      final mentorJson = json['mentor'] as Map<String, dynamic>? ?? {};
      final ringkasan = json['ringkasan'] as Map<String, dynamic>? ?? {};
      final aktivitasRaw = json['aktivitas_hari_ini'] as List<dynamic>? ?? [];

      final aktivitas =
          aktivitasRaw.take(3).map((a) {
            final item = a as Map<String, dynamic>;
            return {
              'nama_kegiatan': item['nama_kegiatan'] ?? '-',
              'nama_tahapan': item['nama_tahapan'] ?? '-',
              'status': item['status'] ?? '-',
              'tanggal': item['tanggal'] ?? '-',
              'nama_kelompok': item['nama_kelompok'] ?? '-',
              'nama_siswa': item['nama_siswa'] ?? '',
              'tipe_lahan': item['tipe_lahan'] ?? '-',
              'catatan': item['catatan'] ?? '-',
              'status_verifikasi': item['status_verifikasi'] ?? '-',
            };
          }).toList();

      final antrian = await _loadAntrianProposal();

      if (mounted) {
        setState(() {
          _namaMentor =
              mentorJson['nama'] ?? mentorJson['nama_depan'] ?? 'Mentor';
          _proposalDitolak = ringkasan['proposal_ditolak'] ?? 0;
          _proposalAntrian = ringkasan['proposal_pending'] ?? 0;
          _proposalDisetujui = ringkasan['proposal_disetujui'] ?? 0;
          _aktivitasSiswa = aktivitas.cast<Map<String, dynamic>>();
          _antrianProposal = antrian;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error load dashboard mentor: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _loadAntrianProposal() async {
    try {
      final proposals = await _apiService.getProposal();
      return proposals
          .where((p) {
            final status = p['status'] ?? '';
            return status == 'pending' || status == 'revisi';
          })
          .take(3)
          .map((p) {
            final judul = p['judul'] ?? p['nama_proposal'] ?? 'Proposal';
            final namaSiswa =
                p['pengguna']?['nama_depan'] ?? p['nama_siswa'] ?? 'Siswa';
            return {
              'id': p['id'],
              'nama_siswa': namaSiswa,
              'judul':
                  judul.length > 20 ? '${judul.substring(0, 20)}...' : judul,
            };
          })
          .toList()
          .cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error load antrian proposal: $e');
      return [];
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

  String _getSapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat Pagi';
    if (jam < 15) return 'Selamat Siang';
    if (jam < 18) return 'Selamat Sore';
    return 'Selamat Malam';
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
                                  '${_getSapaan()}, $_namaMentor',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _buildCardProposal(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('Menu'),
                                const SizedBox(height: 12),
                                _buildMenuGrid(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('Aktivitas Selesai'),
                                const SizedBox(height: 12),
                                _buildAktivitasSiswa(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('Antrian Proposal'),
                                const SizedBox(height: 12),
                                _buildAntrianProposal(),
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
                          _namaMentor.toLowerCase(),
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
                    icon: const Icon(Icons.settings),
                    onPressed: () => Navigator.pushNamed(context, '/profil'),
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

  // ── Card "List Proposal" ──────────────────────────────────────────────────────
  Widget _buildCardProposal() {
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
            'List Proposal',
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
              _buildStatBadge(_proposalDitolak, 'Ditolak', AppConstants.red),
              _buildStatBadge(_proposalAntrian, 'Antrian', AppConstants.blue),
              _buildStatBadge(
                _proposalDisetujui,
                'Disetujui',
                const Color(0xFF2E7D32),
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

  // ── Grid Menu 4 item — background F2F2F2, logo asli tanpa color override ──────
  Widget _buildMenuGrid() {
    const menuBg = Color(0xFFF2F2F2);

    final menus = [
      _MenuItem(
        'Aktivitas',
        'assets/logo fitur/aktivitas.png',
        '/mentor/aktivitas',
      ),
      _MenuItem('Proposal', 'assets/logo fitur/proposal.png', '/proposal'),
      _MenuItem('RAB', 'assets/logo fitur/rab.png', '/rab'),
      _MenuItem('SOP', 'assets/logo fitur/sop.png', '/sop'),
    ];

    return Row(
      children:
          menus.map((menu) {
            return Padding(
              padding: const EdgeInsets.only(right: 20),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, menu.route),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        // F2F2F2 seragam sesuai Figma
                        color: menuBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset(
                          menu.assetPath,
                          // TIDAK pakai color: agar logo tampil warna aslinya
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
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  // ── Card Aktivitas Siswa ──────────────────────────────────────────────────────
  Widget _buildAktivitasSiswa() {
    if (_aktivitasSiswa.isEmpty) {
      return _buildEmptyCard('Belum ada aktivitas siswa hari ini');
    }
    return Column(
      children:
          _aktivitasSiswa.map((item) {
            final statusVerif =
                item['status_verifikasi'] ?? item['status'] ?? '-';
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: const BoxDecoration(
                      color: AppConstants.greenMain,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nama_kelompok'] ?? 'Kelompok',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            if ((item['nama_siswa'] ?? '')
                                .toString()
                                .isNotEmpty)
                              Text(
                                item['nama_siswa'].toString(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusVerifColor(statusVerif),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _statusVerifLabel(statusVerif),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow(
                          'Kegiatan',
                          item['nama_kegiatan'] ?? '-',
                        ),
                        const SizedBox(height: 4),
                        _buildDetailRow('Lahan', item['tipe_lahan'] ?? '-'),
                        const SizedBox(height: 4),
                        _buildDetailRow('Catatan', item['catatan'] ?? '-'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Text(
      '$label: $value',
      style: const TextStyle(fontSize: 13, color: AppConstants.textPrimary),
    );
  }

  String _statusVerifLabel(String status) {
    switch (status) {
      case 'disetujui':
        return 'DISETUJUI';
      case 'revisi':
        return 'REVISI';
      case 'selesai':
        return 'SELESAI';
      default:
        return 'PENDING';
    }
  }

  Color _statusVerifColor(String status) {
    switch (status) {
      case 'disetujui':
        return const Color(0xFF1565C0);
      case 'revisi':
        return AppConstants.yellow;
      case 'selesai':
        return const Color(0xFF2E7D32);
      default:
        return Colors.grey;
    }
  }

  // ── Antrian Proposal ─────────────────────────────────────────────────────────
  Widget _buildAntrianProposal() {
    if (_antrianProposal.isEmpty) {
      return _buildEmptyCard('Tidak ada antrian proposal');
    }
    return Column(
      children:
          _antrianProposal.map((item) {
            return GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/proposal'),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(8),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['nama_siswa'] ?? 'Siswa',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        item['judul'] ?? '-',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppConstants.textSecondary,
                        ),
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right,
                      color: AppConstants.textSecondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildEmptyCard(String pesan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          pesan,
          style: const TextStyle(color: AppConstants.textSecondary),
        ),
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
