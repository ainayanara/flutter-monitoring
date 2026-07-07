import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import 'lahan_form_komoditas.dart';
import 'lahan_map_picker.dart';
import '../../widgets/bottom_nav_wrapper.dart';

class LahanFormIdentitasScreen extends StatefulWidget {
  const LahanFormIdentitasScreen({super.key});

  @override
  State<LahanFormIdentitasScreen> createState() =>
      _LahanFormIdentitasScreenState();
}

class _LahanFormIdentitasScreenState extends State<LahanFormIdentitasScreen> {
  final _formKey = GlobalKey<FormState>();

  final _luasCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  String _jenisLahan = 'individu';
  String _tipeLahan = 'greenhouse';
  File? _dokumentasi;

  bool _gpsLoading = false;

  @override
  void dispose() {
    _luasCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _ambilGps() async {
    setState(() => _gpsLoading = true);
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw Exception('Aktifkan GPS di perangkat');

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw Exception('Izin GPS ditolak');
      }

      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _latCtrl.text = pos.latitude.toStringAsFixed(7);
        _lngCtrl.text = pos.longitude.toStringAsFixed(7);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Lokasi GPS berhasil diambil'),
            backgroundColor: AppConstants.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ GPS gagal: $e'),
            backgroundColor: AppConstants.errorRed,
          ),
        );
      }
    }
    if (mounted) setState(() => _gpsLoading = false);
  }

  Future<void> _bukaMap() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LahanMapPicker(
          initialLat: double.tryParse(_latCtrl.text),
          initialLng: double.tryParse(_lngCtrl.text),
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _latCtrl.text = result.latitude.toStringAsFixed(7);
        _lngCtrl.text = result.longitude.toStringAsFixed(7);
      });
    }
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil dari kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _dokumentasi = File(picked.path));
    }
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;

    final lat = double.tryParse(_latCtrl.text);
    final lng = double.tryParse(_lngCtrl.text);
    final luas = double.tryParse(_luasCtrl.text);

    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tentukan lokasi lahan via GPS atau peta'),
          backgroundColor: AppConstants.warningOrange,
        ),
      );
      return;
    }
    if (luas == null || luas <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Luas tidak valid'),
          backgroundColor: AppConstants.errorRed,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LahanFormKomoditasScreen(
          tempData: {
            'tipe_lahan': _tipeLahan,
            'jenis_lahan': _jenisLahan,
            'luas': luas,
            'longitude': lng,
            'latitude': lat,
            if (_catatanCtrl.text.trim().isNotEmpty)
              'catatan_awal': _catatanCtrl.text.trim(),
          },
          dokumentasi: _dokumentasi,
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: AppConstants.textSecondary, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: AppConstants.greenMain, width: 1.5)),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(title: 'Tambah Lahan', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingPage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepper(step: 1),
            const SizedBox(height: 16),

            const Text('Identitas Lahan',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.greenDark)),
            const Text(
                'Lengkapi detail lokasi dan kondisi awal lahan',
                style: TextStyle(
                    color: AppConstants.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),

            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(AppConstants.paddingCard),
                decoration: BoxDecoration(
                    color: AppConstants.greenMain,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusCard)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Jenis Lahan'),
                    DropdownButtonFormField<String>(
                      value: _jenisLahan,
                      decoration: _dec('Pilih jenis lahan'),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                            value: 'individu', child: Text('Lahan Individu')),
                        DropdownMenuItem(
                            value: 'kelompok', child: Text('Lahan Kelompok')),
                      ],
                      onChanged: (v) =>
                          setState(() => _jenisLahan = v ?? 'individu'),
                    ),
                    const SizedBox(height: 12),

                    _label('Tipe Lahan'),
                    DropdownButtonFormField<String>(
                      value: _tipeLahan,
                      decoration: _dec('Pilih tipe lahan'),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                            value: 'greenhouse', child: Text('Greenhouse')),
                        DropdownMenuItem(
                            value: 'open_field', child: Text('Open Field')),
                      ],
                      onChanged: (v) =>
                          setState(() => _tipeLahan = v ?? 'greenhouse'),
                    ),
                    const SizedBox(height: 12),

                    _label('Lokasi Lahan'),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.\-]'))
                            ],
                            decoration: _dec('Latitude'),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Latitude wajib' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _lngCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.\-]'))
                            ],
                            decoration: _dec('Longitude'),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Longitude wajib' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            onPressed: _gpsLoading ? null : _ambilGps,
                            icon: _gpsLoading
                                ? const SizedBox(
                                    width: 14, height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.my_location, size: 16),
                            label: const Text('GPS', style: TextStyle(fontSize: 13)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            onPressed: _bukaMap,
                            icon: const Icon(Icons.map_outlined, size: 16),
                            label: const Text('Buka Peta',
                                style: TextStyle(fontSize: 13)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _label('Luas (m²)'),
                    TextFormField(
                      controller: _luasCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                      ],
                      decoration: _dec('cth: 200'),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Wajib diisi' : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(AppConstants.paddingCard),
              decoration: BoxDecoration(
                  color: AppConstants.greenMain,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusCard)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Dokumentasi (opsional)'),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10)),
                      clipBehavior: Clip.antiAlias,
                      child: _dokumentasi != null
                          ? Image.file(_dokumentasi!, fit: BoxFit.cover)
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt,
                                    size: 28,
                                    color: AppConstants.textSecondary),
                                SizedBox(height: 6),
                                Text(
                                  'Ketuk untuk ambil foto\natau pilih dari galeri',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: AppConstants.textSecondary,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _label('Catatan Awal (opsional)'),
                  TextFormField(
                    controller: _catatanCtrl,
                    maxLines: 4,
                    decoration: _dec(
                        'cth: Tanah lempung, drainase baik, pH 6.5'),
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
                                AppConstants.radiusBtn)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _next,
                      child: const Text('Lanjutkan →',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavWrapper(currentIndex: 3),
    );
  }

  Widget _buildStepper({required int step}) {
    return Row(
      children: List.generate(2, (i) {
        final active = i + 1 == step;
        final done = i + 1 < step;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: done
                      ? AppConstants.successGreen
                      : active
                          ? AppConstants.greenMain
                          : AppConstants.borderColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : Text('${i + 1}',
                          style: TextStyle(
                              color: active
                                  ? Colors.white
                                  : AppConstants.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                ),
              ),
              if (i < 1)
                Expanded(
                  child: Container(
                      height: 2,
                      color: done
                          ? AppConstants.successGreen
                          : AppConstants.borderColor),
                ),
            ],
          ),
        );
      }),
    );
  }
}