import 'package:flutter/material.dart';
import '../../models/proposal.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import 'proposal_form_screen.dart';
import 'proposal_detail_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class ProposalListScreen extends StatefulWidget {
  const ProposalListScreen({super.key});

  @override
  State<ProposalListScreen> createState() => _ProposalListScreenState();
}

class _ProposalListScreenState extends State<ProposalListScreen> {
  final ApiService _api = ApiService();
  List<ProposalModel> _proposals = [];
  bool _loading = true;
  String _role = 'siswa';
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
    _role = await _api.getRole() ?? 'siswa';
    try {
      final raw = await _api.getProposal();
      setState(() {
        _proposals =
            raw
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
        return AppConstants.warningOrange;
      case 'revisi':
        return AppConstants.blue;
      case 'ditolak':
        return AppConstants.errorRed;
      default:
        return AppConstants.textSecondary;
    }
  }

  IconData _statusIcon(String s) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Proposal', showBack: true),
      body: Column(
        children: [
          const PageLabel(title: 'Proposal'),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? _buildError()
                    : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(AppConstants.paddingPage),
                        children: [
                          // Banner hanya untuk siswa
                          if (_role == 'siswa') ...[
                            _buildBanner(),
                            const SizedBox(height: 20),
                          ],
                          // Info untuk mentor
                          if (_role == 'mentor') ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppConstants.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.visibility,
                                    color: AppConstants.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Mode Mentor - Semua proposal siswa',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                          // List proposal
                          if (_proposals.isEmpty)
                            _buildEmpty()
                          else ...[
                            Text(
                              _role == 'mentor'
                                  ? 'Semua Proposal Siswa'
                                  : 'Proposal Saya',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppConstants.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ..._proposals.map((p) => _buildCard(p)).toList(),
                          ],
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
          ),
        ],
      ),
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppConstants.greenMain, AppConstants.greenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            '📝 Buat Proposal Budidaya',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Lengkapi rencana kegiatanmu untuk ditinjau oleh Mentor. '
            'Kamu bisa simpan sebagai draft dulu sebelum mengirimnya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppConstants.greenDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: _buatProposal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text(
              'Buat Proposal Baru',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.description_outlined,
            size: 72,
            color: AppConstants.greenPale,
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada proposal',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Mulai buat proposal budidaya pertamamu\ndan kirim ke mentor untuk direview.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppConstants.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(ProposalModel p) {
    final color = _statusColor(p.status);
    final isMentor = _role == 'mentor';

    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProposalDetailScreen(proposalId: p.id),
            ),
          ).then((_) => _load()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppConstants.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusCard),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_statusIcon(p.status), color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.judul.isEmpty ? '(Belum ada judul)' : p.judul,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppConstants.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p.namaKelompok != null
                              ? 'Kelompok: ${p.namaKelompok}'
                              : 'Penyusun: ${p.namaPenyusun}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _badge(p.statusLabel, color),
                            if (isMentor) ...[
                              _badge(
                                'Siswa: ${p.namaPenyusun}',
                                AppConstants.blue,
                              ),
                            ],
                            if (p.canEdit && !isMentor) ...[
                              _badge('Bisa diedit', AppConstants.blue),
                            ],
                          ],
                        ),
                        if (p.catatanMentor != null &&
                            p.catatanMentor!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.comment_outlined,
                                size: 12,
                                color: AppConstants.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  p.catatanMentor!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppConstants.textSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppConstants.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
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

  void _buatProposal() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProposalFormScreen()),
    ).then((_) => _load());
  }
}
