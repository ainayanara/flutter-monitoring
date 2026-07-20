import 'package:flutter/material.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN
import 'mentor_proposal_detail_screen.dart';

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await _api.getProposal();
      setState(() {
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
      case 'disetujui':
        return AppConstants.successGreen;
      case 'pending':
        return AppConstants.greenMain;
      case 'revisi':
        return AppConstants.warningOrange;
      case 'ditolak':
        return AppConstants.errorRed;
      default:
        return AppConstants.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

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
                          padding: const EdgeInsets.all(AppConstants.paddingPage),
                          children: [
                            if (pending.isNotEmpty) ...[
                              _sectionLabel(
                                  '${pending.length} Menunggu Review',
                                  AppConstants.warningOrange),
                              const SizedBox(height: 10),
                              ...pending.map((p) => _buildProposalPill(p)),
                            ],
                            if (lainnya.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _sectionLabel(
                                  'Sudah Direview (${lainnya.length})',
                                  AppConstants.textSecondary),
                              const SizedBox(height: 10),
                              ...lainnya.map((p) => _buildProposalPill(p)),
                            ],
                            const SizedBox(height: 40),
                          ],
                        ),
                ),
      // ✅ TAMBAHKAN BOTTOM NAV
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 1, isMentor: true),
    );
  }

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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: Row(
          children: [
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
                  Row(
                    children: [
                      _statusBadge(p.status),
                      if (p.nilaiProposal != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '⭐ ${p.nilaiProposal!.toStringAsFixed(0)}',
                            style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Text(
                p.judul.isEmpty ? '(Tanpa judul)' : p.judul,
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: Colors.white70, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    String label;
    switch (status) {
      case 'pending':
        label = '⏳ Menunggu';
        break;
      case 'disetujui':
        label = '✅ Disetujui';
        break;
      case 'revisi':
        label = '📝 Revisi';
        break;
      case 'ditolak':
        label = '❌ Ditolak';
        break;
      default:
        label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sectionLabel(String text, Color color) => Row(
        children: [
          Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14, color: color),
          ),
        ],
      );

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined,
                size: 64, color: AppConstants.greenPale),
            const SizedBox(height: 12),
            const Text(
              'Belum ada proposal yang masuk.',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Proposal dari siswa akan muncul di sini.',
              style: TextStyle(
                  color: AppConstants.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );

  Widget _buildError() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppConstants.errorRed),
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
                  backgroundColor: AppConstants.greenMain),
              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
}