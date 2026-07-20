import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Utility untuk menampilkan foto dari storage Laravel secara benar
/// di semua device (emulator, fisik, iOS, Android).
///
/// Masalah: Laravel asset('storage/...') kadang return 127.0.0.1 atau
/// localhost yang tidak bisa diakses device. Kita replace hostname
/// dengan IP dari AppConstants.baseUrl agar selalu dapat diakses.
class ImageHelper {
  ImageHelper._();

  /// Konversi URL storage dari Laravel ke URL yang bisa diakses device.
  ///
  /// Contoh:
  /// Input:  http://127.0.0.1:8000/storage/aktivitas/dokumentasi/foto.jpg
  /// Output: http://192.168.1.5:8000/storage/aktivitas/dokumentasi/foto.jpg
  static String? resolveUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;

    // Sudah berupa URL publik (bukan localhost) → langsung pakai
    if (rawUrl.startsWith('http') &&
        !rawUrl.contains('127.0.0.1') &&
        !rawUrl.contains('localhost') &&
        !rawUrl.contains('10.0.2.2')) {
      return rawUrl;
    }

    // Ambil path setelah /storage/
    final idx = rawUrl.indexOf('/storage/');
    if (idx < 0) {
      // Mungkin hanya path relatif: 'aktivitas/dokumentasi/xxx.jpg'
      final host = AppConstants.baseUrl.replaceAll('/api', '');
      return '$host/storage/$rawUrl';
    }

    final path = rawUrl.substring(idx); // /storage/aktivitas/...
    final host = AppConstants.baseUrl.replaceAll('/api', '');
    return '$host$path';
  }

  /// Widget foto dengan loading, error handler, dan placeholder.
  static Widget networkImage({
    required String? url,
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
    Widget? placeholder,
  }) {
    final resolved = resolveUrl(url);

    if (resolved == null) {
      return placeholder ?? _defaultPlaceholder(height, width);
    }

    final img = Image.network(
      resolved,
      height: height,
      width: width ?? double.infinity,
      fit: fit,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : SizedBox(
              height: height ?? 120,
              width: width ?? double.infinity,
              child: const Center(child: CircularProgressIndicator()),
            ),
      errorBuilder: (_, __, ___) => _errorPlaceholder(height, width),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius, child: img);
    }
    return img;
  }

  static Widget _defaultPlaceholder(double? h, double? w) => Container(
        height: h ?? 100,
        width: w ?? double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, color: Color(0xFFB0B0B0), size: 32),
            SizedBox(height: 4),
            Text('Belum ada foto',
                style: TextStyle(
                    color: Color(0xFFB0B0B0), fontSize: 12)),
          ],
        ),
      );

  static Widget _errorPlaceholder(double? h, double? w) => Container(
        height: h ?? 60,
        width: w ?? double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined,
                color: Color(0xFFB0B0B0), size: 20),
            SizedBox(width: 6),
            Text('Foto tidak tersedia',
                style: TextStyle(
                    color: Color(0xFFB0B0B0), fontSize: 12)),
          ],
        ),
      );
}