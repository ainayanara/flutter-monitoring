import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/bottom_nav_wrapper.dart';
import '../../utils/image_helper.dart';

class MentorAktivitasScreen extends StatefulWidget {
  const MentorAktivitasScreen({super.key});

  @override
  State<MentorAktivitasScreen> createState() => _MentorAktivitasScreenState();
}

class _MentorAktivitasScreenState extends State<MentorAktivitasScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late TabController _tabController;

  // ── Aktivitas state ──────────────────────────────────────────────────────
  List<dynamic> _allAktivitas = [];
  Map<String, int> _ringkasan = {'pending': 0, 'selesai': 0};
  String _filterTab = 'pending';
  bool _loadingAktivitas = true;
  String? _errorAktivitas;

  // ── Diskusi state ────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _diskusiList = [];
  bool _loadingDiskusi = true;
  String? _errorDiskusi;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAktivitas();
    _loadDiskusi();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Load Aktivitas ───────────────────────────────────────────────────────

  Future<void> _loadAktivitas() async {
    setState(() { _loadingAktivitas = true; _errorAktivitas = null; });
    try {
      final res  = await _api.getAktivitas();
      final data = res['data'] as List? ?? [];
      setState(() {
        _allAktivitas = data;
        _ringkasan = {
          'pending': data.where((i) {
            final sv = (i as Map)['status_verifikasi'];
            return sv == 'pending' || sv == null;
          }).length,
          'selesai': data.where((i) {
            final sv = (i as Map)['status_verifikasi'];
            return sv == 'disetujui' || sv == 'revisi';
          }).length,
        };
      });
    } catch (e) {
      setState(() => _errorAktivitas = '$e');
    }
    if (mounted) setState(() => _loadingAktivitas = false);
  }

  // ── Load Diskusi — semua diskusi, tidak filter kelompok ─────────────────

  Future<void> _loadDiskusi() async {
    setState(() { _loadingDiskusi = true; _errorDiskusi = null; });
    try {
      // Tanpa idKelompok → ambil semua diskusi (sesuai permintaan: cross-kelompok)
      final raw = await _api.getDiskusi();
      setState(() {
        _diskusiList = raw.map((e) => e as Map<String, dynamic>).toList();
      });
    } catch (e) {
      setState(() => _errorDiskusi = '$e');
    }
    if (mounted) setState(() => _loadingDiskusi = false);
  }

  // ── Filter aktivitas ─────────────────────────────────────────────────────

  List<dynamic> get _filteredAktivitas {
    if (_filterTab == 'pending') {
      return _allAktivitas.where((i) {
        final sv = (i as Map)['status_verifikasi'];
        return sv == 'pending' || sv == null;
      }).toList();
    }
    return _allAktivitas.where((i) {
      final sv = (i as Map)['status_verifikasi'];
      return sv == 'disetujui' || sv == 'revisi';
    }).toList();
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        title: const Text(
          'Aktivitas & Diskusi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppConstants.greenMain,
        automaticallyImplyLeading: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () { _loadAktivitas(); _loadDiskusi(); },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(text: 'Aktivitas (${_ringkasan['pending'] ?? 0})'),
            const Tab(text: 'Ruang Diskusi'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAktivitasTab(),
          _buildDiskusiTab(),
        ],
      ),
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 0, isMentor: true),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // TAB 1 — AKTIVITAS
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildAktivitasTab() {
    if (_loadingAktivitas) return const Center(child: CircularProgressIndicator());
    if (_errorAktivitas != null) return _buildError(_errorAktivitas!, _loadAktivitas);

    return RefreshIndicator(
      onRefresh: _loadAktivitas,
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        children: [
          _buildHeaderBanner(),
          const SizedBox(height: 12),
          _buildFilterRow(),
          const SizedBox(height: 12),
          ..._buildAktivitasList(),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    final pending  = _ringkasan['pending'] ?? 0;
    final selesai  = _ringkasan['selesai'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingCard),
      decoration: BoxDecoration(
        color: AppConstants.greenMain,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aktivitas Siswa',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 3),
          const Text('Ketuk aktivitas untuk memverifikasi kegiatan budidaya siswa.',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 14),
          Row(children: [
            _counterChip('$pending', 'Perlu Verifikasi', AppConstants.yellow),
            const SizedBox(width: 8),
            _counterChip('$selesai', 'Selesai', AppConstants.successGreen),
          ]),
        ],
      ),
    );
  }

  Widget _counterChip(String count, String label, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Text(count,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]),
        ),
      );

  Widget _buildFilterRow() {
    const tabs = ['pending', 'selesai'];
    return Row(
      children: tabs.map((tab) {
        final active = _filterTab == tab;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _filterTab = tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: EdgeInsets.only(left: tab == tabs.first ? 0 : 6),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: active ? AppConstants.greenMain : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: active ? AppConstants.greenMain : AppConstants.borderColor),
              ),
              child: Text(
                tab == 'pending' ? 'Perlu Verifikasi' : 'Selesai',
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
      }).toList(),
    );
  }

  List<Widget> _buildAktivitasList() {
    final items = _filteredAktivitas;
    if (items.isEmpty) {
      return [
        const SizedBox(height: 40),
        Center(
          child: Column(children: [
            Icon(Icons.check_circle_outline,
                size: 56, color: AppConstants.greenPale),
            const SizedBox(height: 12),
            Text(
              _filterTab == 'pending'
                  ? 'Tidak ada aktivitas yang perlu diverifikasi'
                  : 'Belum ada aktivitas yang selesai.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppConstants.textSecondary),
            ),
          ]),
        ),
      ];
    }
    return items.map((item) =>
        _buildAktivitasCard(item as Map<String, dynamic>)).toList();
  }

  Widget _buildAktivitasCard(Map<String, dynamic> item) {
    final statusVerif = item['status_verifikasi']?.toString() ?? 'pending';
    final isPending   = statusVerif == 'pending' || statusVerif == 'null';

    // ✅ nama_siswa & nama_kelompok sudah ada dari formatAktivitas yang diperbaiki
    final namaSiswa    = item['nama_siswa']?.toString() ?? 'Siswa';
    final namaKelompok = item['nama_kelompok']?.toString() ?? '-';

    // ✅ FIX FOTO: bangun URL menggunakan storageUrl dari konstanta
    final fotoUrl = _resolveStorageUrl(item['dokumentasi']?.toString());

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Stripe warna atas
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: isPending ? AppConstants.yellow : AppConstants.successGreen,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusCard)),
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
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: isPending
                            ? AppConstants.yellow.withOpacity(0.12)
                            : AppConstants.successGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.assignment_outlined,
                          color: isPending
                              ? AppConstants.yellow
                              : AppConstants.successGreen,
                          size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['nama_kegiatan']?.toString() ?? '-',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          if (item['nama_tahapan'] != null)
                            Text(item['nama_tahapan'].toString(),
                                style: const TextStyle(
                                    color: AppConstants.textSecondary,
                                    fontSize: 12)),
                          // ✅ Nama siswa + kelompok
                          const SizedBox(height: 3),
                          Row(children: [
                            const Icon(Icons.person_outline,
                                size: 13, color: AppConstants.textSecondary),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                '$namaSiswa  •  $namaKelompok',
                                style: const TextStyle(
                                    color: AppConstants.textSecondary,
                                    fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ]),
                          if (item['tanggal'] != null) ...[
                            const SizedBox(height: 2),
                            Row(children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 12, color: AppConstants.textSecondary),
                              const SizedBox(width: 3),
                              Text(item['tanggal'].toString(),
                                  style: const TextStyle(
                                      color: AppConstants.textSecondary,
                                      fontSize: 12)),
                            ]),
                          ],
                        ],
                      ),
                    ),
                    _verifBadge(statusVerif),
                  ],
                ),

                // Catatan siswa
                if (item['catatan'] != null &&
                    item['catatan'].toString().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.notes_outlined,
                            size: 14, color: AppConstants.textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(item['catatan'].toString(),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppConstants.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
                ],

                // ✅ FIX FOTO DOKUMENTASI — tampil jika ada URL
                if (fotoUrl != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      fotoUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : Container(
                              height: 160,
                              color: const Color(0xFFF4F6F8),
                              child: const Center(
                                  child: CircularProgressIndicator())),
                      errorBuilder: (_, __, ___) => Container(
                        height: 60,
                        color: const Color(0xFFF4F6F8),
                        child: const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image_outlined,
                                  color: AppConstants.textSecondary),
                              SizedBox(width: 6),
                              Text('Foto tidak tersedia',
                                  style: TextStyle(
                                      color: AppConstants.textSecondary,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // Catatan mentor (jika sudah diverifikasi)
                if (!isPending &&
                    item['catatan_mentor'] != null &&
                    item['catatan_mentor'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusVerif == 'disetujui'
                          ? AppConstants.successGreen.withOpacity(0.08)
                          : AppConstants.warningOrange.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: statusVerif == 'disetujui'
                              ? AppConstants.successGreen.withOpacity(0.3)
                              : AppConstants.warningOrange.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.comment_outlined,
                            size: 14,
                            color: statusVerif == 'disetujui'
                                ? AppConstants.successGreen
                                : AppConstants.warningOrange),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Catatan Mentor: ${item['catatan_mentor']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Tombol verifikasi — hanya untuk pending
                if (isPending)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showVerifikasi(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.greenMain,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.verified_user_outlined, size: 16),
                      label: const Text('Verifikasi Sekarang',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _showVerifikasi(item),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Ubah Keputusan',
                          style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                          foregroundColor: AppConstants.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom sheet verifikasi ──────────────────────────────────────────────
  // Setuju → langsung kirim. Tolak → muncul kolom catatan.
  void _showVerifikasi(Map<String, dynamic> item) {
    final catatanCtrl = TextEditingController(
        text: item['catatan_mentor']?.toString() ?? '');
    String selected = 'disetujui';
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
            left: 20, right: 20, top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Verifikasi Aktivitas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // Info card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['nama_kegiatan']?.toString() ?? '-',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.person_outline,
                          size: 13, color: AppConstants.textSecondary),
                      const SizedBox(width: 4),
                      Text('${item['nama_siswa'] ?? '-'}  •  ${item['nama_kelompok'] ?? '-'}',
                          style: const TextStyle(
                              color: AppConstants.textSecondary, fontSize: 12)),
                    ]),
                    if (item['catatan'] != null &&
                        item['catatan'].toString().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Catatan: ${item['catatan']}',
                          style: const TextStyle(
                              color: AppConstants.textSecondary, fontSize: 12)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pilih Setuju / Tolak
              Row(children: [
                Expanded(
                  child: _keputusanBtn(
                    label: 'Setuju',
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
                    label: 'Tolak (Revisi)',
                    icon: Icons.close_rounded,
                    value: 'revisi',
                    selected: selected,
                    color: AppConstants.errorRed,
                    onTap: () => setModal(() => selected = 'revisi'),
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              // Kolom catatan — HANYA muncul jika pilih Tolak
              if (selected == 'revisi') ...[
                const Text('Catatan Revisi (wajib diisi)',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: catatanCtrl,
                  maxLines: 3,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Tulis catatan apa yang harus diperbaiki siswa...',
                    filled: true,
                    fillColor: const Color(0xFFF4F6F8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: AppConstants.greenMain, width: 1.5)),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Tombol kirim
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selected == 'disetujui'
                        ? AppConstants.successGreen
                        : AppConstants.errorRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusBtn)),
                  ),
                  onPressed: sending
                      ? null
                      : () async {
                          if (selected == 'revisi' &&
                              catatanCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('Catatan revisi wajib diisi'),
                                backgroundColor: AppConstants.warningOrange,
                              ),
                            );
                            return;
                          }
                          setModal(() => sending = true);
                          try {
                            await _api.verifikasiAktivitas(
                              item['id'] as int,
                              statusVerifikasi: selected,
                              catatanMentor: selected == 'revisi'
                                  ? catatanCtrl.text.trim()
                                  : null,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            await _loadAktivitas();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(selected == 'disetujui'
                                    ? '✅ Aktivitas disetujui'
                                    : '📝 Revisi dikirim ke siswa'),
                                backgroundColor: AppConstants.successGreen,
                              ));
                            }
                          } catch (e) {
                            setModal(() => sending = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                content: Text('Gagal: $e'),
                                backgroundColor: AppConstants.errorRed,
                              ));
                            }
                          }
                        },
                  child: sending
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(
                          selected == 'disetujui'
                              ? 'Setujui Aktivitas'
                              : 'Kirim Permintaan Revisi',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // TAB 2 — RUANG DISKUSI (cross-kelompok, semua bisa akses)
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildDiskusiTab() {
    if (_loadingDiskusi) return const Center(child: CircularProgressIndicator());
    if (_errorDiskusi != null) return _buildError(_errorDiskusi!, _loadDiskusi);

    return RefreshIndicator(
      onRefresh: _loadDiskusi,
      child: Column(
        children: [
          // Header info diskusi
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppConstants.paddingPage),
            padding: const EdgeInsets.all(AppConstants.paddingCard),
            decoration: BoxDecoration(
              color: AppConstants.greenMain,
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ruang Diskusi',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const SizedBox(height: 4),
                const Text(
                  'Semua pertanyaan dari siswa dapat kamu jawab di sini.\n'
                  'Diskusi bersifat terbuka untuk semua kelompok.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_diskusiList.length} diskusi',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List diskusi
          Expanded(
            child: _diskusiList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.forum_outlined,
                            size: 64, color: AppConstants.greenPale),
                        const SizedBox(height: 12),
                        const Text('Belum ada diskusi',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 6),
                        const Text('Pertanyaan dari siswa akan muncul di sini.',
                            style: TextStyle(
                                color: AppConstants.textSecondary, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingPage),
                    itemCount: _diskusiList.length,
                    itemBuilder: (_, i) =>
                        _buildDiskusiCard(_diskusiList[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiskusiCard(Map<String, dynamic> item) {
    // ✅ FIX: DiskusiController.formatThread() return 'nama_pengirim' & 'peran'
    // bukan nested 'user.nama_depan' & 'user.peran'
    final nama     = item['nama_pengirim']?.toString() ?? 'Siswa';
    final pesan    = item['pesan']?.toString() ?? '';
    final waktu    = item['waktu']?.toString() ?? item['created_at']?.toString() ?? '';
    final isMentor = item['peran']?.toString() == 'mentor';
    final replies  = item['replies'] as List? ?? [];
    final kelompok = item['nama_kelompok']?.toString();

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
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isMentor
                  ? AppConstants.blue.withOpacity(0.2)
                  : AppConstants.greenMain.withOpacity(0.2),
              child: Text(
                nama.isNotEmpty ? nama[0].toUpperCase() : '?',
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
                  Row(children: [
                    Text(nama,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    if (isMentor) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppConstants.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Mentor',
                            style: TextStyle(
                                fontSize: 9,
                                color: AppConstants.blue,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ]),
                  if (kelompok != null)
                    Text(kelompok,
                        style: const TextStyle(
                            fontSize: 11, color: AppConstants.textSecondary)),
                ],
              ),
            ),
            Text(waktu,
                style: const TextStyle(
                    fontSize: 11, color: AppConstants.textSecondary)),
          ]),
          const SizedBox(height: 8),
          Text(pesan, style: const TextStyle(fontSize: 14)),

          // Replies
          if (replies.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...replies.take(2).map((r) =>
                _buildReplyCard(r as Map<String, dynamic>)),
            if (replies.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+ ${replies.length - 2} balasan lainnya',
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppConstants.textSecondary,
                      fontStyle: FontStyle.italic),
                ),
              ),
          ],

          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.comment_outlined,
                size: 14, color: AppConstants.textSecondary),
            const SizedBox(width: 4),
            Text('${replies.length} balasan',
                style: const TextStyle(
                    fontSize: 12, color: AppConstants.textSecondary)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _showReplyBottomSheet(item),
              icon: const Icon(Icons.reply, size: 14),
              label: const Text('Balas',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(
                foregroundColor: AppConstants.greenMain,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildReplyCard(Map<String, dynamic> reply) {
    // ✅ FIX: sama — gunakan 'nama_pengirim' & 'peran' bukan nested user
    final nama     = reply['nama_pengirim']?.toString() ?? '-';
    final pesan    = reply['pesan']?.toString() ?? '';
    final isMentor = reply['peran']?.toString() == 'mentor';
    final waktu    = reply['waktu']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(top: 6, left: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: isMentor
                  ? AppConstants.blue.withOpacity(0.2)
                  : AppConstants.greenMain.withOpacity(0.2),
              child: Text(
                nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isMentor ? AppConstants.blue : AppConstants.greenMain),
              ),
            ),
            const SizedBox(width: 6),
            Text(nama,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 12)),
            if (isMentor) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                    color: AppConstants.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)),
                child: const Text('Mentor',
                    style: TextStyle(
                        fontSize: 8,
                        color: AppConstants.blue,
                        fontWeight: FontWeight.w600)),
              ),
            ],
            const Spacer(),
            Text(waktu,
                style: const TextStyle(
                    fontSize: 10, color: AppConstants.textSecondary)),
          ]),
          const SizedBox(height: 4),
          Text(pesan, style: const TextStyle(fontSize: 12.5)),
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
            left: 20, right: 20, top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Balas Diskusi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Membalas ${diskusi['nama_pengirim'] ?? 'Siswa'}',
                style: const TextStyle(
                    fontSize: 13, color: AppConstants.textSecondary),
              ),
              const SizedBox(height: 10),
              // Preview pesan asli
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(diskusi['pesan']?.toString() ?? '',
                    style: const TextStyle(fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: replyCtrl,
                maxLines: 4,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Tulis balasanmu di sini...',
                  filled: true,
                  fillColor: const Color(0xFFF4F6F8),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: AppConstants.greenMain, width: 1.5)),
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
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusBtn)),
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
                              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                content: Text('Gagal: $e'),
                                backgroundColor: AppConstants.errorRed,
                              ));
                            }
                          }
                        },
                  child: sending
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Kirim Balasan',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ── Shared helpers ───────────────────────────────────────────────────────

  // ✅ FIX FOTO: resolve URL agar bisa diakses dari Android device/emulator
  // Laravel asset() kadang return 127.0.0.1 yang tidak bisa diakses device.
  // Ganti dengan IP dari AppConstants.baseUrl agar selalu benar.
  String? _resolveStorageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;
    // Jika sudah https/http dan bukan localhost, langsung pakai
    if (rawUrl.startsWith('http') &&
        !rawUrl.contains('127.0.0.1') &&
        !rawUrl.contains('localhost')) {
      return rawUrl;
    }
    // Ambil path setelah /storage/
    final idx = rawUrl.indexOf('/storage/');
    if (idx < 0) return rawUrl;
    final path   = rawUrl.substring(idx); // e.g. /storage/aktivitas/...
    // Bangun URL dari baseUrl (AppConstants.baseUrl = http://192.168.x.x:8000/api)
    final apiBase = AppConstants.baseUrl; // http://192.168.x.x:8000/api
    final host    = apiBase.replaceAll('/api', ''); // http://192.168.x.x:8000
    return '$host$path';
  }

  Widget _verifBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'disetujui':
        color = AppConstants.successGreen;
        label = '✅ Disetujui';
        break;
      case 'revisi':
        color = AppConstants.warningOrange;
        label = '📝 Revisi';
        break;
      default:
        color = AppConstants.yellow;
        label = '⏳ Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 11)),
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
              color: active ? color : color.withOpacity(0.3), width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : color, size: 18),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: active ? Colors.white : color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String msg, VoidCallback retry) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 56, color: AppConstants.errorRed),
            const SizedBox(height: 12),
            Text(msg,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppConstants.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: retry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain),
              child: const Text('Coba Lagi',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
}