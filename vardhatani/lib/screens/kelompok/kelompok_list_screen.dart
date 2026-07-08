import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/kelompok.dart';
import '../../utils/constants.dart';
import 'kelompok_form_screen.dart';
import 'kelompok_detail_screen.dart';
import 'kelompok_tersedia_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';

class KelompokListScreen extends StatefulWidget {
  final bool isActive;
  final bool showBack;
  const KelompokListScreen({
    super.key,
    this.isActive = true,
    required this.showBack,
  });

  @override
  State<KelompokListScreen> createState() => _KelompokListScreenState();
}

class _KelompokListScreenState extends State<KelompokListScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _apiService = ApiService();
  List<KelompokModel> _kelompokList = [];
  bool _isLoading = true;
  bool _navigated = false;
  bool _hasReturned = false;
  String? _errorMessage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(KelompokListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _hasReturned = false;
      _navigated = false;
      _loadData();
    } else if (oldWidget.isActive && !widget.isActive) {
      _hasReturned = false;
      _navigated = false;
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔄 Loading kelompok...');

      final response = await _apiService.getKelompok();

      print('📦 Response: $response');
      print('📦 Type: ${response.runtimeType}');
      print('📦 Length: ${response.length}');

      final list =
          response
              .map(
                (json) => KelompokModel.fromJson(json as Map<String, dynamic>),
              )
              .toList();

      print('✅ List kelompok: ${list.length} data');

      if (!mounted) return;

      setState(() {
        _kelompokList = list;
        _isLoading = false;
      });

      // if (list.length == 1 && !_navigated && widget.isActive && !_hasReturned) {
      //   _navigated = true;
      //   WidgetsBinding.instance.addPostFrameCallback((_) {
      //     if (mounted) {
      //       Navigator.push(
      //         context,
      //         MaterialPageRoute(
      //           builder: (_) => KelompokDetailScreen(kelompokId: list.first.id),
      //         ),
      //       ).then((_) {
      //         _navigated = false;
      //         _hasReturned = true;
      //         _loadData();
      //       });
      //     }
      //   });
      // }
    } catch (e) {
      print('❌ Error load kelompok: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat data kelompok: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Kelompok', showBack: widget.showBack),
      body: Column(
        children: [
          const PageLabel(title: 'Kelola Kelompok'),
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                      onRefresh: () async {
                        _navigated = false;
                        await _loadData();
                      },
                      child:
                          _errorMessage != null
                              ? _buildErrorState()
                              : _kelompokList.isEmpty
                              ? _buildEmptyState()
                              : _buildKelompokList(),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      children: [
        const SizedBox(height: 40),
        Icon(Icons.wifi_off, size: 64, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        Text(
          _errorMessage!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppConstants.textSecondary),
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      children: [
        Text(
          'Di halaman ini kamu dapat melihat kelompok, anggota, serta progres kegiatan budidaya.',
          style: TextStyle(color: AppConstants.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppConstants.greenMain,
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          ),
          child: Column(
            children: [
              const Text(
                'Kamu belum tergabung dalam kelompok budidaya!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Buat kelompok baru atau gabung ke kelompok yang sudah ada\nuntuk mulai mencatat kegiatan budidaya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _navigateToForm,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Buat Kelompok'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppConstants.greenMain,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _navigateToTersedia,
                    icon: const Icon(Icons.group_add, size: 16),
                    label: const Text('Gabung'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKelompokList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingPage),
      itemCount: _kelompokList.length,
      itemBuilder: (context, index) {
        final kelompok = _kelompokList[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => KelompokDetailScreen(kelompokId: kelompok.id),
              ),
            ).then((_) => _loadData());
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withAlpha(26),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppConstants.greenMain.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.group,
                    color: AppConstants.greenMain,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kelompok.namaKelompok,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Komoditas: ${kelompok.namaKomoditas ?? '-'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      Text(
                        'Anggota: ${kelompok.jumlahAnggota} orang',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KelompokFormScreen()),
    ).then((created) {
      if (created == true) {
        _navigated = false;
        _loadData();
      }
    });
  }

  void _navigateToTersedia() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KelompokTersediaScreen()),
    ).then((joined) {
      if (joined == true) {
        _navigated = false;
        _loadData();
      }
    });
  }
}
