import 'package:flutter/material.dart';
import 'package:vardhatani/models/rab.dart';
import 'package:vardhatani/services/api_service.dart';
import 'package:vardhatani/utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class RabFormScreen extends StatefulWidget {
  final int idProposal;
  final RabModel? existing;
  const RabFormScreen({super.key, required this.idProposal, this.existing});

  @override
  State<RabFormScreen> createState() => _RabFormScreenState();
}

class _RabFormScreenState extends State<RabFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  String _jenisBiaya = 'tetap';
  final _namaCtrl = TextEditingController();
  final _satuanCtrl = TextEditingController();
  final _volumeCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  double _total = 0;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _jenisBiaya = e.jenisBiaya;
      _namaCtrl.text = e.namaItem;
      _satuanCtrl.text = e.satuan;
      _volumeCtrl.text = e.volume.toString();
      _hargaCtrl.text = e.harga.toString();
      _total = e.total;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _satuanCtrl.dispose();
    _volumeCtrl.dispose();
    _hargaCtrl.dispose();
    super.dispose();
  }

  void _computeTotal() {
    final v = num.tryParse(_volumeCtrl.text) ?? 0;
    final h = num.tryParse(_hargaCtrl.text) ?? 0;
    setState(() => _total = (v * h).toDouble());
  }

  String _formatRupiah(num v) =>
      'Rp ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {
      'id_proposal': widget.idProposal,
      'jenis_biaya': _jenisBiaya,
      'nama_item': _namaCtrl.text.trim(),
      'satuan': _satuanCtrl.text.trim(),
      'volume': num.parse(_volumeCtrl.text),
      'harga': num.parse(_hargaCtrl.text),
    };

    try {
      if (_isEdit) {
        await _api.updateRab(widget.existing!.id, data);
      } else {
        await _api.createRab(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit ? '✅ Item RAB diperbarui' : '✅ Item RAB tersimpan',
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
            content: Text('❌ Gagal menyimpan: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  InputDecoration _dec(String hint, {String? helper}) => InputDecoration(
    hintText: hint,
    helperText: helper,
    helperMaxLines: 2,
    filled: true,
    fillColor: const Color(0xFFF4F6F8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
      borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
      borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
    ),
  );

  String? _wajib(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;
  String? _wajibAngka(String? v) {
    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
    if (num.tryParse(v) == null) return 'Harus berupa angka';
    if (num.parse(v) <= 0) return 'Harus lebih dari 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: _isEdit ? 'Edit Item RAB' : 'Tambah Item RAB',
        showBack: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.paddingPage),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppConstants.menuRabBg,
                borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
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
                      '💡 Isi satu jenis kebutuhan biaya. Total akan dihitung otomatis '
                      '(Volume × Harga) begitu kamu mengisi Volume dan Harga.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Jenis Biaya',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _jenisBiaya,
              items: const [
                DropdownMenuItem(value: 'tetap', child: Text('Tetap')),
                DropdownMenuItem(
                  value: 'tidak_tetap',
                  child: Text('Tidak Tetap'),
                ),
              ],
              onChanged: (v) => setState(() => _jenisBiaya = v ?? 'tetap'),
              decoration: _dec(
                'Pilih jenis biaya',
                helper:
                    'Tetap: tidak berubah walau jumlah produksi berubah (mis. sewa lahan). '
                    'Tidak Tetap: mengikuti jumlah produksi (mis. pupuk, bibit).',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Nama Item',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _namaCtrl,
              decoration: _dec('cth: Pupuk NPK'),
              validator: _wajib,
            ),
            const SizedBox(height: 14),
            const Text(
              'Satuan',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _satuanCtrl,
              decoration: _dec('cth: karung, kg, unit'),
              validator: _wajib,
            ),
            const SizedBox(height: 14),
            const Text(
              'Volume',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _volumeCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _dec('cth: 5'),
              onChanged: (_) => _computeTotal(),
              validator: _wajibAngka,
            ),
            const SizedBox(height: 14),
            const Text(
              'Harga per Satuan (Rp)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _hargaCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _dec('cth: 25000'),
              onChanged: (_) => _computeTotal(),
              validator: _wajibAngka,
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppConstants.greenDark,
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Item Ini',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  Text(
                    _formatRupiah(_total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.greenMain,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saving ? null : _save,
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
                        : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Simpan',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
              ),
            ),
          ],
        ),
      ),
      // ✅ TAMBAHKAN BOTTOM NAV
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }
}
