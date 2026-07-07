import 'package:flutter/material.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
/// Tab Proposal di sisi Mentor.
/// Figma: ANTRIAN PROPOSAL → MENTOR-PROPOSAL-VIEW → MENTOR-ACC PROPOSAL 1/2
class MentorProposalScreen extends StatefulWidget {
  const MentorProposalScreen({super.key});

  @override
  State<MentorProposalScreen> createState() => _MentorProposalScreenState();
}

class _MentorProposalScreenState extends State<MentorProposalScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _api = ApiService();
  List<ProposalModel> _proposals = [];
  bool _loading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final raw = await _api.getProposal();
      setState(() {
        // Mentor hanya lihat proposal pending
        _proposals = raw
            .map((e) => ProposalModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'disetujui': return AppConstants.successGreen;
      case 'pending':   return AppConstants.greenMain;
      case 'revisi':    return AppConstants.warningOrange;
      case 'ditolak':   return AppConstants.errorRed;
      default:          return AppConstants.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Split: pending dulu, lainnya di bawah
    final pending = _proposals.where((p) => p.status == 'pending').toList();
    final lainnya = _proposals.where((p) => p.status != 'pending').toList();

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Antrian Proposal',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _proposals.isEmpty
                      ? _buildEmpty()
                      : ListView(
                          padding: const EdgeInsets.all(
                              AppConstants.paddingPage),
                          children: [
                            // Pending — perlu direview
                            if (pending.isNotEmpty) ...[
                              _sectionLabel(
                                  '${pending.length} Menunggu Review',
                                  AppConstants.warningOrange),
                              const SizedBox(height: 10),
                              ...pending.map(
                                  (p) => _buildProposalPill(p)),
                            ],
                            // Sudah direview
                            if (lainnya.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _sectionLabel(
                                  'Sudah Direview (${lainnya.length})',
                                  AppConstants.textSecondary),
                              const SizedBox(height: 10),
                              ...lainnya.map(
                                  (p) => _buildProposalPill(p)),
                            ],
                            const SizedBox(height: 40),
                          ],
                        ),
                )
    );
  }

  // ── Pill card sesuai Figma ANTRIAN PROPOSAL ───────────────────────────────
  // Green rounded card: [Nama Siswa bold + kelompok] | [Judul proposal truncated]
  Widget _buildProposalPill(ProposalModel p) {
    final color = _statusColor(p.status);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MentorProposalDetailScreen(proposal: p),
        ),
      ).then((_) => _load()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
            horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius:
              BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: Row(
          children: [
            // Kiri: nama siswa + kelompok
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.namaPenyusun,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                  if (p.namaKelompok != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      p.namaKelompok!,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 4),
                  _statusBadge(p.status),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Kanan: judul proposal
            Expanded(
              flex: 4,
              child: Text(
                p.judul.isEmpty ? '(Tanpa judul)' : p.judul,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right,
                color: Colors.white70, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    String label;
    switch (status) {
      case 'pending':   label = '⏳ Menunggu'; break;
      case 'disetujui': label = '✓ Disetujui'; break;
      case 'revisi':    label = '⚠ Revisi'; break;
      case 'ditolak':   label = '✕ Ditolak'; break;
      default:          label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _sectionLabel(String text, Color color) => Row(children: [
        Container(
            width: 4, height: 16,
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: color)),
      ]);

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined,
                size: 64, color: AppConstants.greenPale),
            const SizedBox(height: 12),
            const Text('Belum ada proposal yang masuk.',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary)),
            const SizedBox(height: 6),
            const Text('Proposal dari siswa akan muncul di sini.',
                style: TextStyle(
                    color: AppConstants.textSecondary, fontSize: 13)),
          ],
        ),
      );

  Widget _buildError() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 56, color: AppConstants.errorRed),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center,
                style: const TextStyle(color: AppConstants.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _load,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain),
              child: const Text('Coba Lagi',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
}

// ============================================================================
// DETAIL + PENILAIAN PROPOSAL MENTOR
// Figma: MENTOR-PROPOSAL-VIEW → MENTOR-ACC PROPOSAL 1/2
// ============================================================================
class MentorProposalDetailScreen extends StatefulWidget {
  final ProposalModel proposal;
  const MentorProposalDetailScreen({super.key, required this.proposal});

  @override
  State<MentorProposalDetailScreen> createState() =>
      _MentorProposalDetailScreenState();
}

class _MentorProposalDetailScreenState
    extends State<MentorProposalDetailScreen> {
  final ApiService _api = ApiService();

  ProposalModel? _proposal;
  List<dynamic> _rabItems = [];
  Map<String, dynamic>? _kalkulasi;
  bool _loading = true;
  bool _showSuccess = false;

  // Accordion state (Figma: semua BAB bisa dibuka tutup)
  final List<bool> _expanded = [false, false, false, false, false];

  @override
  void initState() {
    super.initState();
    _proposal = widget.proposal;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getProposalById(widget.proposal.id);
      final data = res.containsKey('data') && res['data'] is Map
          ? res['data'] as Map<String, dynamic>
          : res;
      setState(() {
        _proposal = ProposalModel.fromJson(data);
        _rabItems = (res['rab'] ?? data['rab'] ?? []) as List;
        _kalkulasi = res['kalkulasi'] as Map<String, dynamic>?;
      });
    } catch (_) {
      // gunakan data awal kalau gagal
    }
    if (mounted) setState(() => _loading = false);
  }

  // ── Bottom sheet penilaian (Figma: MENTOR-ACC PROPOSAL 1) ────────────────
  void _showPenilaian() {
    final nilaiCtrl = TextEditingController();
    final komentarCtrl = TextEditingController(
      text: _proposal?.catatanMentor ?? '',
    );
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 0, right: 0, top: 0,
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header hijau
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: const BoxDecoration(
                  color: AppConstants.greenMain,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Penilaian Proposal',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                      'Berilah nilai dan komentar terhadap proposal siswa!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 16),

                    // Field Nilai
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nilai',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          const Text(
                            '*jika proposal belum sesuai kriteria, beri tanda ()',
                            style: TextStyle(
                                color: Colors.white60, fontSize: 10),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: nilaiCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 16),
                            decoration: InputDecoration(
                              hintText: 'Isi nilai 0-100',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Komentar',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: komentarCtrl,
                            maxLines: 4,
                            textCapitalization:
                                TextCapitalization.sentences,
                            style: const TextStyle(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Isi disini...',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pertanyaan + tombol Tolak/Setuju
                    const Text(
                      'Apakah proposal tersebut disetujui?',
                      style: TextStyle(
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                          fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: sending
                              ? null
                              : () => _submitReview(
                                    ctx: ctx,
                                    setModal: setModal,
                                    status: 'ditolak',
                                    catatan: komentarCtrl.text,
                                    sendingRef: (v) =>
                                        setModal(() => sending = v),
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    AppConstants.radiusBtn)),
                          ),
                          child: const Text('Tolak',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: sending
                              ? null
                              : () => _submitReview(
                                    ctx: ctx,
                                    setModal: setModal,
                                    status: 'disetujui',
                                    catatan: komentarCtrl.text,
                                    sendingRef: (v) =>
                                        setModal(() => sending = v),
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4B91),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    AppConstants.radiusBtn)),
                          ),
                          child: sending
                              ? const SizedBox(
                                  width: 18, height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white))
                              : const Text('Setuju',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _submitReview({
    required BuildContext ctx,
    required StateSetter setModal,
    required String status,
    required String catatan,
    required void Function(bool) sendingRef,
  }) async {
    sendingRef(true);
    try {
      await _api.reviewProposal(
        widget.proposal.id,
        status,
        catatan.trim().isEmpty ? null : catatan.trim(),
      );
      if (ctx.mounted) Navigator.pop(ctx);
      // Figma: tampilkan overlay sukses
      setState(() => _showSuccess = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _showSuccess = false);
        await _loadDetail();
      }
    } catch (e) {
      sendingRef(false);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final p = _proposal ?? widget.proposal;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Proposal',
        showBack: true,
        actions: [
          if (p.status == 'pending')
            TextButton(
              onPressed: _showPenilaian,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
              ),
              child: const Text('Nilai',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.paddingPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header — Figma: "Periksa dan Beri Penilaian"
                      const Text(
                        'Periksa dan Beri Penilaian',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Periksa secara seksama proposal budidaya setelah itu beri penilaian dan komentar!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppConstants.textSecondary,
                            fontSize: 13),
                      ),
                      const SizedBox(height: 20),

                      // Status proposal
                      if (p.status != 'pending') _buildStatusBanner(p),
                      if (p.status != 'pending') const SizedBox(height: 14),

                      // Judul proposal — Figma: uppercase bold
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 0),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                                color: AppConstants.borderColor),
                          ),
                        ),
                        child: Text(
                          p.judul.toUpperCase(),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppConstants.textPrimary),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Accordion BABs — Figma: tiap BAB bisa dibuka
                      _accordion(0, 'BAB I PENDAHULUAN',
                          _buildPendahuluan(p)),
                      _accordion(1, 'BAB II MAKSUD & TUJUAN',
                          _buildSingleText(p.maksudTujuan)),
                      _accordion(2, 'BAB III WAKTU & TEMPAT',
                          _buildSingleText(p.waktuTempat)),
                      _accordion(3, 'BAB IV RENCANA PENELITIAN',
                          _buildRencana(p)),
                      _accordion(4, 'BAB V ANALISIS USAHA',
                          _buildAnalisis(p)),

                      // RAB & Kalkulasi
                      if (_rabItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildRabSection(),
                      ],
                      if (_kalkulasi != null) ...[
                        const SizedBox(height: 10),
                        _buildKalkulasiSection(),
                      ],

                      const SizedBox(height: 24),

                      // Tombol Nilai & Komentar
                      if (p.status == 'pending')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showPenilaian,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.greenMain,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      AppConstants.radiusBtn)),
                            ),
                            icon: const Icon(Icons.rate_review_outlined),
                            label: const Text('Nilai & Komentar',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ),
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),

          // Figma: overlay sukses setelah submit
          if (_showSuccess) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _accordion(int index, String title, Widget content) {
    final isOpen = _expanded[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isOpen
                ? AppConstants.greenMain
                : AppConstants.borderColor,
            width: isOpen ? 2 : 1,
          ),
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(
                () => _expanded[index] = !_expanded[index]),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: 14, horizontal: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isOpen
                              ? AppConstants.greenMain
                              : AppConstants.textPrimary),
                    ),
                  ),
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: AppConstants.greenMain,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: Colors.white, size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isOpen)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: content,
            ),
        ],
      ),
    );
  }

  Widget _buildPendahuluan(ProposalModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Luas Lahan', '${p.luasLahan} m²'),
          _infoRow('Populasi', '${p.jumlahPopulasi} tanaman'),
          const SizedBox(height: 8),
          const Text('Latar Belakang',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Text(p.latarBelakang,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppConstants.textPrimary,
                  height: 1.5)),
        ],
      );

  Widget _buildSingleText(String text) => Text(text,
      style: const TextStyle(
          fontSize: 13,
          color: AppConstants.textPrimary,
          height: 1.5));

  Widget _buildRencana(ProposalModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Tanaman', p.namaTanaman),
          if (p.jarakTanam != null) _infoRow('Jarak Tanam', p.jarakTanam!),
          if (p.masaPeriodeTanam != null)
            _infoRow('Masa Tanam', p.masaPeriodeTanam!),
          const SizedBox(height: 8),
          const Text('Rencana Kegiatan',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Text(p.rencanaPenelitian,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppConstants.textPrimary,
                  height: 1.5)),
        ],
      );

  Widget _buildAnalisis(ProposalModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Total Panen', '${p.totalPanenKg} kg'),
          _infoRow('Harga Satuan', _rp(p.hargaSatuan)),
          if (p.perkiraanPanenPerPohon != null)
            _infoRow('Panen/Pohon', '${p.perkiraanPanenPerPohon} kg'),
          if (p.kesimpulanAnalisis != null &&
              p.kesimpulanAnalisis!.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Kesimpulan',
                style: TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            Text(p.kesimpulanAnalisis!,
                style: const TextStyle(
                    fontSize: 13, color: AppConstants.textPrimary)),
          ],
        ],
      );

  Widget _buildRabSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RAB — Rencana Anggaran',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          ..._rabItems.map((item) {
            final i = item as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(i['nama_item']?.toString() ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      Text(
                        '${i['volume']} ${i['satuan']} × ${_rp(i['harga'])}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(_rp(i['total']),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
              ]),
            );
          }),
        ],
      );

  Widget _buildKalkulasiSection() {
    final k = _kalkulasi!;
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        color: AppConstants.greenDark,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kalkulasi Usaha',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          const Divider(color: Colors.white24, height: 16),
          _rowWhite('Total Biaya', _rp(k['total_biaya'])),
          _rowWhite('Pendapatan', _rp(k['pendapatan'])),
          _rowWhite('Laba', _rp(k['laba'])),
          _rowWhite('B/C Ratio', '${k['bc_ratio']}'),
          _rowWhite('BEP Harga', _rp(k['bep_harga'])),
          _rowWhite('BEP Unit', '${k['bep_unit']} kg'),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(ProposalModel p) {
    Color color;
    String label;
    switch (p.status) {
      case 'disetujui':
        color = AppConstants.successGreen;
        label = '✓ Proposal Disetujui';
        break;
      case 'revisi':
        color = AppConstants.warningOrange;
        label = '⚠ Meminta Revisi';
        break;
      case 'ditolak':
        color = AppConstants.errorRed;
        label = '✕ Proposal Ditolak';
        break;
      default:
        return const SizedBox();
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          if (p.catatanMentor != null &&
              p.catatanMentor!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Catatan: ${p.catatanMentor}',
                style: const TextStyle(fontSize: 12)),
          ],
        ],
      ),
    );
  }

  // Figma: overlay sukses — white card + checkmark + teks
  Widget _buildSuccessOverlay() => Container(
        color: Colors.black.withOpacity(0.4),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(AppConstants.radiusCard),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppConstants.successGreen.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: AppConstants.successGreen, size: 40),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Data telah disimpan dan diperbarui!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppConstants.greenMain,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 12)),
          ),
          Text(': ',
              style: const TextStyle(
                  color: AppConstants.textSecondary)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimary)),
          ),
        ]),
      );

  Widget _rowWhite(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 13)),
          ),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ]),
      );

  String _rp(dynamic v) {
    final n = num.tryParse(v?.toString() ?? '0') ?? 0;
    return 'Rp ${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }
}