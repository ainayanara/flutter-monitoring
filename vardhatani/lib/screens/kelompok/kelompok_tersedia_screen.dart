import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/kelompok.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class KelompokTersediaScreen extends StatefulWidget {
  const KelompokTersediaScreen({super.key});

  @override
  State<KelompokTersediaScreen> createState() => _KelompokTersediaScreenState();
}

class _KelompokTersediaScreenState extends State<KelompokTersediaScreen> {
  final ApiService _apiService = ApiService();
  List<KelompokModel> _kelompokList = [];
  bool _isLoading = true;
  String? _errorMessage;
  int? _processingId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getKelompokTersedia();
      setState(() {
        _kelompokList = response
            .map((json) => KelompokModel.fromJson(json as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      setState(() {
        _errorMessage = _cleanErrorMessage(e);
      });
    }

    if (mounted) setState(() => _isLoading = false);
  }

  String _cleanErrorMessage(Object e) {
    final msg = e.toString();
    return msg.startsWith('Exception: ') ? msg.substring('Exception: '.length) : msg;
  }

  Future<void> _gabungKelompok(KelompokModel kelompok) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gabung Kelompok'),
        content: Text(
          'Kamu akan bergabung ke kelompok "${kelompok.namaKelompok}" sebagai anggota. '
          'Pastikan ini sudah disepakati dengan ketua dan anggota kelompok tersebut.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.greenMain),
            child: const Text('Gabung', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    setState(() => _processingId = kelompok.id);

    try {
      await _apiService.gabungKelompok(kelompok.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Berhasil bergabung ke "${kelompok.namaKelompok}"!'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_cleanErrorMessage(e)), backgroundColor: AppConstants.errorRed),
        );
      }
    }

    if (mounted) setState(() => _processingId = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Gabung Kelompok', showBack: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: _kelompokList.isEmpty ? _buildEmptyState() : _buildList(),
                ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      children: [
        const SizedBox(height: 40),
        Icon(Icons.error_outline, size: 56, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        Text(_errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: AppConstants.textSecondary)),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(onPressed: _loadData, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      children: [
        const SizedBox(height: 60),
        Icon(Icons.group_off, size: 64, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        const Text(
          'Belum ada kelompok yang bisa digabung saat ini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Coba buat kelompok barumu sendiri, atau tunggu kelompok lain terbentuk.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppConstants.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      itemCount: _kelompokList.length,
      itemBuilder: (context, index) {
        final kelompok = _kelompokList[index];
        final isProcessing = _processingId == kelompok.id;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            boxShadow: [
              BoxShadow(color: Colors.grey.withAlpha(26), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppConstants.greenMain.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.group, color: AppConstants.greenMain, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kelompok.namaKelompok, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(
                          'Komoditas: ${kelompok.namaKomoditas ?? '-'}',
                          style: TextStyle(fontSize: 12.5, color: AppConstants.textSecondary),
                        ),
                        Text(
                          'Mentor: ${kelompok.namaMentor ?? '-'} • ${kelompok.jumlahAnggota} anggota',
                          style: TextStyle(fontSize: 12.5, color: AppConstants.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton(
                  onPressed: isProcessing ? null : () => _gabungKelompok(kelompok),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppConstants.greenMain,
                    side: BorderSide(color: AppConstants.greenMain),
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Gabung', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}