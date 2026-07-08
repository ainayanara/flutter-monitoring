import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class MentorAktivitasScreen extends StatefulWidget {
  final bool showBack;
  const MentorAktivitasScreen({super.key, required this.showBack});

  @override
  State<MentorAktivitasScreen> createState() => _MentorAktivitasScreenState();
}

class _MentorAktivitasScreenState extends State<MentorAktivitasScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _api = ApiService();

  List<Map<String, dynamic>> _all = [];
  Map<String, int> _ringkasan = {'pending': 0, 'selesai': 0};
  String _filterTab = 'pending';
  bool _loading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Load dari /api/dashboard/mentor — sudah berisi aktivitas_hari_ini
  /// milik semua siswa di kelompok yang dibimbing mentor.
  /// Untuk daftar lengkap (semua status), kita tetap butuh endpoint terpisah.
  /// Solusi: ambil dari dashboard untuk ringkasan, lalu filter lokal.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // getDashboardMentor() sudah return aktivitas_hari_ini (status selesai/hari_ini)
      // beserta ringkasan aktivitas_terlewat.
      // Untuk keperluan verifikasi, kita butuh aktivitas dengan status_verifikasi pending.
      // Endpoint yang tepat: GET /api/aktivitas (tapi ini return milik user login = mentor, bukan siswa).
      //
      // ✅ FIX: Ambil dari dashboard mentor untuk data aktivitas siswa.
      // Field 'aktivitas_hari_ini' berisi aktivitas yang perlu diperhatikan mentor.
      final dashboard = await _api.getDashboardMentor();
      final aktivitasRaw =
          dashboard['aktivitas_hari_ini'] as List<dynamic>? ?? [];
      final ringkasanRaw =
          dashboard['ringkasan'] as Map<String, dynamic>? ?? {};

      final all =
          aktivitasRaw.map((a) => Map<String, dynamic>.from(a as Map)).toList();

      setState(() {
        _all = all;
        _ringkasan = {
          // pending = belum diverifikasi (status_verifikasi null atau 'pending')
          'pending':
              all
                  .where(
                    (i) =>
                        i['status_verifikasi'] == 'pending' ||
                        i['status_verifikasi'] == null,
                  )
                  .length,
          // selesai = sudah diverifikasi
          'selesai':
              all
                  .where(
                    (i) =>
                        i['status_verifikasi'] == 'disetujui' ||
                        i['status_verifikasi'] == 'revisi',
                  )
                  .length,
          // tambahan dari ringkasan dashboard
          'terlewat': ringkasanRaw['aktivitas_terlewat'] ?? 0,
        };
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _loading = false);
  }

  List<Map<String, dynamic>> get _filtered {
    if (_filterTab == 'pending') {
      return _all
          .where(
            (i) =>
                i['status_verifikasi'] == 'pending' ||
                i['status_verifikasi'] == null,
          )
          .toList();
    }
    return _all
        .where(
          (i) =>
              i['status_verifikasi'] == 'disetujui' ||
              i['status_verifikasi'] == 'revisi',
        )
        .toList();
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // ✅ TIDAK ada bottomNavigationBar — sudah dihandle MainScreen
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Aktivitas Siswa',
        showBack: widget.showBack,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _load,
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? _buildError()
              : RefreshIndicator(
                onRefresh: _load,
                child: Column(
                  children: [
                    _buildHeaderBanner(),
                    const SizedBox(height: 12),
                    _buildFilterRow(),
                    const SizedBox(height: 12),
                    Expanded(child: _buildList()),
                  ],
                ),
              ),
    );
  }

  // ── HEADER BANNER ──────────────────────────────────────────────────────────
  Widget _buildHeaderBanner() {
    final pending = _ringkasan['pending'] ?? 0;
    final selesai = _ringkasan['selesai'] ?? 0;
    final terlewat = _ringkasan['terlewat'] ?? 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppConstants.paddingPage,
        AppConstants.paddingPage,
        AppConstants.paddingPage,
        0,
      ),
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        color: AppConstants.greenMain,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aktivitas Siswa',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Ketuk aktivitas untuk memverifikasi kegiatan budidaya siswa.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _counterChip('$pending', 'Antrian', AppConstants.yellow),
              const SizedBox(width: 8),
              _counterChip(
                '$selesai',
                'Diverifikasi',
                AppConstants.successGreen,
              ),
              const SizedBox(width: 8),
              _counterChip('$terlewat', 'Terlewat', AppConstants.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _counterChip(String count, String label, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    ),
  );

  // ── FILTER ROW ─────────────────────────────────────────────────────────────
  Widget _buildFilterRow() {
    const tabs = ['pending', 'selesai'];
    const labels = ['Antrian Aktivitas', 'Aktivitas Selesai'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingPage),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = _filterTab == tabs[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filterTab = tabs[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: EdgeInsets.only(left: i > 0 ? 6 : 0),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? AppConstants.greenMain : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        active
                            ? AppConstants.greenMain
                            : AppConstants.borderColor,
                  ),
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: active ? Colors.white : AppConstants.textSecondary,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── LIST ──────────────────────────────────────────────────────────────────
  Widget _buildList() {
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _filterTab == 'pending'
                  ? Icons.check_circle_outline
                  : Icons.hourglass_empty,
              size: 56,
              color: AppConstants.greenPale,
            ),
            const SizedBox(height: 12),
            Text(
              _filterTab == 'pending'
                  ? 'Tidak ada aktivitas yang perlu diverifikasi'
                  : 'Belum ada aktivitas yang selesai diverifikasi.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppConstants.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingPage),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildAktivitasCard(items[i]),
    );
  }

  // ── CARD AKTIVITAS ────────────────────────────────────────────────────────
  Widget _buildAktivitasCard(Map<String, dynamic> item) {
    final statusVerif = item['status_verifikasi']?.toString() ?? 'pending';
    final isPending =
        statusVerif == 'pending' ||
        statusVerif == 'null' ||
        statusVerif.isEmpty;

    return GestureDetector(
      onTap: isPending ? () => _showVerifikasi(item) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color:
                    isPending ? AppConstants.yellow : AppConstants.successGreen,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusCard),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color:
                              isPending
                                  ? AppConstants.yellow.withOpacity(0.12)
                                  : AppConstants.successGreen.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.assignment_outlined,
                          color:
                              isPending
                                  ? AppConstants.yellow
                                  : AppConstants.successGreen,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nama_kegiatan']?.toString() ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (item['nama_tahapan'] != null)
                              Text(
                                item['nama_tahapan'].toString(),
                                style: const TextStyle(
                                  color: AppConstants.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            Text(
                              'Tanggal: ${item['tanggal'] ?? '-'}',
                              style: const TextStyle(
                                color: AppConstants.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _verifBadge(statusVerif),
                    ],
                  ),
                  if (item['catatan'] != null &&
                      item['catatan'].toString().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['catatan'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  if (isPending) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showVerifikasi(item),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.greenMain,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                        ),
                        label: const Text(
                          'Verifikasi Sekarang',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── BOTTOM SHEET VERIFIKASI ──────────────────────────────────────────────
  void _showVerifikasi(Map<String, dynamic> item) {
    final catatanCtrl = TextEditingController(
      text: item['catatan_mentor']?.toString() ?? '',
    );
    String selected = 'disetujui';
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setModal) {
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
                      'Verifikasi Aktivitas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['nama_kegiatan']?.toString() ?? '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('Tanggal: ${item['tanggal'] ?? '-'}'),
                          if (item['catatan'] != null &&
                              item['catatan'].toString().isNotEmpty)
                            Text('Catatan siswa: ${item['catatan']}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _keputusanBtn(
                            label: 'Setujui',
                            icon: Icons.check_rounded,
                            value: 'disetujui',
                            selected: selected,
                            color: AppConstants.successGreen,
                            onTap: () => setModal(() => selected = 'disetujui'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _keputusanBtn(
                            label: 'Minta Revisi',
                            icon: Icons.edit_note_rounded,
                            value: 'revisi',
                            selected: selected,
                            color: AppConstants.warningOrange,
                            onTap: () => setModal(() => selected = 'revisi'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: catatanCtrl,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText:
                            selected == 'revisi'
                                ? 'Tulis catatan revisi untuk siswa...'
                                : 'Catatan tambahan (opsional)',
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
                          backgroundColor:
                              selected == 'disetujui'
                                  ? AppConstants.successGreen
                                  : AppConstants.warningOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusBtn,
                            ),
                          ),
                        ),
                        onPressed:
                            sending
                                ? null
                                : () async {
                                  setModal(() => sending = true);
                                  try {
                                    await _api.verifikasiAktivitas(
                                      item['id'] as int,
                                      statusVerifikasi: selected,
                                      catatanMentor:
                                          catatanCtrl.text.trim().isEmpty
                                              ? null
                                              : catatanCtrl.text.trim(),
                                    );
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    await _load();
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            selected == 'disetujui'
                                                ? '✓ Aktivitas disetujui'
                                                : '⚠ Revisi dikirim ke siswa',
                                          ),
                                          backgroundColor:
                                              AppConstants.successGreen,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    setModal(() => sending = false);
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Gagal: ${e.toString().replaceFirst("Exception: ", "")}',
                                          ),
                                          backgroundColor:
                                              AppConstants.errorRed,
                                        ),
                                      );
                                    }
                                  }
                                },
                        child:
                            sending
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : Text(
                                  selected == 'disetujui'
                                      ? 'Setujui Aktivitas'
                                      : 'Kirim Permintaan Revisi',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _verifBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'disetujui':
        color = AppConstants.successGreen;
        label = 'Disetujui';
        break;
      case 'revisi':
        color = AppConstants.warningOrange;
        label = 'Revisi';
        break;
      default:
        color = AppConstants.yellow;
        label = 'Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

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
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: active ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
          border: Border.all(
            color: active ? color : color.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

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
            backgroundColor: AppConstants.greenMain,
          ),
          child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
