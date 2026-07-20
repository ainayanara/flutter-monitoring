import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';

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
        _rabItems  = (res['rab'] ?? data['rab'] ?? []) as List;
        _kalkulasi = res['kalkulasi'] as Map<String, dynamic>?;
      });
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  // ── Bottom sheet penilaian ─────────────────────────────────────────────────
  // Setuju → disetujui (nilai wajib)
  // Tolak  → revisi (catatan wajib — proposal dikembalikan ke siswa untuk direvisi)
  void _showPenilaian() {
    final nilaiCtrl = TextEditingController(
      text: _proposal?.nilaiProposal != null
          ? _proposal!.nilaiProposal!.toStringAsFixed(0)
          : '',
    );
    final komentarCtrl = TextEditingController(
        text: _proposal?.catatanMentor ?? '');
    String selected = 'disetujui';
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
        return SingleChildScrollView(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom),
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

                      // Pilih Setuju / Tolak
                      Row(children: [
                        Expanded(
                          child: _keputusanBtn(
                            label: 'Setuju',
                            icon: Icons.check_rounded,
                            value: 'disetujui',
                            selected: selected,
                            color: AppConstants.successGreen,
                            onTap: () => setModal(() => selected = 'disetujui'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _keputusanBtn(
                            // ✅ FIX: Tolak = revisi (dikembalikan ke siswa)
                            // bukan 'ditolak' (permanen)
                            label: 'Tolak / Revisi',
                            icon: Icons.refresh_rounded,
                            value: 'revisi',
                            selected: selected,
                            color: AppConstants.warningOrange,
                            onTap: () => setModal(() => selected = 'revisi'),
                          ),
                        ),
                      ]),

                      if (selected == 'revisi') ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(children: [
                            Icon(Icons.info_outline,
                                color: Colors.white70, size: 14),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Proposal akan dikembalikan ke siswa untuk direvisi dan dikumpulkan ulang.',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11),
                              ),
                            ),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Nilai — wajib untuk Setuju
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Text('Nilai (0–100)',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                            if (selected == 'disetujui')
                              const Text(' *wajib',
                                  style: TextStyle(
                                      color: Colors.white60, fontSize: 11)),
                          ]),
                          const SizedBox(height: 6),
                          TextField(
                            controller: nilaiCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            style: const TextStyle(fontSize: 16),
                            decoration: InputDecoration(
                              hintText: 'Contoh: 85',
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

                          // Komentar — wajib untuk Revisi
                          Row(children: [
                            const Text('Komentar',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                            if (selected == 'revisi')
                              const Text(' *wajib untuk revisi',
                                  style: TextStyle(
                                      color: Colors.white60, fontSize: 11)),
                          ]),
                          const SizedBox(height: 6),
                          TextField(
                            controller: komentarCtrl,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: selected == 'revisi'
                                  ? 'Tulis apa yang harus direvisi siswa...'
                                  : 'Komentar tambahan (opsional)',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Tombol submit
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selected == 'disetujui'
                                    ? const Color(0xFF1D4B91)
                                    : AppConstants.warningOrange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppConstants.radiusBtn)),
                              ),
                              onPressed: sending
                                  ? null
                                  : () => _submitReview(
                                        ctx: ctx,
                                        setModal: setModal,
                                        status: selected,
                                        catatan: komentarCtrl.text,
                                        nilaiText: nilaiCtrl.text,
                                        onSending: (v) =>
                                            setModal(() => sending = v),
                                      ),
                              child: sending
                                  ? const SizedBox(
                                      width: 18, height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white))
                                  : Text(
                                      selected == 'disetujui'
                                          ? '✅ Setujui Proposal'
                                          : '🔄 Kembalikan untuk Revisi',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    required String nilaiText,
    required void Function(bool) onSending,
  }) async {
    // Validasi nilai untuk setuju
    double? nilai;
    if (nilaiText.trim().isNotEmpty) {
      nilai = double.tryParse(nilaiText.trim());
      if (nilai == null || nilai < 0 || nilai > 100) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
          content: Text('Nilai harus angka antara 0-100'),
          backgroundColor: AppConstants.errorRed,
        ));
        return;
      }
    } else if (status == 'disetujui') {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
        content: Text('Isi nilai terlebih dahulu sebelum menyetujui'),
        backgroundColor: AppConstants.warningOrange,
      ));
      return;
    }

    // Validasi komentar untuk revisi
    if (status == 'revisi' && catatan.trim().isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
        content: Text('Tulis komentar revisi agar siswa tahu apa yang perlu diperbaiki'),
        backgroundColor: AppConstants.warningOrange,
      ));
      return;
    }

    onSending(true);
    try {
      await _api.reviewProposal(
        widget.proposal.id,
        status,
        catatan.trim().isEmpty ? null : catatan.trim(),
        nilai,
      );
      if (ctx.mounted) Navigator.pop(ctx);
      setState(() => _showSuccess = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _showSuccess = false);
        await _loadDetail();
      }
    } catch (e) {
      onSending(false);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: AppConstants.errorRed,
        ));
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final p = _proposal ?? widget.proposal;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Proposal',
        showBack: true,
        actions: [
          if (p.status == 'pending' || p.status == 'revisi')
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
              ),
              onPressed: _showPenilaian,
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
                      const Text(
                        'Periksa dan Beri Penilaian',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Periksa secara seksama proposal budidaya lalu beri penilaian dan komentar.',
                        style: TextStyle(
                            color: AppConstants.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 16),

                      // Banner status
                      if (p.status != 'pending') ...[
                        _buildStatusBanner(p),
                        const SizedBox(height: 14),
                      ],

                      // Info siswa
                      _buildInfoSiswa(p),
                      const SizedBox(height: 14),

                      // Judul
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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

                      // Accordion BABs — READ ONLY
                      _accordion(0, 'BAB I — PENDAHULUAN',
                          _buildPendahuluan(p)),
                      _accordion(1, 'BAB II — MAKSUD & TUJUAN',
                          _buildText(p.maksudTujuan)),
                      _accordion(2, 'BAB III — WAKTU & TEMPAT',
                          _buildText(p.waktuTempat)),
                      _accordion(3, 'BAB IV — RENCANA PENELITIAN',
                          _buildRencana(p)),
                      _accordion(4, 'BAB V — ANALISIS USAHA',
                          _buildAnalisis(p)),

                      if (_rabItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildRabSection(),
                      ],
                      if (_kalkulasi != null) ...[
                        const SizedBox(height: 10),
                        _buildKalkulasiSection(),
                      ],

                      const SizedBox(height: 24),

                      // Tombol nilai di bawah
                      if (p.status == 'pending' || p.status == 'revisi')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.greenMain,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      AppConstants.radiusBtn)),
                            ),
                            onPressed: _showPenilaian,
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

          // Overlay sukses
          if (_showSuccess) _buildSuccessOverlay(),
        ],
      ),
      bottomNavigationBar:
          const BottomNavWrapper(currentIndex: 1, isMentor: true),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────────────────

  Widget _buildInfoSiswa(ProposalModel p) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppConstants.greenMain.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppConstants.greenMain.withOpacity(0.2)),
        ),
        child: Row(children: [
          const Icon(Icons.person_outline,
              color: AppConstants.greenMain, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.namaPenyusun,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                if (p.namaKelompok != null)
                  Text('Kelompok: ${p.namaKelompok}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary)),
              ],
            ),
          ),
        ]),
      );

  Widget _buildStatusBanner(ProposalModel p) {
    Color color;
    String label;
    switch (p.status) {
      case 'disetujui':
        color = AppConstants.successGreen;
        label = '✅ Proposal Disetujui';
        break;
      case 'revisi':
        color = AppConstants.warningOrange;
        label = '🔄 Dikembalikan untuk Revisi';
        break;
      case 'ditolak':
        color = AppConstants.errorRed;
        label = '❌ Proposal Ditolak';
        break;
      default:
        return const SizedBox();
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
              // ✅ Nilai terlihat di sini (tampil ke siswa juga melalui API)
              if (p.nilaiProposal != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Nilai: ${p.nilaiProposal!.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
            ],
          ),
          if (p.catatanMentor != null &&
              p.catatanMentor!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Catatan: ${p.catatanMentor}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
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
            color: isOpen ? AppConstants.greenMain : AppConstants.borderColor,
            width: isOpen ? 2 : 1,
          ),
        ),
      ),
      child: Column(children: [
        GestureDetector(
          onTap: () =>
              setState(() => _expanded[index] = !_expanded[index]),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 14, horizontal: 2),
            child: Row(children: [
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isOpen
                            ? AppConstants.greenMain
                            : AppConstants.textPrimary)),
              ),
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                    color: AppConstants.greenMain,
                    borderRadius: BorderRadius.circular(6)),
                child: Icon(
                  isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: Colors.white, size: 20,
                ),
              ),
            ]),
          ),
        ),
        if (isOpen)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: content,
          ),
      ]),
    );
  }

  Widget _buildPendahuluan(ProposalModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('Luas Lahan', '${p.luasLahan} m²'),
          _row('Populasi', '${p.jumlahPopulasi} tanaman'),
          const SizedBox(height: 8),
          const Text('Latar Belakang',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Text(p.latarBelakang,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppConstants.textPrimary,
                  height: 1.5)),
        ],
      );

  Widget _buildText(String text) => Text(text,
      style: const TextStyle(
          fontSize: 13, color: AppConstants.textPrimary, height: 1.5));

  Widget _buildRencana(ProposalModel p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('Tanaman', p.namaTanaman),
          if (p.jarakTanam != null) _row('Jarak Tanam', p.jarakTanam!),
          if (p.masaPeriodeTanam != null)
            _row('Masa Tanam', p.masaPeriodeTanam!),
          const SizedBox(height: 8),
          const Text('Rencana Kegiatan',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
          _row('Total Panen', '${p.totalPanenKg} kg'),
          _row('Harga Satuan', _rp(p.hargaSatuan)),
          if (p.perkiraanPanenPerPohon != null)
            _row('Panen/Pohon', '${p.perkiraanPanenPerPohon} kg'),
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
          const Text('RAB — Rencana Anggaran Biaya',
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
          _rowW('Total Biaya', _rp(k['total_biaya'])),
          _rowW('Pendapatan', _rp(k['pendapatan'])),
          _rowW('Laba', _rp(k['laba'])),
          _rowW('B/C Ratio', '${k['bc_ratio']}'),
          _rowW('BEP Harga', _rp(k['bep_harga'])),
          _rowW('BEP Unit', '${k['bep_unit']} kg'),
        ],
      ),
    );
  }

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

  Widget _keputusanBtn({
    required String label,
    required IconData icon,
    required String value,
    required String selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    final active = selected == value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
          border:
              Border.all(color: active ? color : Colors.transparent, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : color, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: active ? Colors.white : color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: AppConstants.textSecondary, fontSize: 12)),
          ),
          const Text(': ',
              style: TextStyle(color: AppConstants.textSecondary)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimary)),
          ),
        ]),
      );

  Widget _rowW(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13))),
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