import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vardhatani/utils/constants.dart';

// Auth & onboarding
import 'screens/splashscreen.dart';
import 'screens/onboarding.dart';
import 'screens/login.dart';
import 'screens/signup.dart';
import 'screens/main_screen.dart';
import 'screens/profile/profile_screen.dart';

// Aktivitas
import 'screens/aktivitas/aktivitas_screen.dart';

// Kalender
import 'screens/kalender/kalender_screen.dart';

// Kelompok
import 'screens/kelompok/kelompok_list_screen.dart';
import 'screens/kelompok/kelompok_detail_screen.dart';
import 'screens/kelompok/kelompok_form_screen.dart';
import 'screens/kelompok/kelompok_tersedia_screen.dart';

// Lahan — LahanDetailScreen butuh LahanModel, tidak bisa lewat named route biasa
import 'screens/lahan/lahan_list_screen.dart';
import 'screens/lahan/lahan_form_identitas.dart';

// Proposal
import 'screens/proposal/proposal_list_screen.dart';
import 'screens/proposal/proposal_detail_screen.dart';
import 'screens/proposal/proposal_form_screen.dart';

// RAB
import 'screens/rab/rab_list_screen.dart';

// SOP
import 'screens/sop/sop_screen.dart';

// Mentor
import 'screens/mentor/mentor_aktivitas_screen.dart';
import 'screens/mentor/mentor_proposal_screen.dart';
import 'screens/mentor/mentor_rab_screen.dart';
import 'screens/mentor/mentor_forum_screen.dart';

void main() => runApp(const VardhaTaniApp());

class VardhaTaniApp extends StatelessWidget {
  const VardhaTaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VardhaTani',

      theme: ThemeData(
        useMaterial3: false,
        textTheme: GoogleFonts.jostTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.greenMain,
          primary: AppConstants.greenMain,
          secondary: AppConstants.greenAccent,
          tertiary: AppConstants.greenLight,
        ),
        scaffoldBackgroundColor: AppConstants.bgLight,
        appBarTheme: const AppBarTheme(
          foregroundColor: Colors.white,
          backgroundColor: AppConstants.greenMain,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.greenMain,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
            ),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: AppConstants.greenMain,
          unselectedItemColor: AppConstants.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 12,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 11,
          ),
        ),
      ),

      initialRoute: '/',

      routes: {
        // ── Auth & Onboarding ────────────────────────────────────────────────
        '/': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),

        // ── Dashboard (via MainScreen wrapper dengan BottomNav) ──────────────
        '/dashboard-siswa': (_) => const MainScreen(isMentor: false),
        '/dashboard-mentor': (_) => const MainScreen(isMentor: true),

        // ── Profile ──────────────────────────────────────────────────────────
        '/profil': (_) => const ProfileScreen(),

        // ── Aktivitas ────────────────────────────────────────────────────────
        // AktivitasFormScreen dihapus dari sini — butuh argumen idLahan,
        // gunakan Navigator.push langsung dari AktivitasScreen.
        '/aktivitas': (_) => const AktivitasScreen(showBack: true),

        // ── Kalender ─────────────────────────────────────────────────────────
        // KalenderForm dihapus — butuh argumen, gunakan Navigator.push.
        '/kalender': (_) => const KalenderScreen(showBack: true),

        // ── Kelompok ─────────────────────────────────────────────────────────
        // KelompokDetailScreen butuh kelompokId int → onGenerateRoute.
        '/kelompok': (_) => const KelompokListScreen(showBack: true),
        '/kelompok/form': (_) => const KelompokFormScreen(),
        '/kelompok/tersedia': (_) => const KelompokTersediaScreen(),

        // ── Lahan ────────────────────────────────────────────────────────────
        // LahanDetailScreen butuh LahanModel object → onGenerateRoute.
        // LahanFormKomoditasScreen dipanggil dari LahanFormIdentitasScreen.
        '/lahan': (_) => const LahanListScreen(),
        '/lahan/form': (_) => const LahanFormIdentitasScreen(),

        // ── Proposal ─────────────────────────────────────────────────────────
        // ProposalDetailScreen butuh proposalId int → onGenerateRoute.
        '/proposal': (_) => const ProposalListScreen(),
        '/proposal/form': (_) => const ProposalFormScreen(),

        // ── RAB ──────────────────────────────────────────────────────────────
        // RabFormScreen butuh idProposal (required) → onGenerateRoute.
        // RabListScreen tanpa argumen = tampilan pilih proposal sendiri.
        '/rab': (_) => const RabListScreen(),

        // ── SOP ──────────────────────────────────────────────────────────────
        '/sop': (_) => const SopScreen(showBack: true),

        // ── Mentor ───────────────────────────────────────────────────────────
        '/mentor/aktivitas': (_) => const MentorAktivitasScreen(showBack: true),
        '/mentor/proposal': (_) => const MentorProposalScreen(),
        '/mentor/rab': (_) => const MentorRabScreen(),
        '/mentor/forum': (_) => const MentorForumScreen(),
      },

      // onGenerateRoute — untuk screen yang butuh argumen non-String
      onGenerateRoute: (settings) {
        // /kelompok/detail — argumen: int kelompokId
        if (settings.name == '/kelompok/detail') {
          final id = settings.arguments as int?;
          if (id != null) {
            return MaterialPageRoute(
              builder: (_) => KelompokDetailScreen(kelompokId: id),
            );
          }
        }

        // /proposal/detail — argumen: int proposalId
        if (settings.name == '/proposal/detail') {
          final id = settings.arguments as int?;
          if (id != null) {
            return MaterialPageRoute(
              builder: (_) => ProposalDetailScreen(proposalId: id),
            );
          }
        }

        // /rab/proposal — argumen: int idProposal
        // Dipakai dari ProposalDetailScreen: Navigator.pushNamed(context,
        //   '/rab/proposal', arguments: proposal.id)
        if (settings.name == '/rab/proposal') {
          final id = settings.arguments as int?;
          if (id != null) {
            return MaterialPageRoute(
              builder: (_) => RabListScreen(idProposal: id),
            );
          }
        }

        // Fallback
        return MaterialPageRoute(
          builder: (_) => _NotFoundScreen(routeName: settings.name ?? '?'),
        );
      },
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  final String routeName;
  const _NotFoundScreen({required this.routeName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        title: const Text('Halaman Tidak Ditemukan'),
        backgroundColor: AppConstants.greenMain,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 64,
                color: AppConstants.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                'Route "$routeName" tidak ditemukan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
