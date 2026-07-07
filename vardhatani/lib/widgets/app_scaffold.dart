import 'package:flutter/material.dart';
import 'package:vardhatani/utils/constants.dart';
import 'custom_app_bar.dart';

/// AppScaffold — Scaffold wrapper konsisten untuk semua halaman VardhaTani.
///
/// Sudah include:
/// - CustomAppBar (warna, style, back button otomatis)
/// - Background warna seragam
/// - Padding halaman standar (opsional)
/// - FloatingActionButton slot (opsional)
///
/// Contoh penggunaan DASAR:
/// ```dart
/// return AppScaffold(
///   title: 'Aktivitas Budidaya',
///   body: ListView(...),
/// );
/// ```
///
/// Contoh dengan back button:
/// ```dart
/// return AppScaffold(
///   title: 'Tambah Lahan',
///   showBack: true,
///   body: Form(...),
/// );
/// ```
///
/// Contoh dengan FAB:
/// ```dart
/// return AppScaffold(
///   title: 'Daftar Kelompok',
///   fab: FloatingActionButton(...),
///   body: ListView(...),
/// );
/// ```
class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool showBack;
  final bool applyPadding;
  final List<Widget>? appBarActions;
  final Widget? fab;
  final FloatingActionButtonLocation fabLocation;
  final Color backgroundColor;
  final VoidCallback? onBack;
  final Widget? bottomNavigationBar;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showBack = false,
    this.applyPadding = false,
    this.appBarActions,
    this.fab,
    this.fabLocation = FloatingActionButtonLocation.endFloat,
    this.backgroundColor = AppConstants.bgLight,
    this.onBack,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: CustomAppBar(
        title: title,
        showBack: showBack,
        actions: appBarActions,
        onBack: onBack,
      ),
      floatingActionButton: fab,
      floatingActionButtonLocation: fabLocation,
      bottomNavigationBar: bottomNavigationBar,
      body: applyPadding
          ? Padding(
              padding: const EdgeInsets.all(AppConstants.paddingPage),
              child: body,
            )
          : body,
    );
  }
}