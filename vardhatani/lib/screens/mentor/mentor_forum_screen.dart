import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';


class MentorForumScreen extends StatefulWidget {
  const MentorForumScreen({super.key});

  @override
  State<MentorForumScreen> createState() => _MentorForumScreenState();
}

class _MentorForumScreenState extends State<MentorForumScreen> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _diskusiList = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDiskusi();
  }

  Future<void> _loadDiskusi() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await _api.getDiskusi();
      setState(() {
        _diskusiList = raw
            .map((e) => e as Map<String, dynamic>)
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Forum Diskusi',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadDiskusi,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: _loadDiskusi,
                  child: _diskusiList.isEmpty
                      ? _buildEmpty()
                      : ListView.builder(
                          padding: const EdgeInsets.all(
                              AppConstants.paddingPage),
                          itemCount: _diskusiList.length,
                          itemBuilder: (context, index) {
                            final item = _diskusiList[index];
                            return _buildDiskusiCard(item);
                          },
                        ),
                ),

    );
  }

  Widget _buildDiskusiCard(Map<String, dynamic> item) {
    final nama = item['user']?['nama_depan'] ?? 'Siswa';
    final pesan = item['pesan'] ?? '';
    final waktu = item['created_at']?.toString() ?? '';
    final replies = item['replies'] as List? ?? [];
    final isMentor = item['user']?['peran'] == 'mentor';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isMentor
                    ? AppConstants.blue.withOpacity(0.2)
                    : AppConstants.greenMain.withOpacity(0.2),
                child: Text(
                  nama[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isMentor ? AppConstants.blue : AppConstants.greenMain,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (isMentor)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Mentor',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppConstants.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                _formatWaktu(waktu),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            pesan,
            style: const TextStyle(fontSize: 14),
          ),
          if (replies.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...replies.take(2).map((reply) {
              return _buildReplyCard(reply as Map<String, dynamic>);
            }).toList(),
            if (replies.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+ ${replies.length - 2} balasan lainnya',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppConstants.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.comment_outlined,
                size: 14,
                color: AppConstants.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${replies.length} balasan',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: () {
                  _showReplyBottomSheet(item);
                },
                icon: const Icon(Icons.reply, size: 14),
                label: const Text(
                  'Balas',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppConstants.greenMain,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReplyCard(Map<String, dynamic> reply) {
    final nama = reply['user']?['nama_depan'] ?? 'Siswa';
    final pesan = reply['pesan'] ?? '';
    final isMentor = reply['user']?['peran'] == 'mentor';

    return Container(
      margin: const EdgeInsets.only(top: 6, left: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: isMentor
                    ? AppConstants.blue.withOpacity(0.2)
                    : AppConstants.greenMain.withOpacity(0.2),
                child: Text(
                  nama[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isMentor ? AppConstants.blue : AppConstants.greenMain,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                nama,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              if (isMentor) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Mentor',
                    style: TextStyle(
                      fontSize: 8,
                      color: AppConstants.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                _formatWaktu(reply['created_at']?.toString() ?? ''),
                style: const TextStyle(
                  fontSize: 10,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            pesan,
            style: const TextStyle(fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  void _showReplyBottomSheet(Map<String, dynamic> diskusi) {
    final replyCtrl = TextEditingController();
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
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Balas Diskusi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Membalas ${diskusi['user']?['nama_depan'] ?? 'Siswa'}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  diskusi['pesan'] ?? '',
                  style: const TextStyle(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: replyCtrl,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Tulis balasanmu di sini...',
                  filled: true,
                  fillColor: const Color(0xFFF4F6F8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppConstants.greenMain,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.greenMain,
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
                      : () async {
                          if (replyCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Balasan tidak boleh kosong'),
                                backgroundColor: AppConstants.warningOrange,
                              ),
                            );
                            return;
                          }
                          setModal(() => sending = true);
                          try {
                            await _api.replyDiskusi(
                              diskusi['id'] as int,
                              replyCtrl.text.trim(),
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            await _loadDiskusi();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Balasan terkirim'),
                                  backgroundColor: AppConstants.successGreen,
                                ),
                              );
                            }
                          } catch (e) {
                            setModal(() => sending = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text('❌ Gagal: $e'),
                                  backgroundColor: AppConstants.errorRed,
                                ),
                              );
                            }
                          }
                        },
                  child: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text(
                          'Kirim Balasan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _formatWaktu(String? waktu) {
    if (waktu == null) return '';
    try {
      final now = DateTime.now();
      final date = DateTime.parse(waktu);
      final diff = now.difference(date);

      if (diff.inDays > 7) {
        return '${date.day} ${_bulan(date.month)} ${date.year}';
      } else if (diff.inDays > 0) {
        return '${diff.inDays} hari lalu';
      } else if (diff.inHours > 0) {
        return '${diff.inHours} jam lalu';
      } else if (diff.inMinutes > 0) {
        return '${diff.inMinutes} menit lalu';
      } else {
        return 'Baru saja';
      }
    } catch (_) {
      return waktu;
    }
  }

  String _bulan(int m) {
    const b = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return b[m - 1];
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 64,
              color: AppConstants.greenPale,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada diskusi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Diskusi dari siswa akan muncul di sini.',
              style: TextStyle(
                color: AppConstants.textSecondary,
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
            const Icon(
              Icons.error_outline,
              size: 56,
              color: AppConstants.errorRed,
            ),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppConstants.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDiskusi,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
}