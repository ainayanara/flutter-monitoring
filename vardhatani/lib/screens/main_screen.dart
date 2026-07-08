import 'package:flutter/material.dart';
import '../widgets/custom_bottom_nav.dart';
import 'dashboard/dashboard_siswa.dart';
import 'dashboard/dashboard_mentor.dart';
import 'aktivitas/aktivitas_screen.dart';
import 'kalender/kalender_screen.dart';
import 'kelompok/kelompok_list_screen.dart';
import 'sop/sop_screen.dart';
import 'mentor/mentor_aktivitas_screen.dart';
import 'mentor/mentor_proposal_screen.dart';
import 'mentor/mentor_rab_screen.dart';

class MainScreen extends StatefulWidget {
  final bool isMentor;
  const MainScreen({super.key, required this.isMentor});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 2; // Default: Home (index 2)

  // ── SCREEN UNTUK SISWA ──────────────────────────────────────────────────────
  // Index: 0=Aktivitas, 1=Kalender, 2=Home, 3=Kelompok, 4=SOP
  List<Widget> get _screensSiswa => [
    const AktivitasScreen(showBack: false),
    const KalenderScreen(showBack: false),
    const DashboardSiswaScreen(),
    KelompokListScreen(isActive: _currentIndex == 3, showBack: false),
    const SopScreen(showBack: false),
  ];

  // ── SCREEN UNTUK MENTOR ──────────────────────────────────────────────────────
  // Index: 0=Aktivitas, 1=Proposal, 2=Home, 3=RAB, 4=SOP
  List<Widget> get _screensMentor => [
    const MentorAktivitasScreen(showBack: false),
    const MentorProposalScreen(),
    const DashboardMentorScreen(),
    const MentorRabScreen(),
    const SopScreen(showBack: false),
  ];

  List<Widget> get _screens => widget.isMentor ? _screensMentor : _screensSiswa;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        isMentor: widget.isMentor,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
