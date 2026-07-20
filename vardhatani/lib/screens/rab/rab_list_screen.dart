import 'package:flutter/material.dart';
import 'package:vardhatani/models/rab.dart';
import 'package:vardhatani/models/proposal.dart';
import 'package:vardhatani/services/api_service.dart';
import 'package:vardhatani/utils/constants.dart';
import 'package:vardhatani/utils/json_utils.dart';
import 'rab_form_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class RabListScreen extends StatefulWidget {
  final int? idProposal;
  final bool? canEdit;

  const RabListScreen({super.key, this.idProposal, this.canEdit});

  @override
  State<RabListScreen> createState() => _RabListScreenState();
}

class _RabListScreenState extends State<RabListScreen> {
  final ApiService _api = ApiService();

  int? _selectedProposalId;
  bool _canEdit = true;
  List<ProposalModel> _proposals = [];
  List<RabModel> _rabItems = [];
  Map<String, dynamic>? _kalkulasi;
  String? _statusRab;
  double? _nilaiRab;
  String? _catatanRabMentor;

  bool _loadingProposals = false;
  bool _loadingRab = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.idProposal != null) {
      _selectedProposalId = widget.idProposal;
      _canEdit = widget.canEdit ?? true;
      _loadRab();
    } else {
      _loadProposals();
    }
  }

  Future<void> _loadProposals() async {
    setState(() => _loadingProposals = true);
    try {
      final raw = await _api.getProposal();
      final list =
          JsonUtils.asMapList(
            raw,
          ).map((j) => ProposalModel.fromJson(j)).toList();
      setState(() {
        _proposals = list;
        if (_proposals.isNotEmpty) {
          _selectedProposalId = _proposals.first.id;
          _canEdit = _proposals.first.canEdit;
        }
      });
      if (_selectedProposalId != null) await _loadRab();
    } catch (e) {
      setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loadingProposals = false);
  }

  Future<void> _loadRab() async {
    if (_selectedProposalId == null) return;
    setState(() {
      _loadingRab = true;
      _error = null;
    });
    try {
      final res = await _api.getRabDetail(_selectedProposalId!);
      final list =
          JsonUtils.asMapList(
            res['data'],
          ).map((j) => RabModel.fromJson(j)).toList();
      setState(() {
        _rabItems = list;
        _kalkulasi = res['kalkulasi'] as Map<String, dynamic>?;
        _statusRab = res['status_rab']?.toString();
        _nilaiRab =
            res['nilai_rab'] != null
                ? double.tryParse(res['nilai_rab'].toString())
                : null;
        _catatanRabMentor = res['catatan_rab_mentor']?.toString();
      });
    } catch (e) {
      setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loadingRab = false);
  }

  String _formatRupiah(dynamic v) {
    final n = num.tryParse(v?.toString() ?? '0') ?? 0;
    return 'Rp ${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Future<void> _tambahRab() async {
    if (_selectedProposalId == null) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RabFormScreen(idProposal: _selectedProposalId!),
      ),
    );
    if (ok == true) _loadRab();
  }

  Future<void> _editRab(RabModel item) async {
    if (!_canEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Item ini tidak bisa diedit karena proposal sudah dikirim ke mentor.',
          ),
          backgroundColor: AppConstants.warningOrange,
        ),
      );
      return;
    }
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                RabFormScreen(idProposal: _selectedProposalId!, existing: item),
      ),
    );
    if (ok == true) _loadRab();
  }

  Future<void> _hapusRab(RabModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Hapus Item RAB?'),
            content: Text('Item "${item.namaItem}" akan dihapus permanen.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorRed,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Hapus',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
    if (confirm != true) return;
    try {
      await _api.deleteRab(item.id);
      _loadRab();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal menghapus: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'RAB', showBack: true),
      // ✅ HAPUS FAB - pindahkan ke body sebagai tombol
      body: Column(
        children: [
          const PageLabel(title: 'RAB'),
          Expanded(
            child:
                _loadingProposals
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                      onRefresh: _loadRab,
                      child: ListView(
                        padding: const EdgeInsets.all(AppConstants.paddingPage),
                        children: [
                          const Text(
                            'Anggaran Biaya',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Lengkapi rencana biayamu untuk ditinjau oleh Mentor',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppConstants.textSecondary),
                          ),
                          const SizedBox(height: 16),

                          if (widget.idProposal == null) _buildProposalPicker(),

                          if (_selectedProposalId == null)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Text(
                                  'Buat proposal terlebih dahulu (isi minimal judul) '
                                  'sebelum mengisi RAB.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppConstants.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            if (_error != null) _buildErrorBanner(),
                            if (!_canEdit) _buildLockedBanner(),
                            if (_loadingRab)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else ...[
                              // ✅ Tombol Tambah RAB di sini (bukan FAB)
                              if (_canEdit)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppConstants.greenMain,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: _tambahRab,
                                    icon: const Icon(Icons.add, size: 20),
                                    label: const Text(
                                      'Tambah Item RAB',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_canEdit) const SizedBox(height: 16),

                              if (_kalkulasi != null && _rabItems.isNotEmpty)
                                _buildKalkulasi(),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Daftar Item RAB',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      if (_nilaiRab != null) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppConstants.greenMain
                                                .withOpacity(0.12),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'Nilai ${_nilaiRab!.toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppConstants.greenMain,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      if (_statusRab != null)
                                        _statusBadge(_statusRab!),
                                    ],
                                  ),
                                ],
                              ),
                              if (_catatanRabMentor != null &&
                                  _catatanRabMentor!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F6F8),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Catatan mentor: $_catatanRabMentor',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppConstants.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              if (_rabItems.isEmpty)
                                _buildEmpty()
                              else
                                ..._rabItems.map(_buildCard),
                            ],
                          ],
                          const SizedBox(height: 90),
                        ],
                      ),
                    ),
          ),
        ],
      ),
      // ✅ TAMBAHKAN BOTTOM NAV
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _buildProposalPicker() {
    if (_proposals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppConstants.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: const Text(
          'Kamu belum punya proposal. Buat proposal (isi judulnya) '
          'terlebih dahulu sebelum mengisi RAB.',
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppConstants.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: DropdownButtonFormField<int>(
        value: _selectedProposalId,
        decoration: const InputDecoration(
          labelText: 'Pilih Proposal',
          border: InputBorder.none,
        ),
        items:
            _proposals
                .map(
                  (p) => DropdownMenuItem(
                    value: p.id,
                    child: Text(p.judul.isEmpty ? '(Tanpa judul)' : p.judul),
                  ),
                )
                .toList(),
        onChanged: (v) {
          if (v == null) return;
          final p = _proposals.firstWhere((e) => e.id == v);
          setState(() {
            _selectedProposalId = v;
            _canEdit = p.canEdit;
          });
          _loadRab();
        },
      ),
    );
  }

  Widget _buildErrorBanner() => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppConstants.errorRed.withOpacity(0.08),
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
    ),
    child: Text(
      '❌ Gagal memuat data RAB: $_error',
      style: const TextStyle(color: AppConstants.errorRed, fontSize: 12),
    ),
  );

  Widget _buildLockedBanner() => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppConstants.warningOrange.withOpacity(0.12),
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
    ),
    child: const Row(
      children: [
        Icon(Icons.lock_outline, size: 18, color: AppConstants.warningOrange),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            '🔒 RAB ini hanya bisa dilihat. Proposal sudah dikirim/direview mentor '
            'sehingga item RAB tidak bisa diubah.',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );

  Widget _statusBadge(String status) {
    Color c;
    String label;
    switch (status) {
      case 'disetujui':
        c = AppConstants.successGreen;
        label = '✅ Disetujui';
        break;
      case 'pending':
        c = AppConstants.warningOrange;
        label = '⏳ Menunggu Review';
        break;
      case 'revisi':
        c = AppConstants.blue;
        label = '📝 Perlu Revisi';
        break;
      default:
        c = AppConstants.textSecondary;
        label = '📄 Draft';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildKalkulasi() {
    final k = _kalkulasi!;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        color: AppConstants.greenDark,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Kalkulasi Usaha (Otomatis)',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Dihitung otomatis dari total RAB dan data panen di proposal — kamu tidak perlu menghitung manual.',
            style: TextStyle(color: Colors.white70, fontSize: 11),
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

  Widget _buildEmpty() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 32),
    decoration: BoxDecoration(
      color: AppConstants.bgCard,
      borderRadius: BorderRadius.circular(AppConstants.radiusCard),
    ),
    child: Column(
      children: [
        Icon(
          Icons.receipt_long_outlined,
          size: 56,
          color: AppConstants.greenPale,
        ),
        const SizedBox(height: 12),
        const Text(
          'Belum ada item RAB',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppConstants.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _canEdit
                ? '📝 Tekan "Tambah Item RAB" untuk mulai mencatat kebutuhan biaya proposal ini.'
                : 'Proposal ini belum memiliki item RAB.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppConstants.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildCard(RabModel item) {
    final isTetap = item.jenisBiaya == 'tetap';
    final badgeColor = isTetap ? AppConstants.blue : AppConstants.greenMain;

    return GestureDetector(
      onTap: () => _editRab(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.attach_money_rounded,
                color: badgeColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.namaItem,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.volume} ${item.satuan} × ${_formatRupiah(item.harga)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.jenisBiayaLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: badgeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatRupiah(item.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (_canEdit)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: AppConstants.errorRed,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _hapusRab(item),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
