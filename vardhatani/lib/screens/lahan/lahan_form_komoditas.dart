import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/komoditas.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class LahanFormKomoditasScreen extends StatefulWidget {
  final Map<String, dynamic> tempData;
  final File? dokumentasi;

  const LahanFormKomoditasScreen({
    super.key,
    required this.tempData,
    this.dokumentasi,
  });

  @override
  State<LahanFormKomoditasScreen> createState() =>
      _LahanFormKomoditasScreenState();
}

class _LahanFormKomoditasScreenState extends State<LahanFormKomoditasScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  int? _selectedKomoditasId;
  List<KomoditasModel> _komoditasList = [];

  final _dayCtrl = TextEditingController();
  final _monthCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadKomoditas();
  }

  @override
  void dispose() {
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadKomoditas() async {
    try {
      final raw = await _api.getKomoditas();
      setState(() {
        _komoditasList =
            raw
                .map((e) => KomoditasModel.fromJson(e as Map<String, dynamic>))
                .where((k) => k.id > 0)
                .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal muat komoditas: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedKomoditasId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih komoditas terlebih dahulu'),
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
      if (tanggal.day != day || tanggal.month != month) {
        throw Exception('Tanggal tidak valid');
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal tidak valid'),
          backgroundColor: AppConstants.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final payload = <String, dynamic>{
      ...widget.tempData,
      'id_komoditas': _selectedKomoditasId,
      'tanggal_mulai': tanggal.toIso8601String().split('T')[0],
    };

    payload.removeWhere((k, v) => v == null);

    try {
      await _api.createLahan(payload, dokumentasi: widget.dokumentasi);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Lahan berhasil ditambahkan!'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
        Navigator.pop(context, true);
        Navigator.pop(context, true);
      }
    } catch (e) {
      print(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal menyimpan: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }

    if (mounted) setState(() => _isSaving = false);
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppConstants.textSecondary, fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppConstants.greenLight, width: 1.5),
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
      appBar: CustomAppBar(title: 'Komoditas Lahan', showBack: true),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingPage),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStepper(step: 2),
                    const SizedBox(height: 16),

                    const Text(
                      'Komoditas Lahan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.greenDark,
                      ),
                    ),
                    const Text(
                      'Lengkapi detail tanaman untuk pendataan lahan budidaya',
                      style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Form(
                      key: _formKey,
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.paddingCard),
                        decoration: BoxDecoration(
                          color: AppConstants.greenMain,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusCard,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Komoditas'),
                            if (_komoditasList.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Belum ada komoditas. Jalankan seeder komoditas di backend.',
                                  style: TextStyle(
                                    color: AppConstants.warningOrange,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            else
                              DropdownButtonFormField<int>(
                                value: _selectedKomoditasId,
                                decoration: _dec('Silahkan isi disini'),
                                dropdownColor: Colors.white,
                                items:
                                    _komoditasList.map((k) {
                                      return DropdownMenuItem(
                                        value: k.id,
                                        child: Text(k.namaKomoditas),
                                      );
                                    }).toList(),
                                onChanged:
                                    (v) => setState(
                                      () => _selectedKomoditasId = v,
                                    ),
                                validator:
                                    (v) => v == null ? 'Pilih komoditas' : null,
                              ),
                            const SizedBox(height: 12),

                            _label('Tanggal Mulai'),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _dayCtrl,
                                    keyboardType: TextInputType.number,
                                    maxLength: 2,
                                    decoration: _dec(
                                      'DD',
                                    ).copyWith(counterText: ''),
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
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _monthCtrl,
                                    keyboardType: TextInputType.number,
                                    maxLength: 2,
                                    decoration: _dec(
                                      'MM',
                                    ).copyWith(counterText: ''),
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
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    controller: _yearCtrl,
                                    keyboardType: TextInputType.number,
                                    maxLength: 4,
                                    decoration: _dec(
                                      'YYYY',
                                    ).copyWith(counterText: ''),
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

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.greenAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusBtn,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: _isSaving ? null : _submit,
                                child:
                                    _isSaving
                                        ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                        : const Text(
                                          'Mulai',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _buildStepper({required int step}) {
    return Row(
      children: List.generate(2, (i) {
        final active = i + 1 == step;
        final done = i + 1 < step;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color:
                      done
                          ? AppConstants.successGreen
                          : active
                          ? AppConstants.greenMain
                          : AppConstants.borderColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child:
                      done
                          ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          )
                          : Text(
                            '${i + 1}',
                            style: TextStyle(
                              color:
                                  active
                                      ? Colors.white
                                      : AppConstants.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
              if (i < 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color:
                        done
                            ? AppConstants.successGreen
                            : AppConstants.borderColor,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
