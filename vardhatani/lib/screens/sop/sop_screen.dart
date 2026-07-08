import 'package:flutter/material.dart';
import '../../models/komoditas.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import 'sop_tahapan_screen.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/page_label.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class SopScreen extends StatefulWidget {
  final bool showBack;
  const SopScreen({super.key, required this.showBack});

  @override
  State<SopScreen> createState() => _SopScreenState();
}

class _SopScreenState extends State<SopScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _apiService = ApiService();
  List<KomoditasModel> _komoditasList = [];
  bool _isLoading = true;
  bool _isMentor = false;
  String? _errorMessage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadKomoditas();
  }

  Future<void> _loadKomoditas() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getKomoditas(),
        _apiService.getRole(),
      ]);

      final rawList = results[0] as List<dynamic>;
      final role = results[1] as String?;

      setState(() {
        _komoditasList =
            rawList
                .map(
                  (json) => KomoditasModel.fromJson(
                    Map<String, dynamic>.from(json as Map),
                  ),
                )
                .toList();
        _isMentor = role == 'mentor';
      });
    } catch (e) {
      setState(() => _errorMessage = 'Gagal memuat komoditas: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getKomoditasAsset(String nama) {
    final lower = nama.toLowerCase();
    if (lower.contains('timun')) return 'assets/logo komoditas/timun.png';
    if (lower.contains('tomat')) return 'assets/logo komoditas/tomat.png';
    if (lower.contains('melon')) return 'assets/logo komoditas/melon.png';
    if (lower.contains('wortel')) return 'assets/logo komoditas/wortel.png';
    if (lower.contains('labu')) return 'assets/logo komoditas/labu.png';
    if (lower.contains('sawi')) return 'assets/logo komoditas/Bok Choy.png';
    return 'assets/logo komoditas/timun.png';
  }

  void _openTahapan(KomoditasModel komoditas) {
    Navigator.of(context).push(
      PageRouteBuilder<Widget>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder:
            (_, animation, secondaryAnimation) =>
                SopTahapanScreen(komoditas: komoditas, isMentor: _isMentor),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
        },
      ),
    );
  }

  Widget _buildKomoditasCard(KomoditasModel komoditas) {
    final asset = _getKomoditasAsset(komoditas.namaKomoditas);

    return GestureDetector(
      onTap: () => _openTahapan(komoditas),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 56,
                color: const Color(0xFFF2F2F2),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(
                        asset,
                        errorBuilder:
                            (_, __, ___) => const Icon(
                              Icons.eco,
                              color: Colors.green,
                              size: 28,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          komoditas.namaKomoditas,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _isMentor
                            ? 'Materi SOP budidaya'
                            : 'SOP budidaya lengkap',
                        style: const TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'SOP Budidaya', showBack: widget.showBack),
      body: Column(
        children: [
          const PageLabel(title: 'SOP Budidaya'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingPage),
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _errorMessage != null
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppConstants.errorRed,
                            ),
                            const SizedBox(height: 16),
                            Text(_errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadKomoditas,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.greenMain,
                              ),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih Komoditas Budidaya',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ketuk komoditas untuk melihat tahapan SOP budidaya.',
                            style: TextStyle(
                              color: AppConstants.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: GridView.builder(
                              itemCount: _komoditasList.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: 0.85,
                                  ),
                              itemBuilder:
                                  (context, index) => _buildKomoditasCard(
                                    _komoditasList[index],
                                  ),
                            ),
                          ),
                        ],
                      ),
            ),
          ),
        ],
      ),
      // ✅ TAMBAHKAN BOTTOM NAV
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 4), // 4 = SOP
    );
  }
}
