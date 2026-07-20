import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class MentorRabDetailScreen extends StatefulWidget {
  final ProposalModel proposal;
  const MentorRabDetailScreen({super.key, required this.proposal});

  @override
  State<MentorRabDetailScreen> createState() => _MentorRabDetailScreenState();
}

class _MentorRabDetailScreenState extends State<MentorRabDetailScreen> {
  final ApiService _api = ApiService();

  List<dynamic> _rabItems  = [];
  double _totalRab         = 0;
  Map<String, dynamic>? _kalkulasi;
  bool _loading            = true;
  bool _showSuccess        = false;

  @override
  void initState() {
    super.initState();
    _loadRab();
  }

  Future<void> _loadRab() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getRabDetail(widget.proposal.id);
      final items = res['data'] as List<dynamic>? ?? [];
      setState(() {
        _rabItems  = items;
        _kalkulasi = res['kalkulasi'] as Map<String, dynamic>?;
        _totalRab  = items.fold(0.0, (sum, item) =>
            sum + (num.tryParse(
                    (item as Map)['total']?.toString() ?? '0') ?? 0)
                .toDouble());
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal memuat RAB: $e'),
          backgroundColor: AppConstants.errorRed,
        ));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  // ── Bottom sheet penilaian RAB ────────────────────────────────────────────
  // Setuju → disetujui
  // Tolak  → revisi (dikembalikan ke siswa, catatan wajib)
  // Nilai  → ada jika kolom nilai_rab ada di backend
  void _showPenilaian() {
    // Cek apakah backend mendukung kolom nilai_rab
    final punya_nilai = widget.proposal.nilaiRab != null ||
        widget.proposal.nilaiRab == null; // selalu true — tampilkan field nilai
    final nilaiCtrl = TextEditingController(
      text: widget.proposal.nilaiRab != null
          ? widget.proposal.nilaiRab!.toStringAsFixed(0)
          : '',
    );
    final komentarCtrl = TextEditingController(
        text: widget.proposal.catatanRabMentor ?? '');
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
                      const Text('Penilaian RAB',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text(
                        'Berilah nilai dan komentar terhadap anggaran siswa!',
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
                            onTap: () =>
                                setModal(() => selected = 'disetujui'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _keputusanBtn(
                            label: 'Tolak / Revisi',
                            icon: Icons.refresh_rounded,
                            value: 'revisi',
                            selected: selected,
                            color: AppConstants.warningOrange,
                            onTap: () =>
                                setModal(() => selected = 'revisi'),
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
                                'RAB akan dikembalikan ke siswa untuk direvisi.',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11),
                              ),
                            ),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Nilai (opsional — jika backend ada kolom nilai_rab)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nilai (0–100, opsional)',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: nilaiCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: InputDecoration(
                              hintText: 'Kosongkan jika tidak perlu nilai',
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

                          // Komentar — wajib untuk revisi
                          Row(children: [
                            const Text('Komentar',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                            if (selected == 'revisi')
                              const Text(' *wajib untuk revisi',
                                  style: TextStyle(
                                      color: Colors.white60,
                                      fontSize: 11)),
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
                                        statusRab: selected,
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
                                          ? '✅ Setujui RAB'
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
    required String statusRab,
    required String catatan,
    required String nilaiText,
    required void Function(bool) onSending,
  }) async {
    // Validasi komentar untuk revisi
    if (statusRab == 'revisi' && catatan.trim().isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
        content: Text('Tulis komentar revisi agar siswa tahu apa yang perlu diperbaiki'),
        backgroundColor: AppConstants.warningOrange,
      ));
      return;
    }

    // Nilai opsional — validasi jika diisi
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
    }

    onSending(true);
    try {
      await _api.reviewRab(
        widget.proposal.id,
        statusRab: statusRab,
        catatanRabMentor:
            catatan.trim().isEmpty ? null : catatan.trim(),
        nilaiRab: nilai,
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
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: AppConstants.errorRed,
        ));
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final statusRab = widget.proposal.statusRab;
    final canReview = statusRab == 'pending' || statusRab == 'revisi';

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'RAB',
        showBack: true,
        actions: [
          if (canReview)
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
              : RefreshIndicator(
                  onRefresh: _loadRab,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppConstants.paddingPage),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Microcopy
                        const Text(
                          'Periksa RAB apakah anggaran yang dibuat sudah sesuai dengan kebutuhan atau tidak.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppConstants.textSecondary,
                              fontSize: 13),
                        ),
                        const SizedBox(height: 16),

                        // Info proposal + siswa
                        _buildInfoCard(),
                        const SizedBox(height: 12),

                        // Status RAB
                        _buildStatusBanner(),
                        const SizedBox(height: 16),

                        // Tabel RAB
                        _rabItems.isEmpty
                            ? _buildEmptyRab()
                            : _buildRabTable(),

                        // Kalkulasi
                        if (_kalkulasi != null) ...[
                          const SizedBox(height: 16),
                          _buildKalkulasi(),
                        ],

                        const SizedBox(height: 32),

                        // Tombol nilai di bawah
                        if (canReview)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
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
                              child: const Text('Nilai & Komentar',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                            ),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

          // Overlay sukses
          if (_showSuccess) _buildSuccessOverlay(),
        ],
      ),
      bottomNavigationBar:
          const BottomNavWrapper(currentIndex: 2, isMentor: true),
    );
  }

  Widget _buildInfoCard() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(children: [
          const Icon(Icons.person_outline,
              color: AppConstants.greenMain, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.proposal.namaPenyusun,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                if (widget.proposal.namaKelompok != null)
                  Text('Kelompok: ${widget.proposal.namaKelompok}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary)),
                Text(widget.proposal.judul,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ]),
      );

  Widget _buildStatusBanner() {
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
        label = '🔄 RAB Dikembalikan untuk Revisi';
        break;
      case 'pending':
        color = AppConstants.yellow;
        label = '⏳ RAB Menunggu Review';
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
                      fontSize: 13)),
              if (widget.proposal.nilaiRab != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    'Nilai: ${widget.proposal.nilaiRab!.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11),
                  ),
                ),
            ],
          ),
          if (widget.proposal.catatanRabMentor != null &&
              widget.proposal.catatanRabMentor!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Catatan: ${widget.proposal.catatanRabMentor}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRabTable() => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Header tabel
            Container(
              color: const Color(0xFFF0F0F0),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.8),
                  1: FlexColumnWidth(2.2),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.2),
                  4: FlexColumnWidth(1.8),
                },
                children: [
                  TableRow(children: [
                    _headerCell('Jenis\nBiaya'),
                    _headerCell('Nama\nItem'),
                    _headerCell('Satuan'),
                    _headerCell('Volume'),
                    _headerCell('Harga'),
                  ]),
                ],
              ),
            ),
            // Baris data
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.8),
                1: FlexColumnWidth(2.2),
                2: FlexColumnWidth(1.4),
                3: FlexColumnWidth(1.2),
                4: FlexColumnWidth(1.8),
              },
              border: TableBorder(
                horizontalInside: BorderSide(
                    color: Colors.grey.shade200, width: 1),
              ),
              children: _rabItems.map((item) {
                final i = item as Map<String, dynamic>;
                final jenis = i['jenis_biaya']?.toString() ?? '';
                return TableRow(children: [
                  _dataCell(jenis == 'tetap' ? 'Tetap' : 'Tidak\nTetap'),
                  _dataCell(i['nama_item']?.toString() ?? '-'),
                  _dataCell(i['satuan']?.toString() ?? '-'),
                  _dataCell(i['volume']?.toString() ?? '0'),
                  _dataCell(_fmt(i['harga'])),
                ]);
              }).toList(),
            ),
            // Total
            Container(
              color: const Color(0xFFF4F4F4),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL BIAYA:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    'Rp ${_fmt(_totalRab)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.greenDark),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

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
          const Text('Kalkulasi Usaha',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          const Divider(color: Colors.white24, height: 16),
          _rowW('Total Biaya', 'Rp ${_fmt(k['total_biaya'])}'),
          _rowW('Pendapatan', 'Rp ${_fmt(k['pendapatan'])}'),
          _rowW('Laba', 'Rp ${_fmt(k['laba'])}'),
          _rowW('B/C Ratio', '${k['bc_ratio']}'),
          _rowW('BEP Harga', 'Rp ${_fmt(k['bep_harga'])}'),
          _rowW('BEP Unit', '${k['bep_unit']} kg'),
        ],
      ),
    );
  }

  Widget _buildEmptyRab() => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: const Center(
          child: Text('Siswa belum mengisi RAB untuk proposal ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppConstants.textSecondary)),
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

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _headerCell(String text) => TableCell(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 11)),
        ),
      );

  Widget _dataCell(String text) => TableCell(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11)),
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
          border: Border.all(
              color: active ? color : Colors.transparent, width: 2),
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

  String _fmt(dynamic v) {
    final n = num.tryParse(v?.toString() ?? '0') ?? 0;
    return n
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]}.');
  }
}