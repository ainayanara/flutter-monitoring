import 'package:flutter/material.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class MentorRabDetailScreen extends StatefulWidget {
  final ProposalModel proposal;
  const MentorRabDetailScreen({super.key, required this.proposal});

  @override
  State<MentorRabDetailScreen> createState() => _MentorRabDetailScreenState();
}

class _MentorRabDetailScreenState extends State<MentorRabDetailScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _rabItems = [];
  double _totalRab = 0;
  bool _loading = true;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadRab();
  }

  Future<void> _loadRab() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getRabDetail(widget.proposal.id);
      setState(() {
        _rabItems = res['data'] as List<dynamic>? ?? [];
        _totalRab = _rabItems.fold(0.0, (sum, item) {
          return sum +
              (num.tryParse(
                      (item as Map)['total']?.toString() ?? '0') ??
                  0)
                  .toDouble();
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal memuat RAB: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  // ── BOTTOM SHEET PENILAIAN RAB ──────────────────────────────────────────
  void _showPenilaian() {
    final komentarCtrl = TextEditingController(
      text: widget.proposal.catatanRabMentor ?? '',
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
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header Hijau ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: const BoxDecoration(
                  color: AppConstants.greenMain,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Penilaian RAB',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Berilah nilai dan komentar terhadap anggaran siswa!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 16),

                    // ── Field Nilai ──────────────────────────────────────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nilai',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            '*jika anggaran belum sesuai kriteria, beri tanda ()',
                            style: TextStyle(color: Colors.white60, fontSize: 10),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 16, color: Colors.black),
                            decoration: InputDecoration(
                              hintText: '85',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppConstants.greenMain,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // ── Komentar ──────────────────────────────────
                          const Text(
                            'Komentar',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: komentarCtrl,
                            maxLines: 4,
                            style: const TextStyle(fontSize: 14, color: Colors.black),
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'Isi disini...',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppConstants.greenMain,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Tombol Tolak / Setuju ──────────────────────────
                    const Text(
                      'Apakah anggaran tersebut disetujui?',
                      style: TextStyle(
                        color: Colors.white,
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.errorRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusBtn,
                                ),
                              ),
                            ),
                            onPressed: sending
                                ? null
                                : () => _submitRabReview(
                                      ctx: ctx,
                                      setModal: setModal,
                                      statusRab: 'revisi',
                                      catatan: komentarCtrl.text,
                                      onSending: (v) => setModal(() => sending = v),
                                    ),
                            child: const Text(
                              'Tolak',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusBtn,
                                ),
                              ),
                            ),
                            onPressed: sending
                                ? null
                                : () => _submitRabReview(
                                      ctx: ctx,
                                      setModal: setModal,
                                      statusRab: 'disetujui',
                                      catatan: komentarCtrl.text,
                                      onSending: (v) => setModal(() => sending = v),
                                    ),
                            child: sending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Setuju',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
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

  Future<void> _submitRabReview({
    required BuildContext ctx,
    required StateSetter setModal,
    required String statusRab,
    required String catatan,
    required void Function(bool) onSending,
  }) async {
    onSending(true);
    try {
      await _api.reviewRab(
        widget.proposal.id,
        statusRab: statusRab,
        catatanRabMentor: catatan.trim().isEmpty ? null : catatan.trim(),
      );
      if (ctx.mounted) Navigator.pop(ctx);
      setState(() => _showSuccess = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _showSuccess = false);
        await _loadRab();
      }
    } catch (e) {
      onSending(false);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'RAB',
        showBack: true,
      ),
      body: Stack(
        children: [
          _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.paddingPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ── HEADER ─────────────────────────────────────────
                      const Text(
                        'Periksa RAB apakah anggaran yang dibuat sudah sesuai dengan kebutuhan atau tidak.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── INFO PROPOSAL ──────────────────────────────────
                      _buildProposalInfo(),
                      const SizedBox(height: 16),

                      // ── STATUS BANNER ──────────────────────────────────
                      _buildRabStatusBanner(),
                      const SizedBox(height: 16),

                      // ── TABEL RAB ──────────────────────────────────────
                      _rabItems.isEmpty
                          ? _buildEmptyRab()
                          : _buildRabTable(),

                      const SizedBox(height: 32),

                      // ── TOMBOL NILAI ──────────────────────────────────
                      if (widget.proposal.statusRab == 'pending' ||
                          widget.proposal.statusRab == 'revisi')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.greenMain,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: _showPenilaian,
                          child: const Text(
                            'Nilai & Komentar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),

          // ── OVERLAY SUKSES ──────────────────────────────────────────────
          if (_showSuccess) _buildSuccessOverlay(),
        ],
      ),

    );
  }

  Widget _buildProposalInfo() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingCard),
        decoration: BoxDecoration(
          color: Colors.white,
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
              widget.proposal.judul,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.proposal.namaPenyusun,
              style: const TextStyle(
                color: AppConstants.textSecondary,
                fontSize: 13,
              ),
            ),
            if (widget.proposal.namaKelompok != null)
              Text(
                widget.proposal.namaKelompok!,
                style: const TextStyle(
                  color: AppConstants.textSecondary,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      );

  Widget _buildRabStatusBanner() {
    final status = widget.proposal.statusRab;
    Color color;
    String label;
    switch (status) {
      case 'disetujui':
        color = AppConstants.successGreen;
        label = '✅ RAB Disetujui';
        break;
      case 'revisi':
        color = AppConstants.warningOrange;
        label = '⚠️ RAB Perlu Revisi';
        break;
      case 'pending':
        color = AppConstants.warningOrange;
        label = '⏳ RAB Menunggu Review';
        break;
      default:
        return const SizedBox();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          if (widget.proposal.catatanRabMentor != null &&
              widget.proposal.catatanRabMentor!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Catatan: ${widget.proposal.catatanRabMentor}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  // ── TABEL RAB ──────────────────────────────────────────────────────────────
  Widget _buildRabTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            color: const Color(0xFFF0F0F0),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(1.8),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(1.4),
                3: FlexColumnWidth(1.2),
                4: FlexColumnWidth(1.6),
              },
              children: [
                TableRow(
                  children: [
                    _headerCell('Jenis\nBiaya'),
                    _headerCell('Nama\nItem'),
                    _headerCell('Satuan'),
                    _headerCell('Vol\nume'),
                    _headerCell('Harga'),
                  ],
                ),
              ],
            ),
          ),

          // Data rows
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.8),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(1.4),
              3: FlexColumnWidth(1.2),
              4: FlexColumnWidth(1.6),
            },
            border: TableBorder(
              horizontalInside: BorderSide(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
            children: _rabItems.map((item) {
              final i = item as Map<String, dynamic>;
              final jenisRaw = i['jenis_biaya']?.toString() ?? '';
              final jenisLabel = jenisRaw == 'tetap' ? 'Tetap' : 'Tidak\nTetap';
              return TableRow(
                children: [
                  _dataCell(jenisLabel),
                  _dataCell(i['nama_item']?.toString() ?? '-'),
                  _dataCell(i['satuan']?.toString() ?? '-'),
                  _dataCell(i['volume']?.toString() ?? '0'),
                  _dataCell(_formatAngka(i['harga'])),
                ],
              );
            }).toList(),
          ),

          // Total
          Container(
            color: const Color(0xFFF4F4F4),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'TOTAL BIAYA:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Rp ${_formatAngka(_totalRab)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.greenDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String text) => TableCell(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 10,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      );

  Widget _dataCell(String text) => TableCell(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 10,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      );

  Widget _buildEmptyRab() => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: const Center(
          child: Text(
            'Siswa belum mengisi RAB untuk proposal ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppConstants.textSecondary),
          ),
        ),
      );

  Widget _buildSuccessOverlay() => Container(
        color: Colors.black.withOpacity(0.4),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppConstants.successGreen.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppConstants.successGreen,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Data telah disimpan dan diperbarui!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppConstants.greenMain,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  String _formatAngka(dynamic v) {
    final n = num.tryParse(v?.toString() ?? '0') ?? 0;
    return n.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}