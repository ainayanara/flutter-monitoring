import 'package:flutter/material.dart';
import 'package:vardhatani/utils/constants.dart';

/// CustomBottomNav — Bottom navigation bar sesuai desain Figma VardhaTani.
///
/// Tab index Siswa:  0=Aktivitas 1=Kalender 2=Home 3=Kelola 4=SOP
/// Tab index Mentor: 0=Aktivitas 1=Proposal 2=Home 3=RAB    4=SOP
///
/// Logo tampil dengan warna aslinya (tidak di-tint).
/// Item aktif diberi background lingkaran kuning (#FFE082) sesuai Figma.
/// Home item ditampilkan menonjol dengan lingkaran hijau di tengah.
/// TIDAK ada label teks di bawah ikon.
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final bool isMentor;
  final ValueChanged<int> onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isMentor = false,
  });

  static const _siswaItems = [
    'assets/logo fitur/aktivitas.png',
    'assets/logo fitur/Calendar.png',
    'assets/logo fitur/Home.png',
    'assets/logo fitur/kelompok.png',
    'assets/logo fitur/sop.png',
  ];

  static const _mentorItems = [
    'assets/logo fitur/aktivitas.png',
    'assets/logo fitur/proposal.png',
    'assets/logo fitur/Home.png',
    'assets/logo fitur/rab.png',
    'assets/logo fitur/sop.png',
  ];

  @override
  Widget build(BuildContext context) {
    final items = isMentor ? _mentorItems : _siswaItems;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          // Tinggi lebih ringkas karena tidak ada label
          height: 58,
          child: Row(
            children: List.generate(items.length, (i) {
              return _NavItem(
                index: i,
                currentIndex: currentIndex,
                iconAsset: items[i],
                onTap: onTap,
                isHome: i == 2,
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final String iconAsset;
  final ValueChanged<int> onTap;
  final bool isHome;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.iconAsset,
    required this.onTap,
    this.isHome = false,
  });

  bool get _isActive => index == currentIndex;

  @override
  Widget build(BuildContext context) {
    // ── Tombol Home — lingkaran hijau menonjol di tengah ──────────────────────
    if (isHome) {
      return Expanded(
        child: GestureDetector(
          onTap: () => onTap(index),
          behavior: HitTestBehavior.opaque,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _isActive
                    ? AppConstants.greenMain
                    : AppConstants.greenAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.greenMain.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              // Home icon: selalu putih agar kontras di atas lingkaran hijau
              child: Image.asset(
                iconAsset,
                color: Colors.white,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
        ),
      );
    }

    // ── Item biasa — logo asli, highlight kuning saat aktif ───────────────────
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              // Highlight kuning (#FFE082) sesuai Figma saat aktif
              color: _isActive
                  ? const Color(0xFFFFE082)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(9),
            child: Image.asset(
              iconAsset,
              fit: BoxFit.contain,
              // Logo warna asli — tidak di-tint sama sekali
              // agar warna-warni logo fitur tetap tampil
              errorBuilder: (_, __, ___) => Icon(
                Icons.circle_outlined,
                color: _isActive
                    ? AppConstants.greenMain
                    : AppConstants.textSecondary,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

