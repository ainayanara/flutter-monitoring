import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/lahan.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class KalenderForm extends StatefulWidget {
  const KalenderForm({super.key});

  @override
  State<KalenderForm> createState() => _KalenderFormState();
}

class _KalenderFormState extends State<KalenderForm> {
  final ApiService api = ApiService();
  final _formKey = GlobalKey<FormState>();

  final _tahapanCtrl = TextEditingController();
  final _kegiatanCtrl = TextEditingController();
  final _dayCtrl = TextEditingController();
  final _monthCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();

  List<LahanModel> _lahanOptions = [];
  LahanModel? _selectedLahan;
  bool _loadingLahan = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadLahan();
  }

  @override
  void dispose() {
    _tahapanCtrl.dispose();
    _kegiatanCtrl.dispose();
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLahan() async {
    try {
      final raw = await api.getLahan();
      setState(() {
        _lahanOptions =
            raw
                .map((e) => LahanModel.fromJson(e as Map<String, dynamic>))
                .toList();
        _loadingLahan = false;
      });
    } catch (e) {
      setState(() => _loadingLahan = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat lahan: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLahan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih lahan terlebih dahulu'),
          backgroundColor: AppConstants.warningOrange,
        ),
      );
      return;
    }

    final day = int.tryParse(_dayCtrl.text);
    final month = int.tryParse(_monthCtrl.text);
    final year = int.tryParse(_yearCtrl.text);

    if (day == null || month == null || year == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal tidak valid'),
          backgroundColor: AppConstants.errorRed,
        ),
      );
      return;
    }

    DateTime tanggal;
    try {
      tanggal = DateTime(year, month, day);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal tidak valid'),
          backgroundColor: AppConstants.errorRed,
        ),
      );
      return;
    }

    final tglStr = tanggal.toIso8601String().split('T')[0];

    final data = {
      'id_lahan': _selectedLahan!.id,
      'nama_tahapan': _tahapanCtrl.text.trim(),
      'nama_kegiatan': _kegiatanCtrl.text.trim(),
      'tanggal_mulai': tglStr,
    };

    setState(() => _saving = true);
    try {
      await api.createKalender(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Jadwal berhasil ditambahkan'),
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
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white.withOpacity(0.9),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppConstants.greenMain, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Tambah Jadwal', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📅 Tambahkan jadwal budidaya baru',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Isi informasi di bawah untuk mencatat jadwal kegiatan budidaya',
              style: TextStyle(fontSize: 13, color: AppConstants.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppConstants.greenMain, AppConstants.greenDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Lahan ──────────────────────────────────────────────────
                    const Text(
                      'Lahan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _loadingLahan
                        ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: LinearProgressIndicator(color: Colors.white),
                        )
                        : DropdownButtonFormField<LahanModel>(
                          value: _selectedLahan,
                          decoration: _dec('Pilih Lahan'),
                          items:
                              _lahanOptions
                                  .map<DropdownMenuItem<LahanModel>>(
                                    (l) => DropdownMenuItem<LahanModel>(
                                      value: l,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            // ✅ PAKAI displayName
                                            l.displayName,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: AppConstants.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            // ✅ PAKAI labelTipe
                                            l.labelTipe,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppConstants.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setState(() => _selectedLahan = v),
                          validator: (v) => v == null ? 'Pilih lahan' : null,
                          style: const TextStyle(color: Colors.black),
                          dropdownColor: Colors.white,
                        ),
                    const SizedBox(height: 14),

                    // ── Tahapan ────────────────────────────────────────────────
                    const Text(
                      'Tahapan Budidaya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _tahapanCtrl,
                      style: const TextStyle(color: Colors.black),
                      decoration: _dec(
                        'cth: Persiapan Lahan',
                        hint: 'Masukkan tahapan budidaya',
                      ),
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                    ),
                    const SizedBox(height: 14),

                    // ── Kegiatan ───────────────────────────────────────────────
                    const Text(
                      'Kegiatan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _kegiatanCtrl,
                      style: const TextStyle(color: Colors.black),
                      decoration: _dec(
                        'cth: Membersihkan gulma',
                        hint: 'Masukkan nama kegiatan',
                      ),
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Wajib diisi'
                                  : null,
                    ),
                    const SizedBox(height: 14),

                    // ── Tanggal ────────────────────────────────────────────────
                    const Text(
                      'Tanggal Mulai',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dayCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            style: const TextStyle(color: Colors.black),
                            decoration: _dec('DD').copyWith(counterText: ''),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator:
                                (v) =>
                                    v == null || v.isEmpty
                                        ? 'Tanggal harus diisi'
                                        : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '/',
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _monthCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            style: const TextStyle(color: Colors.black),
                            decoration: _dec('MM').copyWith(counterText: ''),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator:
                                (v) =>
                                    v == null || v.isEmpty
                                        ? 'Bulan harus diisi'
                                        : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '/',
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _yearCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            style: const TextStyle(color: Colors.black),
                            decoration: _dec('YYYY').copyWith(counterText: ''),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator:
                                (v) =>
                                    v == null || v.isEmpty
                                        ? 'Tahun harus diisi'
                                        : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Tombol Simpan ──────────────────────────────────────────
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppConstants.greenMain,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 2,
                        ),
                        onPressed: _saving ? null : _save,
                        child:
                            _saving
                                ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppConstants.greenMain,
                                  ),
                                )
                                : const Text(
                                  'Simpan Jadwal',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 1),
    );
  }
}
