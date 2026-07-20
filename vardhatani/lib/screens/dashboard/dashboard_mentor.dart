import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/weather_service.dart';
import '../../utils/constants.dart';
import '../../utils/image_helper.dart';
import '../mentor/mentor_aktivitas_screen.dart';
import '../mentor/mentor_proposal_screen.dart';
import '../mentor/mentor_rab_screen.dart';
import '../../utils/image_helper.dart';

class DashboardMentorScreen extends StatefulWidget {
  const DashboardMentorScreen({super.key});

  @override
  State<DashboardMentorScreen> createState() =>
      _DashboardMentorScreenState();
}

class _DashboardMentorScreenState extends State<DashboardMentorScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final ApiService _api = ApiService();
  final WeatherService _weatherService = WeatherService();

  bool _isLoading = true;
  String _namaMentor = 'Mentor';

  // ── Stats proposal ──────────────────────────────────────────────────────
  int _proposalDitolak   = 0;
  int _proposalAntrian   = 0;
  int _proposalDisetujui = 0;

  // ── Stats aktivitas ─────────────────────────────────────────────────────
  int _aktivitasPending  = 0;
  int _aktivitasSelesai  = 0;

  // ── List data ───────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _antrianAktivitas = [];
  List<Map<String, dynamic>> _antrianProposal  = [];

  // ── Cuaca ───────────────────────────────────────────────────────────────
  String _cuacaLabel         = 'Memuat...';
  int    _suhu               = 0;
  WeatherKategori _cuacaKat  = WeatherKategori.berawan;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// ✅ Auto-reload ketika user kembali ke app dari background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDashboard();
    }
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadDashboard(), _loadCuaca()]);
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final json = await _api.getDashboardMentor();

      final mentorJson  = json['mentor'] as Map? ?? {};
      final ringkasan   = json['ringkasan'] as Map? ?? {};

      // ── Aktivitas: ambil dari ringkasan API ──────────────────────────────
      final aktivitasRaw =
          json['aktivitas_pending'] as List? ??
          json['aktivitas_hari_ini'] as List? ??
          [];

      // ── Antrian aktivitas: yang perlu diverifikasi ───────────────────────
      // ✅ FIX: field 'nama_siswa' & 'nama_kelompok' sudah ada dari
      // AktivitasController.formatAktivitas() yang sudah diperbaiki
      final antriAktivitas = aktivitasRaw
          .where((a) {
            final sv = (a as Map)['status_verifikasi'];
            return sv == 'pending' || sv == null;
          })
          .take(5)
          .map((a) => {
                'id':               (a as Map)['id'],
                'nama_kegiatan':    a['nama_kegiatan'] ?? '-',
                'nama_tahapan':     a['nama_tahapan'] ?? '-',
                'nama_siswa':       a['nama_siswa'] ?? 'Siswa',
                'nama_kelompok':    a['nama_kelompok'] ?? '-',
                'tanggal':          a['tanggal'] ?? '-',
                'catatan':          a['catatan'] ?? '',
                // ✅ FIX FOTO: gunakan ImageHelper untuk resolve URL
                'dokumentasi':      ImageHelper.resolveUrl(
                    a['dokumentasi']?.toString()),
                'status_verifikasi': a['status_verifikasi'] ?? 'pending',
              })
          .toList()
          .cast<Map<String, dynamic>>();

      // ── Antrian proposal: pending ────────────────────────────────────────
      final proposalRaw =
          json['antrian_proposal'] as List? ?? await _loadProposalPending();

      final antriProposal = proposalRaw
          .take(5)
          .map((p) {
            final m = p as Map;
            // ✅ FIX: ProposalController formatProposal() return 'nama_penyusun'
            // & 'nama_kelompok' di level atas, bukan nested 'pengguna'
            final namaSiswa = m['nama_penyusun']?.toString() ??
                m['nama_siswa']?.toString() ??
                m['pengguna']?['nama_depan']?.toString() ??
                'Siswa';
            final judul = m['judul']?.toString() ?? '-';
            return {
              'id':         m['id'],
              'nama_siswa': namaSiswa,
              'judul':      judul.length > 22
                  ? '${judul.substring(0, 22)}...'
                  : judul,
              'status':     m['status'] ?? 'pending',
            };
          })
          .toList()
          .cast<Map<String, dynamic>>();

      if (mounted) {
        setState(() {
          _namaMentor = mentorJson['nama'] ??
              mentorJson['nama_depan'] ??
              'Mentor';

          // Proposal stats
          _proposalDitolak   = (ringkasan['proposal_ditolak']   as num?)?.toInt() ?? 0;
          _proposalAntrian   = (ringkasan['proposal_pending']   as num?)?.toInt() ?? 0;
          _proposalDisetujui = (ringkasan['proposal_disetujui'] as num?)?.toInt() ?? 0;

          // Aktivitas stats
          _aktivitasPending = (ringkasan['aktivitas_pending'] as num?)?.toInt() ??
              antriAktivitas.length;
          _aktivitasSelesai = (ringkasan['aktivitas_selesai'] as num?)?.toInt() ?? 0;

          _antrianAktivitas = antriAktivitas;
          _antrianProposal  = antriProposal;
          _isLoading        = false;
        });
      }
    } catch (e) {
      debugPrint('Error load dashboard mentor: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List> _loadProposalPending() async {
    try {
      final raw = await _api.getProposal();
      return raw.where((p) {
        final status = (p as Map)['status'] ?? '';
        return status == 'pending';
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _loadCuaca() async {
    try {
      final hasil = await _weatherService.getCuacaSaatIni();
      if (mounted) {
        setState(() {
          _cuacaLabel = hasil.label;
          _suhu       = hasil.suhuCelsius;
          _cuacaKat   = hasil.kategori;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cuacaLabel = 'Cuaca tidak tersedia');
    }
  }

  // ── Navigate ke screen & reload setelah kembali ─────────────────────────

  Future<void> _goTo(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    // ✅ Reload dashboard setelah kembali dari screen manapun
    await _loadDashboard();
  }

  // ── Helpers UI ───────────────────────────────────────────────────────────

  String _sapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat Pagi';
    if (jam < 15) return 'Selamat Siang';
    if (jam < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  IconData _iconCuaca() {
    switch (_cuacaKat) {
      case WeatherKategori.cerah:   return Icons.wb_sunny;
      case WeatherKategori.hujan:   return Icons.water_drop;
      case WeatherKategori.berawan: return Icons.cloud;
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              // ✅ Pull-to-refresh manual
              onRefresh: _loadAll,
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
                              top: Radius.circular(24)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_sapaan()}, $_namaMentor',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textPrimary),
                              ),
                              const SizedBox(height: 20),

                              // Card ringkasan proposal
                              _buildCardProposal(),
                              const SizedBox(height: 20),

                              // Card ringkasan aktivitas
                              _buildCardAktivitas(),
                              const SizedBox(height: 24),

                              // Menu
                              _buildSectionTitle('Menu'),
                              const SizedBox(height: 12),
                              _buildMenuGrid(),
                              const SizedBox(height: 24),

                              // ✅ Antrian Aktivitas — perlu verifikasi
                              _buildSectionTitle(
                                'Antrian Aktivitas ($_aktivitasPending)',
                                actionLabel: 'Lihat Semua',
                                onAction: () => _goTo(
                                    const MentorAktivitasScreen()),
                              ),
                              const SizedBox(height: 12),
                              _buildAntrianAktivitas(),
                              const SizedBox(height: 24),

                              // ✅ Antrian Proposal
                              _buildSectionTitle(
                                'Antrian Proposal ($_proposalAntrian)',
                                actionLabel: 'Lihat Semua',
                                onAction: () => _goTo(
                                    const MentorProposalScreen()),
                              ),
                              const SizedBox(height: 12),
                              _buildAntrianProposal(),
                              const SizedBox(height: 32),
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

  // ── Header cuaca ─────────────────────────────────────────────────────────

  Widget _buildHeader() => Container(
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
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/profil'),
                      child: Row(children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white38,
                          child: Icon(Icons.person,
                              size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _namaMentor.toLowerCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 14),
                        ),
                      ]),
                    ),
                    Row(children: [
                      // ✅ Tombol refresh di header
                      IconButton(
                        icon: const Icon(Icons.refresh,
                            color: Colors.white),
                        onPressed: _loadAll,
                        tooltip: 'Refresh',
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings,
                            color: Colors.white),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/profil'),
                      ),
                    ]),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_cuacaLabel,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        Text('$_suhu°C',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                height: 1.0)),
                      ],
                    ),
                    const Spacer(),
                    Icon(_iconCuaca(),
                        color: Colors.white70, size: 72),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );

  // ── Card Proposal ─────────────────────────────────────────────────────────

  Widget _buildCardProposal() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppConstants.greenMain,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(children: [
          const Text('Ringkasan Proposal',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  fontSize: 16)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statBadge(_proposalDitolak, 'Ditolak',
                  AppConstants.errorRed),
              _statBadge(_proposalAntrian, 'Antrian',
                  AppConstants.blue),
              _statBadge(_proposalDisetujui, 'Disetujui',
                  AppConstants.successGreen),
            ],
          ),
        ]),
      );

  // ── Card Aktivitas ────────────────────────────────────────────────────────

  Widget _buildCardAktivitas() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppConstants.blue,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(children: [
          const Text('Ringkasan Aktivitas',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  fontSize: 16)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statBadge(_aktivitasPending, 'Perlu Verifikasi',
                  AppConstants.warningOrange),
              _statBadge(_aktivitasSelesai, 'Selesai',
                  AppConstants.successGreen),
            ],
          ),
        ]),
      );

  Widget _statBadge(int angka, String label, Color warna) => Column(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: warna,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text('$angka',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ],
      );

  // ── Menu grid ─────────────────────────────────────────────────────────────

  Widget _buildMenuGrid() {
    const menuBg = Color(0xFFF2F2F2);
    final menus = [
      _MenuItem('Aktivitas', 'assets/logo fitur/aktivitas.png',
          const MentorAktivitasScreen()),
      _MenuItem('Proposal', 'assets/logo fitur/proposal.png',
          const MentorProposalScreen()),
      _MenuItem('RAB', 'assets/logo fitur/rab.png',
          const MentorRabScreen()),
    ];

    return Row(
      children: menus.map((menu) {
        return Padding(
          padding: const EdgeInsets.only(right: 20),
          child: GestureDetector(
            onTap: () => _goTo(menu.screen),
            child: Column(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: menuBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    menu.assetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.folder_outlined,
                        color: AppConstants.textSecondary,
                        size: 28),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(menu.label,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w500)),
            ]),
          ),
        );
      }).toList(),
    );
  }

  // ── Antrian Aktivitas ─────────────────────────────────────────────────────

  Widget _buildAntrianAktivitas() {
    if (_antrianAktivitas.isEmpty) {
      return _emptyCard('Tidak ada aktivitas yang perlu diverifikasi 👍');
    }
    return Column(
      children: _antrianAktivitas.map((item) {
        final statusVerif = item['status_verifikasi'] ?? 'pending';
        return GestureDetector(
          onTap: () => _goTo(const MentorAktivitasScreen()),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(
              children: [
                // Header hijau — nama kelompok + siswa + status
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: const BoxDecoration(
                    color: AppConstants.greenMain,
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // ✅ Nama kelompok jelas terlihat
                              item['nama_kelompok'] ?? 'Kelompok',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                            Text(
                              // ✅ Nama siswa jelas terlihat
                              item['nama_siswa'] ?? 'Siswa',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusVerif == 'disetujui'
                              ? AppConstants.successGreen
                              : AppConstants.warningOrange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusVerif == 'disetujui'
                              ? 'DISETUJUI'
                              : 'PENDING',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body — detail aktivitas
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailRow('Kegiatan',
                          item['nama_kegiatan'] ?? '-'),
                      const SizedBox(height: 4),
                      _detailRow('Tahapan',
                          item['nama_tahapan'] ?? '-'),
                      if (item['tanggal'] != null &&
                          item['tanggal'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _detailRow('Tanggal',
                            item['tanggal'].toString()),
                      ],
                      if (item['catatan'] != null &&
                          item['catatan'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _detailRow('Catatan',
                            item['catatan'].toString()),
                      ],

                      // ✅ FIX FOTO: tampilkan foto dokumentasi dengan ImageHelper
                      if (item['dokumentasi'] != null) ...[
                        const SizedBox(height: 10),
                        ImageHelper.networkImage(
                          url: item['dokumentasi'].toString(),
                          height: 120,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Antrian Proposal ──────────────────────────────────────────────────────

  Widget _buildAntrianProposal() {
    if (_antrianProposal.isEmpty) {
      return _emptyCard('Tidak ada antrian proposal 👍');
    }
    return Column(
      children: _antrianProposal.map((item) {
        return GestureDetector(
          onTap: () => _goTo(const MentorProposalScreen()),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E0E0)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppConstants.greenMain.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description_outlined,
                    color: AppConstants.greenMain, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ Nama siswa penyusun
                    Text(
                      item['nama_siswa'] ?? 'Siswa',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimary),
                    ),
                    Text(
                      item['judul'] ?? '-',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppConstants.warningOrange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Pending',
                    style: TextStyle(
                        color: AppConstants.warningOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 10)),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right,
                  color: AppConstants.textSecondary, size: 18),
            ]),
          ),
        );
      }).toList(),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  Widget _buildSectionTitle(
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(actionLabel,
                  style: const TextStyle(
                      color: AppConstants.greenMain,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
            ),
        ]),
        const SizedBox(height: 4),
        Container(width: 36, height: 3, color: AppConstants.greenMain),
      ]);

  Widget _detailRow(String label, String value) => Text(
        '$label: $value',
        style: const TextStyle(
            fontSize: 13, color: AppConstants.textPrimary),
      );

  Widget _emptyCard(String pesan) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppConstants.textSecondary)),
        ),
      );
}

class _MenuItem {
  final String label;
  final String assetPath;
  final Widget screen;
  const _MenuItem(this.label, this.assetPath, this.screen);
}