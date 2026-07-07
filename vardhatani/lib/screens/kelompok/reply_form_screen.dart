import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class ReplyFormScreen extends StatefulWidget {
  final int diskusiId;
  final String parentNama;
  final String parentPesan;

  const ReplyFormScreen({
    super.key,
    required this.diskusiId,
    required this.parentNama,
    required this.parentPesan,
  });

  @override
  State<ReplyFormScreen> createState() => _ReplyFormScreenState();
}

class _ReplyFormScreenState extends State<ReplyFormScreen> {
  final _replyController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  String _cleanErrorMessage(Object e) {
    final msg = e.toString();
    return msg.startsWith('Exception: ') ? msg.substring('Exception: '.length) : msg;
  }

  Future<void> _submitReply() async {
    if (_replyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jawaban tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Endpoint reply() di Laravel otomatis mewarisi id_kelompok dari thread
      // induknya (parent), dan id_pengguna diambil dari token yang sedang
      // login — jadi tidak perlu kirim field tersebut secara manual.
      await _apiService.replyDiskusi(widget.diskusiId, _replyController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jawaban berhasil dikirim!'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${_cleanErrorMessage(e)}'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Jawab Pertanyaan', showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppConstants.greenMain.withAlpha(40),
                        child: Text(
                          widget.parentNama.isNotEmpty ? widget.parentNama[0].toUpperCase() : '?',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.greenMain),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(widget.parentNama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.parentPesan),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Jawaban', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _replyController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Ketik disini...',
                      filled: true,
                      fillColor: const Color(0xFFF4F6F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitReply,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.greenMain,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'Kirim',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}