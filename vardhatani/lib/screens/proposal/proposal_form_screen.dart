import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/proposal.dart';
import '../../models/kelompok.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/json_utils.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class ProposalFormScreen extends StatefulWidget {
  final ProposalModel? existing;
  const ProposalFormScreen({super.key, this.existing});

  @override
  State<ProposalFormScreen> createState() => _ProposalFormScreenState();
}

class _ProposalFormScreenState extends State<ProposalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  int? _selectedKelompokId;
  List<KelompokModel> _kelompokList = [];
  bool _loadingKelompok = true;
  bool _saving = false;

  final _judulCtrl = TextEditingController();
  final _luasCtrl = TextEditingController();
  final _populasiCtrl = TextEditingController();
  final _namaTanamanCtrl = TextEditingController();
  final _latarCtrl = TextEditingController();
  final _tujuanCtrl = TextEditingController();
  final _waktuCtrl = TextEditingController();
  final _rencanCtrl = TextEditingController();
  final _panenPerPohonCtrl = TextEditingController();
  final _totalPanenCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  final _jarakCtrl = TextEditingController();
  final _periodeCtrl = TextEditingController();
  final _kesimpulanCtrl = TextEditingController();

  final List<bool> _expanded = [true, false, false, false, false];

  @override
  void initState() {
    super.initState();
    _loadKelompok();
    _prefill();
  }

  @override
  void dispose() {
    for (final c in [
      _judulCtrl,
      _luasCtrl,
      _populasiCtrl,
      _namaTanamanCtrl,
      _latarCtrl,
      _tujuanCtrl,
      _waktuCtrl,
      _rencanCtrl,
      _panenPerPohonCtrl,
      _totalPanenCtrl,
      _hargaCtrl,
      _jarakCtrl,
      _periodeCtrl,
      _kesimpulanCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _prefill() {
    final p = widget.existing;
    if (p == null) return;
    _judulCtrl.text = p.judul;
    _luasCtrl.text = p.luasLahan.toString();
    _populasiCtrl.text = p.jumlahPopulasi.toString();
    _namaTanamanCtrl.text = p.namaTanaman;
    _latarCtrl.text = p.latarBelakang;
    _tujuanCtrl.text = p.maksudTujuan;
    _waktuCtrl.text = p.waktuTempat;
    _rencanCtrl.text = p.rencanaPenelitian;
    _panenPerPohonCtrl.text = p.perkiraanPanenPerPohon?.toString() ?? '';
    _totalPanenCtrl.text = p.totalPanenKg.toString();
    _hargaCtrl.text = p.hargaSatuan.toString();
    _jarakCtrl.text = p.jarakTanam ?? '';
    _periodeCtrl.text = p.masaPeriodeTanam ?? '';
    _kesimpulanCtrl.text = p.kesimpulanAnalisis ?? '';
    _selectedKelompokId = p.idKelompok;
  }

  Future<void> _loadKelompok() async {
    try {
      final raw = await _api.getKelompok();
      setState(() {
        _kelompokList =
            JsonUtils.asMapList(
              raw,
            ).map((j) => KelompokModel.fromJson(j)).toList();
        _loadingKelompok = false;
      });
    } catch (e) {
      setState(() => _loadingKelompok = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal memuat kelompok: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _save({required bool submitLangsung}) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        for (int i = 0; i < _expanded.length; i++) {
          _expanded[i] = true;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ada kolom yang belum diisi. Periksa semua BAB.'),
          backgroundColor: AppConstants.errorRed,
        ),
      );
      return;
    }
    if (_selectedKelompokId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kelompok terlebih dahulu'),
          backgroundColor: AppConstants.warningOrange,
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final data = {
      'id_kelompok': _selectedKelompokId,
      'judul': _judulCtrl.text,
      'luas_lahan': double.parse(_luasCtrl.text),
      'jumlah_populasi': int.parse(_populasiCtrl.text),
      'nama_tanaman': _namaTanamanCtrl.text,
      'latar_belakang': _latarCtrl.text,
      'maksud_tujuan': _tujuanCtrl.text,
      'waktu_tempat': _waktuCtrl.text,
      'rencana_penelitian': _rencanCtrl.text,
      'total_panen_kg': double.parse(_totalPanenCtrl.text),
      'harga_satuan': double.parse(_hargaCtrl.text),
      if (_panenPerPohonCtrl.text.isNotEmpty)
        'perkiraan_panen_per_pohon': double.parse(_panenPerPohonCtrl.text),
      if (_jarakCtrl.text.isNotEmpty) 'jarak_tanam': _jarakCtrl.text,
      if (_periodeCtrl.text.isNotEmpty) 'masa_periode_tanam': _periodeCtrl.text,
      if (_kesimpulanCtrl.text.isNotEmpty)
        'kesimpulan_analisis': _kesimpulanCtrl.text,
    };

    try {
      int proposalId;
      if (widget.existing != null) {
        await _api.updateProposal(widget.existing!.id, data);
        proposalId = widget.existing!.id;
      } else {
        final res = await _api.createProposal(data);
        proposalId = (res['data'] as Map<String, dynamic>)['id'] as int;
      }

      if (submitLangsung) {
        await _api.submitProposal(proposalId);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              submitLangsung
                  ? '✅ Proposal berhasil dikirim ke mentor!'
                  : '✅ Proposal disimpan sebagai draft.',
            ),
            backgroundColor: AppConstants.successGreen,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }

    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      // ✅ AppBar sesuai form aktivitas
      appBar: CustomAppBar(
        title: isEdit ? 'Edit Proposal' : 'Buat Proposal',
        showBack: true,
      ),
      body:
          _loadingKelompok
              ? const Center(child: CircularProgressIndicator())
              : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppConstants.paddingPage),
                  children: [
                    Text(
                      '📋 ${isEdit ? 'Edit' : 'Buat'} Proposal Budidaya',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.greenDark,
                      ),
                    ),
                    const Text(
                      'Lengkapi rencana kegiatanmu untuk ditinjau oleh Mentor',
                      style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Judul & Kelompok ──────────────────────────────────
                    _fieldLabel('Judul Proposal'),
                    TextFormField(
                      controller: _judulCtrl,
                      decoration: _dec('Masukkan judul proposal'),
                      validator: _wajib,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 10),

                    _fieldLabel('Kelompok'),
                    if (_kelompokList.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppConstants.warningOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '⚠️ Anda belum memiliki kelompok. Buat kelompok terlebih dahulu.',
                          style: TextStyle(color: AppConstants.warningOrange),
                        ),
                      )
                    else
                      DropdownButtonFormField<int>(
                        value: _selectedKelompokId,
                        decoration: _dec('Pilih kelompok'),
                        items:
                            _kelompokList.map((k) {
                              return DropdownMenuItem(
                                value: k.id,
                                child: Text(
                                  k.namaKelompok,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                        onChanged:
                            (v) => setState(() => _selectedKelompokId = v),
                        validator: (v) => v == null ? 'Pilih kelompok' : null,
                      ),
                    const SizedBox(height: 16),

                    // ── Accordion BABs ────────────────────────────────────
                    _accordion(
                      index: 0,
                      title: 'BAB I PENDAHULUAN',
                      hint: 'Berisi latar belakang mengapa usaha ini dilakukan',
                      child: Column(
                        children: [
                          _field(
                            'Luas Lahan (m²)',
                            'cth: 200',
                            ctrl: _luasCtrl,
                            keyboard: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.]'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Jumlah Populasi (tanaman)',
                            'cth: 500',
                            ctrl: _populasiCtrl,
                            keyboard: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Latar Belakang',
                            'Tuliskan alasan mengapa kamu memilih usaha ini...',
                            ctrl: _latarCtrl,
                            maxLines: 5,
                          ),
                        ],
                      ),
                    ),

                    _accordion(
                      index: 1,
                      title: 'BAB II MAKSUD & TUJUAN',
                      hint: 'Apa yang ingin dicapai dari usaha ini',
                      child: _field(
                        'Maksud dan Tujuan',
                        'Tuliskan maksud dan tujuan dilakukannya usaha budidaya ini...',
                        ctrl: _tujuanCtrl,
                        maxLines: 5,
                      ),
                    ),

                    _accordion(
                      index: 2,
                      title: 'BAB III WAKTU & TEMPAT',
                      hint: 'Kapan dan di mana kegiatan dilaksanakan',
                      child: _field(
                        'Waktu dan Tempat',
                        'cth: Bulan April – Juli 2026, di lahan greenhouse Desa ...',
                        ctrl: _waktuCtrl,
                        maxLines: 3,
                      ),
                    ),

                    _accordion(
                      index: 3,
                      title: 'BAB IV RENCANA PENELITIAN',
                      hint: 'Metode, jadwal, dan rencana kerja kegiatan',
                      child: Column(
                        children: [
                          _field(
                            'Nama Tanaman',
                            'cth: Tomat Servo F1',
                            ctrl: _namaTanamanCtrl,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Jarak Tanam',
                            'cth: 60 x 40 cm (opsional)',
                            ctrl: _jarakCtrl,
                            required: false,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Masa Periode Tanam',
                            'cth: 90 hari (opsional)',
                            ctrl: _periodeCtrl,
                            required: false,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Rencana Penelitian / Kegiatan',
                            'Jelaskan tahapan kegiatan yang akan dilakukan...',
                            ctrl: _rencanCtrl,
                            maxLines: 5,
                          ),
                        ],
                      ),
                    ),

                    _accordion(
                      index: 4,
                      title: 'BAB V ANALISIS USAHA',
                      hint:
                          'Perkiraan hasil panen, harga, dan kalkulasi keuntungan',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _field(
                            'Perkiraan Panen per Pohon (kg)',
                            'cth: 2.5 (opsional)',
                            ctrl: _panenPerPohonCtrl,
                            keyboard: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.]'),
                              ),
                            ],
                            required: false,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Total Panen (kg)',
                            'cth: 4000',
                            ctrl: _totalPanenCtrl,
                            keyboard: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.]'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Harga Satuan (Rp/kg)',
                            'cth: 1200',
                            ctrl: _hargaCtrl,
                            keyboard: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[\d.]'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _field(
                            'Kesimpulan Analisis (opsional)',
                            'Tuliskan ringkasan potensi keuntungan dari usaha ini...',
                            ctrl: _kesimpulanCtrl,
                            maxLines: 3,
                            required: false,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppConstants.menuRabBg,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusBtn,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppConstants.menuRabIcon,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    '💡 Detail biaya (RAB) bisa diisi setelah proposal disimpan melalui fitur RAB.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Tombol ────────────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                _saving
                                    ? null
                                    : () => _save(submitLangsung: false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppConstants.greenMain,
                              side: const BorderSide(
                                color: AppConstants.greenMain,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusBtn,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              '💾 Simpan Draft',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                _saving
                                    ? null
                                    : () => _save(submitLangsung: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.greenMain,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusBtn,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child:
                                _saving
                                    ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Text(
                                      '📤 Kirim ke Mentor',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _accordion({
    required int index,
    required String title,
    required String hint,
    required Widget child,
  }) {
    final isOpen = _expanded[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppConstants.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(
          color: isOpen ? AppConstants.greenMain : AppConstants.borderColor,
          width: isOpen ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded[index] = !_expanded[index]),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isOpen ? AppConstants.greenMain : Colors.transparent,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(AppConstants.radiusCard - 1),
                  bottom:
                      isOpen
                          ? Radius.zero
                          : const Radius.circular(AppConstants.radiusCard - 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color:
                                isOpen
                                    ? Colors.white
                                    : AppConstants.textPrimary,
                          ),
                        ),
                        if (!isOpen)
                          Text(
                            hint,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    isOpen
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: isOpen ? Colors.white : AppConstants.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (isOpen)
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              child: child,
            ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppConstants.textPrimary,
      ),
    ),
  );

  Widget _field(
    String label,
    String hint, {
    required TextEditingController ctrl,
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool required = true,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppConstants.textSecondary,
        ),
      ),
      const SizedBox(height: 4),
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboard,
        inputFormatters: inputFormatters,
        textCapitalization:
            maxLines > 1
                ? TextCapitalization.sentences
                : TextCapitalization.none,
        decoration: _dec(hint),
        validator: required ? _wajib : null,
      ),
    ],
  );

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppConstants.textSecondary, fontSize: 13),
    filled: true,
    fillColor: const Color(0xFFF4F6F8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
      borderSide: const BorderSide(color: AppConstants.greenMain, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
      borderSide: const BorderSide(color: AppConstants.errorRed, width: 1),
    ),
  );

  String? _wajib(String? v) =>
      v == null || v.trim().isEmpty ? 'Kolom ini wajib diisi' : null;
}
