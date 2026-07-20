import 'package:flutter/material.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../rab/rab_list_screen.dart';
import '../../widgets/custom_app_bar.dart';
import 'proposal_form_screen.dart';

class ProposalDetailScreen extends StatefulWidget {
  final int proposalId;
  const ProposalDetailScreen({super.key, required this.proposalId});

  @override
  State<ProposalDetailScreen> createState() => _ProposalDetailScreenState();
}

class _ProposalDetailScreenState extends State<ProposalDetailScreen> {
  final ApiService _api = ApiService();
  ProposalModel? _proposal;
  List<dynamic> _rabItems = [];
  Map<String, dynamic>? _kalkulasi;
  bool _loading = true;
  String _role = 'siswa'; // ✅ PERTAHANKAN
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    _role = await _api.getRole() ?? 'siswa'; // ✅ DIPANGGIL
    try {
      final res = await _api.getProposalById(widget.proposalId);

      // Backend show() returns:
      // { status, data: { proposal: {...}, rab: [...], kalkulasi: {...} } }
      final outerData =
          res.containsKey('data') && res['data'] is Map
              ? res['data'] as Map<String, dynamic>
              : res;

      // Drill into the nested 'proposal' key if present
      final proposalData =
          outerData.containsKey('proposal') && outerData['proposal'] is Map
              ? outerData['proposal'] as Map<String, dynamic>
              : outerData;

      print('proposalData: $proposalData');
      _proposal = ProposalModel.fromJson(proposalData);
      _rabItems = (outerData['rab'] ?? []) as List;
      _kalkulasi = outerData['kalkulasi'] as Map<String, dynamic>?;
    } catch (e) {
      setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _kirimKeMentor() async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Kirim ke Mentor?'),
            content: const Text(
              'Setelah dikirim, proposal tidak bisa diedit lagi kecuali '
              'mentor meminta revisi. Lanjutkan?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Kirim',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
    if (ok != true) return;

    try {
      await _api.submitProposal(widget.proposalId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Proposal berhasil dikirim ke mentor!'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal kirim: $e')));
      }
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Color _statusColor(String s) {
    switch (s) {
      case 'disetujui':
        return AppConstants.successGreen;
      case 'pending':
        return AppConstants.warningOrange;
      case 'revisi':
        return AppConstants.blue;
      case 'ditolak':
        return AppConstants.errorRed;
      default:
        return AppConstants.textSecondary;
    }
  }

  String _formatRupiah(dynamic v) {
    final num = double.tryParse(v?.toString() ?? '0') ?? 0;
    return 'Rp ${num.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Detail Proposal', showBack: true),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? _buildError()
              : _proposal == null
              ? const Center(child: Text('Data tidak ditemukan'))
              : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(AppConstants.paddingPage),
                  children: [
                    _buildStatusBanner(),
                    const SizedBox(height: 14),
                    _buildIdentitas(),
                    const SizedBox(height: 10),
                    _buildBab(
                      'BAB I — Latar Belakang',
                      _proposal!.latarBelakang,
                    ),
                    const SizedBox(height: 10),
                    _buildBab(
                      'BAB II — Maksud dan Tujuan',
                      _proposal!.maksudTujuan,
                    ),
                    const SizedBox(height: 10),
                    _buildBab(
                      'BAB III — Waktu dan Tempat',
                      _proposal!.waktuTempat,
                    ),
                    const SizedBox(height: 10),
                    _buildBab(
                      'BAB IV — Rencana Penelitian',
                      _proposal!.rencanaPenelitian,
                    ),
                    const SizedBox(height: 10),
                    _buildAnalisis(),
                    if (_rabItems.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildRab(),
                    ],
                    if (_kalkulasi != null) ...[
                      const SizedBox(height: 10),
                      _buildKalkulasi(),
                    ],
                    const SizedBox(height: 20),

                    // ✅ TAMPILKAN BOTTOM BAR DI SINI (bukan di bottomNavigationBar)
                    _buildBottomBar(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
      // ❌ HAPUS bottomNavigationBar karena sudah ada di parent (ProposalListScreen)
      // bottomNavigationBar: BottomNavWrapper(currentIndex: 3),
    );
  }

  // ── Status banner ─────────────────────────────────────────────────────────

  Widget _buildStatusBanner() {
    final p = _proposal!;
    final color = _statusColor(p.status);

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(_statusIconData(p.status), color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.statusLabel,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (p.sudahDinilaiProposal)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Nilai: ${p.nilaiProposal!.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  _statusDesc(p.status),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppConstants.textSecondary,
                  ),
                ),
                if (p.catatanMentor != null && p.catatanMentor!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Catatan mentor: ${p.catatanMentor}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppConstants.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _statusIconData(String s) {
    switch (s) {
      case 'disetujui':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      case 'revisi':
        return Icons.edit_note_rounded;
      case 'ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.drafts_rounded;
    }
  }

  String _statusDesc(String s) {
    switch (s) {
      case 'draft':
        return 'Belum dikirim. Edit dan kirim ke mentor kapan saja.';
      case 'pending':
        return 'Menunggu mentor mereview proposalmu.';
      case 'disetujui':
        return 'Proposalmu telah disetujui mentor. Selamat!';
      case 'revisi':
        return 'Mentor meminta revisi. Edit dan kirim ulang.';
      case 'ditolak':
        return 'Proposal ditolak. Hubungi mentor untuk info lebih lanjut.';
      default:
        return '';
    }
  }

  // ── Card identitas ────────────────────────────────────────────────────────

  Widget _buildIdentitas() {
    final p = _proposal!;
    return _card(
      title: 'Informasi Proposal',
      child: Column(
        children: [
          _row('Judul', p.judul),
          _row('Penyusun', p.namaPenyusun),
          if (p.namaKelompok != null) _row('Kelompok', p.namaKelompok!),
          _row('Luas Lahan', '${p.luasLahan} m²'),
          _row('Jumlah Populasi', '${p.jumlahPopulasi} tanaman'),
          _row('Nama Tanaman', p.namaTanaman),
          if (p.jarakTanam != null) _row('Jarak Tanam', p.jarakTanam!),
          if (p.masaPeriodeTanam != null)
            _row('Masa Tanam', p.masaPeriodeTanam!),
        ],
      ),
    );
  }

  // ── Collapsible BAB ───────────────────────────────────────────────────────

  Widget _buildBab(String title, String content) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      backgroundColor: AppConstants.bgCard,
      collapsedBackgroundColor: AppConstants.bgCard,
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: AppConstants.greenMain,
        ),
      ),
      iconColor: AppConstants.greenMain,
      collapsedIconColor: AppConstants.greenMain,
      children: [
        Text(
          content,
          style: const TextStyle(
            color: AppConstants.textPrimary,
            height: 1.5,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ── Analisis usaha ────────────────────────────────────────────────────────

  Widget _buildAnalisis() {
    final p = _proposal!;
    return _card(
      title: 'BAB V — Analisis Usaha',
      child: Column(
        children: [
          _row('Total Panen', '${p.totalPanenKg} kg'),
          _row('Harga Satuan', _formatRupiah(p.hargaSatuan)),
          if (p.perkiraanPanenPerPohon != null)
            _row('Panen/Pohon', '${p.perkiraanPanenPerPohon} kg'),
          if (p.kesimpulanAnalisis != null && p.kesimpulanAnalisis!.isNotEmpty)
            _row('Kesimpulan', p.kesimpulanAnalisis!),
        ],
      ),
    );
  }

  // ── RAB ringkasan ─────────────────────────────────────────────────────────

  Widget _buildRab() {
    final p = _proposal!;
    return _card(
      title: 'RAB — Rencana Anggaran Biaya',
      child: Column(
        children: [
          if (p.sudahDinilaiRab) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppConstants.greenMain.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nilai RAB dari mentor',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.greenMain,
                      ),
                    ),
                  ),
                  Text(
                    p.nilaiRab!.toStringAsFixed(0),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppConstants.greenMain,
                    ),
                  ),
                ],
              ),
            ),
          ],
          ..._rabItems.map((item) {
            final i = item as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i['nama_item']?.toString() ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${i['volume']} ${i['satuan']} × '
                          '${_formatRupiah(i['harga'])}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _formatRupiah(i['total']),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Kalkulasi ─────────────────────────────────────────────────────────────

  Widget _buildKalkulasi() {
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
          const Text(
            'Kalkulasi Usaha',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.white24),
          const SizedBox(height: 6),
          _rowWhite('Total Biaya', _formatRupiah(k['total_biaya'])),
          _rowWhite('Total Pendapatan', _formatRupiah(k['pendapatan'])),
          _rowWhite('Laba', _formatRupiah(k['laba'])),
          _rowWhite('B/C Ratio', '${k['bc_ratio']}'),
          _rowWhite('BEP Harga', _formatRupiah(k['bep_harga'])),
          _rowWhite('BEP Unit', '${k['bep_unit']} kg'),
        ],
      ),
    );
  }

  // ── Bottom bar ────────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final p = _proposal!;
    final isMentor = _role == 'mentor';
    final canEdit = p.status == 'draft' || p.status == 'revisi';

    // Mentor tidak lihat tombol aksi
    if (isMentor) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Tombol Edit (draft / revisi) ──────────────────────────────
          if (canEdit) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  final updated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProposalFormScreen(existing: _proposal),
                    ),
                  );
                  if (updated == true) _load();
                },
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text(
                  'Edit Proposal',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // ── Kirim ke Mentor (hanya saat canSubmit) ────────────────────
          if (p.canSubmit) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _kirimKeMentor,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  'Kirim ke Mentor',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // ── Isi / Lihat RAB ───────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.greenMain,
                side: const BorderSide(color: AppConstants.greenMain),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => RabListScreen(idProposal: widget.proposalId),
                    ),
                  ).then((_) => _load()),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: const Text('Isi / Lihat RAB'),
            ),
          ),
        ],
      ),
    );
  }

  // ── Shared widgets ────────────────────────────────────────────────────────

  Widget _card({required String title, required Widget child}) => Container(
    padding: const EdgeInsets.all(AppConstants.paddingCard),
    decoration: BoxDecoration(
      color: AppConstants.bgCard,
      borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: AppConstants.greenMain,
          ),
        ),
        const Divider(height: 20),
        child,
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppConstants.textSecondary,
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: AppConstants.textSecondary)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppConstants.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _rowWhite(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );

  Widget _buildError() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 64, color: AppConstants.errorRed),
        const SizedBox(height: 12),
        Text(
          _error!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppConstants.textSecondary),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _load,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.greenMain,
          ),
          child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
