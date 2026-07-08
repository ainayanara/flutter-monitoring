import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/kelompok.dart';
import '../../models/diskusi.dart';
import '../../models/progress_item.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';

class KelompokDetailScreen extends StatefulWidget {
  final int kelompokId;
  const KelompokDetailScreen({super.key, required this.kelompokId});

  @override
  State<KelompokDetailScreen> createState() => _KelompokDetailScreenState();
}

class _KelompokDetailScreenState extends State<KelompokDetailScreen> {
  final ApiService _apiService = ApiService();

  KelompokModel? _kelompok;
  List<DiskusiModel> _diskusiList = [];
  List<ProgressItem> _progressList = [];

  bool _isLoading = true;
  String? _errorMessage;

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
      final kelompokData = await _apiService.getKelompokById(widget.kelompokId);
      final progressData = await _apiService.getKelompokProgress(
        widget.kelompokId,
      );
      final diskusiData = await _apiService.getDiskusi(
        idKelompok: widget.kelompokId,
      );

      setState(() {
        _kelompok = KelompokModel.fromJson(kelompokData);
        _progressList =
            progressData
                .map((p) => ProgressItem.fromJson(p as Map<String, dynamic>))
                .toList();
        _diskusiList =
            diskusiData
                .map((d) => DiskusiModel.fromJson(d as Map<String, dynamic>))
                .toList();
      });
    } catch (e) {
      setState(() => _errorMessage = _clean(e));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadDiskusiOnly() async {
    try {
      final raw = await _apiService.getDiskusi(idKelompok: widget.kelompokId);
      setState(() {
        _diskusiList =
            raw
                .map((d) => DiskusiModel.fromJson(d as Map<String, dynamic>))
                .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal refresh diskusi: ${_clean(e)}')),
        );
      }
    }
  }

  String _clean(Object e) {
    final s = e.toString();
    return s.startsWith('Exception: ') ? s.substring(11) : s;
  }

  // ── FIX: Ajukan Pertanyaan → Bottom Sheet (bukan halaman baru) ────────────
  void _showFormAjukan() {
    final judulCtrl = TextEditingController();
    final pesanCtrl = TextEditingController();
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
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
                    'Ajukan Pertanyaan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Semua anggota kelompok dan mentor dapat membantu menjawab.',
                    style: TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Judul (opsional)
                  TextField(
                    controller: judulCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Judul (opsional)',
                      hintText: 'cth: Masalah daun menguning',
                      filled: true,
                      fillColor: const Color(0xFFF4F6F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Pesan (wajib)
                  TextField(
                    controller: pesanCtrl,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Pertanyaan *',
                      hintText: 'Tuliskan pertanyaan atau masalahmu di sini...',
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: const Color(0xFFF4F6F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.greenMain,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed:
                          sending
                              ? null
                              : () async {
                                if (pesanCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Pertanyaan tidak boleh kosong',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setModal(() => sending = true);
                                try {
                                  await _apiService.createDiskusi(
                                    idKelompok: widget.kelompokId,
                                    judul:
                                        judulCtrl.text.trim().isEmpty
                                            ? null
                                            : judulCtrl.text.trim(),
                                    pesan: pesanCtrl.text.trim(),
                                  );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  await _loadDiskusiOnly();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✓ Pertanyaan terkirim'),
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
                                        content: Text('Gagal: ${_clean(e)}'),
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
                              : const Text(
                                'Kirim Pertanyaan',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── FIX: Jawab → Bottom Sheet (bukan halaman baru) ───────────────────────
  void _showFormJawab(DiskusiModel diskusi) {
    final pesanCtrl = TextEditingController();
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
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
                    'Tulis Jawaban',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // Tampilkan konteks pertanyaan yang dijawab
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppConstants.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Membalas ${diskusi.namaPengirim}:',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppConstants.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          diskusi.pesan,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppConstants.textPrimary,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Input jawaban
                  TextField(
                    controller: pesanCtrl,
                    maxLines: 4,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Tuliskan jawabanmu di sini...',
                      alignLabelWithHint: true,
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
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.greenMain,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed:
                          sending
                              ? null
                              : () async {
                                if (pesanCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Jawaban tidak boleh kosong',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setModal(() => sending = true);
                                try {
                                  await _apiService.replyDiskusi(
                                    diskusi.id,
                                    pesanCtrl.text.trim(),
                                  );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  await _loadDiskusiOnly();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✓ Jawaban terkirim'),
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
                                        content: Text('Gagal: ${_clean(e)}'),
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
                              : const Text(
                                'Kirim Jawaban',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Kelompok', showBack: true),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? _buildErrorState()
              : RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.paddingPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Di halaman ini kamu dapat melihat kelompok, '
                        'anggota, serta progres kegiatan budidaya.',
                        style: TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildCardKelompok(),
                      const SizedBox(height: 16),
                      _buildProgressKelompok(),
                      const SizedBox(height: 16),
                      _buildRuangDiskusi(),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────

  Widget _buildErrorState() => ListView(
    padding: const EdgeInsets.all(AppConstants.paddingPage),
    children: [
      const SizedBox(height: 40),
      Icon(Icons.error_outline, size: 56, color: Colors.grey.shade400),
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

  // ── Card Kelompok ─────────────────────────────────────────────────────────

  Widget _buildCardKelompok() {
    final k = _kelompok!;
    final progress = (k.progressPersen.clamp(0, 100)) / 100.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppConstants.greenMain, AppConstants.greenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.eco, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.namaKelompok.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Komoditas: ${k.namaKomoditas ?? '-'}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Umur Tanam: ${k.umurTanam} Hari',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Tipe Lahan: ${k.labelTipeLahan}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withAlpha(60),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${k.progressPersen}%',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              if (k.statusBudidaya != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    k.statusBudidaya!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppConstants.greenDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),
          Row(
            children: [
              const Icon(
                Icons.supervisor_account,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Mentor: ${k.namaMentor ?? '-'}',
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.group, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                '${k.jumlahAnggota} anggota'
                '${k.namaKetua != null ? ' • Ketua: ${k.namaKetua}' : ''}',
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
              ),
            ],
          ),
          if (k.anggota != null && k.anggota!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  k.anggota!.map((a) {
                    return Chip(
                      backgroundColor: Colors.white.withAlpha(35),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      labelPadding: const EdgeInsets.only(left: 2, right: 4),

                      avatar: CircleAvatar(
                        radius: 10,
                        backgroundColor: AppConstants.greenDark.withAlpha(35),
                        child: Text(
                          a.namaLengkap.isNotEmpty
                              ? a.namaLengkap[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppConstants.greenDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      label: Text(
                        a.isKetua ? '${a.namaLengkap} (Ketua)' : a.namaLengkap,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppConstants.greenDark,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ── Progress Kelompok ─────────────────────────────────────────────────────

  Widget _buildProgressKelompok() {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Progres Kelompok',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                'Aktivitas anggota kelompokmu',
                style: TextStyle(
                  fontSize: 11,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_progressList.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada progres yang berjalan!',
                  style: TextStyle(
                    color: AppConstants.errorRed,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            ..._progressList
                .take(10)
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppConstants.greenMain.withAlpha(30),
                          child: Text(
                            p.inisial,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.greenMain,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                p.kegiatan ?? p.faseBudidaya ?? '-',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppConstants.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          p.waktuSingkat,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  // ── Ruang Diskusi ─────────────────────────────────────────────────────────

  Widget _buildRuangDiskusi() {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ruang Diskusi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Semua anggota & mentor dapat membantu menjawab.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // FIX: tap → showModalBottomSheet, bukan Navigator.push
              ElevatedButton.icon(
                onPressed: _showFormAjukan,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Tanya'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_diskusiList.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.forum_outlined,
                      size: 40,
                      color: AppConstants.textSecondary,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada diskusi.\nAjukan pertanyaan pertama!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppConstants.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._diskusiList.map((d) => _buildDiskusiCard(d)),
        ],
      ),
    );
  }

  // ── Card tiap diskusi ─────────────────────────────────────────────────────

  Widget _buildDiskusiCard(DiskusiModel diskusi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar + nama + waktu
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor:
                    diskusi.isDariMentor
                        ? AppConstants.greenAccent.withAlpha(40)
                        : AppConstants.greenMain.withAlpha(40),
                child: Text(
                  diskusi.inisial,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:
                        diskusi.isDariMentor
                            ? AppConstants.greenAccent
                            : AppConstants.greenMain,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      diskusi.namaPengirim,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    if (diskusi.isDariMentor) ...[
                      const SizedBox(width: 6),
                      _mentorBadge(),
                    ],
                  ],
                ),
              ),
              Text(
                diskusi.waktuRelatif ?? '',
                style: TextStyle(
                  fontSize: 11,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Pesan
          Text(diskusi.pesan, style: const TextStyle(fontSize: 13.5)),

          // Replies
          if (diskusi.replies.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...diskusi.replies.map(
              (reply) => Container(
                margin: const EdgeInsets.only(top: 6, left: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor:
                              reply.isDariMentor
                                  ? AppConstants.greenAccent.withAlpha(40)
                                  : AppConstants.greenMain.withAlpha(40),
                          child: Text(
                            reply.inisial,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color:
                                  reply.isDariMentor
                                      ? AppConstants.greenAccent
                                      : AppConstants.greenMain,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          reply.namaPengirim,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        if (reply.isDariMentor) ...[
                          const SizedBox(width: 6),
                          _mentorBadge(small: true),
                        ],
                        const Spacer(),
                        Text(
                          reply.waktuRelatif ?? '',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(reply.pesan, style: const TextStyle(fontSize: 12.5)),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),
          // FIX: Jawab → showModalBottomSheet, bukan Navigator.push
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showFormJawab(diskusi),
              icon: const Icon(
                Icons.reply,
                size: 16,
                color: AppConstants.greenMain,
              ),
              label: const Text(
                'Jawab',
                style: TextStyle(
                  color: AppConstants.greenMain,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                backgroundColor: AppConstants.greenMain.withOpacity(0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mentorBadge({bool small = false}) => Container(
    padding: EdgeInsets.symmetric(horizontal: small ? 5 : 6, vertical: 1),
    decoration: BoxDecoration(
      color: AppConstants.greenAccent.withAlpha(30),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      'Mentor',
      style: TextStyle(
        fontSize: small ? 9 : 9.5,
        color: AppConstants.greenMain,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
