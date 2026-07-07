import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class DiskusiFormScreen extends StatefulWidget {
  final int? kelompokId;

  const DiskusiFormScreen({super.key, this.kelompokId});

  @override
  State<DiskusiFormScreen> createState() => _DiskusiFormScreenState();
}

class _DiskusiFormScreenState extends State<DiskusiFormScreen> {
  final _pesanController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _pesanController.dispose();
    super.dispose();
  }

  String _cleanErrorMessage(Object e) {
    final msg = e.toString();
    return msg.startsWith('Exception: ') ? msg.substring('Exception: '.length) : msg;
  }

  Future<void> _submitDiskusi() async {
    if (_pesanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pertanyaan tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // id_pengguna TIDAK perlu dikirim manual — Laravel mengambilnya dari
      // $request->user()->id (token Sanctum yang sedang login).
      await _apiService.createDiskusi(
        idKelompok: widget.kelompokId,
        pesan: _pesanController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pertanyaan berhasil diajukan!'),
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
      appBar: CustomAppBar(title: 'Ajukan Pertanyaan', showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child: Column(
          children: [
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
                  const Text('Ajukan Pertanyaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppConstants.greenMain)),
                  const SizedBox(height: 4),
                  Text(
                    'Pertanyaanmu akan terlihat oleh anggota kelompok lain dan mentor, yang bisa membantu menjawab.',
                    style: TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pesanController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Isi disini...',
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
                      onPressed: _isSubmitting ? null : _submitDiskusi,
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
                              'Simpan',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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