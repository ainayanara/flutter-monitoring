import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../widgets/custom_textfield.dart';
import '../utils/constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  int step = 1;
  bool isLoading = false;
  bool isFormValid = false;
  String errorMessage = '';

  final usernameC    = TextEditingController();
  final firstNameC   = TextEditingController();
  final lastNameC    = TextEditingController();
  final emailC       = TextEditingController();
  final passC        = TextEditingController();
  final confirmPassC = TextEditingController();

  String selectedRole = 'siswa';
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    usernameC.addListener(_validateForm);
    firstNameC.addListener(_validateForm);
    lastNameC.addListener(_validateForm);
    emailC.addListener(_validateForm);
    passC.addListener(_validateForm);
    confirmPassC.addListener(_validateForm);
  }

  @override
  void dispose() {
    usernameC.dispose();
    firstNameC.dispose();
    lastNameC.dispose();
    emailC.dispose();
    passC.dispose();
    confirmPassC.dispose();
    super.dispose();
  }

  void _validateForm() {
    final valid = step == 1
        ? usernameC.text.isNotEmpty &&
            firstNameC.text.isNotEmpty &&
            lastNameC.text.isNotEmpty
        : emailC.text.isNotEmpty &&
            passC.text.isNotEmpty &&
            confirmPassC.text.isNotEmpty;

    if (valid != isFormValid) setState(() => isFormValid = valid);
  }

  Future<void> handleRegister() async {
    // ── Step 1: validasi & lanjut ────────────────────────────────────────────
    if (step == 1) {
      if (usernameC.text.isEmpty ||
          firstNameC.text.isEmpty ||
          lastNameC.text.isEmpty) {
        setState(() => errorMessage = 'Semua field harus diisi');
        return;
      }
      setState(() {
        errorMessage = '';
        step = 2;
        isFormValid = false;
        _validateForm();
      });
      return;
    }

    // ── Step 2: validasi email & password, kirim ke API ──────────────────────
    if (emailC.text.isEmpty || passC.text.isEmpty) {
      setState(() => errorMessage = 'Email dan password harus diisi');
      return;
    }
    if (passC.text != confirmPassC.text) {
      setState(() => errorMessage = 'Password tidak cocok');
      return;
    }
    if (passC.text.length < 8) {
      setState(() => errorMessage = 'Password minimal 8 karakter');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    // ── FIX UTAMA: kirim 'nama_depan' & 'nama_belakang' terpisah ────────────
    // Sebelumnya kode lama kirim 'name' (gabung) → Laravel reject karena
    // validasi butuh 'nama_depan' dan 'nama_belakang' secara terpisah.
    final data = {
      'username':              usernameC.text.trim(),
      'nama_depan':            firstNameC.text.trim(),
      'nama_belakang':         lastNameC.text.trim(),
      'email':                 emailC.text.trim(),
      'password':              passC.text,
      'password_confirmation': confirmPassC.text,
      'role':                  selectedRole,  // dikirim sebagai 'role', dipetakan ke 'peran' di ApiService
    };

    final isSuccess = await _apiService.register(data);

    if (!mounted) return;
    setState(() => isLoading = false);

    if (isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun berhasil dibuat! Silakan login.'),
          backgroundColor: AppConstants.successGreen,
        ),
      );
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() =>
          errorMessage = 'Pendaftaran gagal. Periksa kembali data yang kamu isi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VardhaTani',
                  style: GoogleFonts.mansalva(
                    fontSize: 36,
                    color: AppConstants.greenMain,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  step == 1 ? 'Buatlah akun Anda!' : 'Lengkapi data login',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textPrimary,
                  ),
                ),

                // ── Indikator langkah ────────────────────────────────────────
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _stepDot(1),
                    Container(
                        width: 32, height: 2,
                        color: step == 2
                            ? AppConstants.greenMain
                            : AppConstants.borderColor),
                    _stepDot(2),
                  ],
                ),

                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(13),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Step 1 ─────────────────────────────────────────────
                      if (step == 1) ...[
                        CustomTextField(
                          label: 'Nama Pengguna',
                          controller: usernameC,
                          hint: 'cth: budi123',
                        ),
                        CustomTextField(
                          label: 'Nama Depan',
                          controller: firstNameC,
                          hint: 'cth: Budi',
                        ),
                        CustomTextField(
                          label: 'Nama Belakang',
                          controller: lastNameC,
                          hint: 'cth: Santoso',
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Peran',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusBtn),
                              borderSide:
                                  const BorderSide(color: AppConstants.borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusBtn),
                              borderSide:
                                  const BorderSide(color: AppConstants.borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusBtn),
                              borderSide: const BorderSide(
                                  color: AppConstants.greenMain, width: 1.5),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'siswa', child: Text('Siswa')),
                            DropdownMenuItem(value: 'mentor', child: Text('Mentor')),
                          ],
                          onChanged: (v) =>
                              setState(() => selectedRole = v ?? 'siswa'),
                        ),
                      ],

                      // ── Step 2 ─────────────────────────────────────────────
                      if (step == 2) ...[
                        CustomTextField(
                          label: 'Email',
                          controller: emailC,
                          keyboardType: TextInputType.emailAddress,
                          hint: 'useremail@gmail.com',
                        ),
                        CustomTextField(
                          label: 'Kata Sandi',
                          controller: passC,
                          isPassword: true,
                          hint: 'Minimal 8 karakter',
                        ),
                        CustomTextField(
                          label: 'Konfirmasi Kata Sandi',
                          controller: confirmPassC,
                          isPassword: true,
                          hint: 'Ulangi kata sandi',
                        ),
                      ],

                      // ── Pesan error ────────────────────────────────────────
                      if (errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppConstants.errorRed.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppConstants.errorRed.withOpacity(0.3)),
                          ),
                          child: Text(
                            errorMessage,
                            style: const TextStyle(
                              color: AppConstants.errorRed,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      // ── Tombol utama ───────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              isLoading || !isFormValid ? null : handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.greenMain,
                            disabledBackgroundColor:
                                AppConstants.greenMain.withAlpha(166),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusBtn),
                            ),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  step == 1 ? 'Selanjutnya' : 'Daftar',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                        ),
                      ),

                      // ── Tombol kembali (step 2) ────────────────────────────
                      if (step == 2) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: isLoading
                                ? null
                                : () => setState(() {
                                      step = 1;
                                      errorMessage = '';
                                      isFormValid = true;
                                      _validateForm();
                                    }),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppConstants.greenMain,
                              side: const BorderSide(
                                  color: AppConstants.greenMain),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    AppConstants.radiusBtn),
                              ),
                            ),
                            child: const Text('Kembali'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sudah punya akun? '),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/login'),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          color: AppConstants.greenMain,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepDot(int n) {
    final active = step >= n;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: active ? AppConstants.greenMain : AppConstants.borderColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$n',
          style: TextStyle(
            color: active ? Colors.white : AppConstants.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}