import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../../services/api_service.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/page_label.dart';
import '../../../widgets/bottom_nav_wrapper.dart'; // ✅ TAMBAHKAN

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _api = ApiService();

  // Data user dari SharedPreferences
  String _namaDepan = '';
  String _namaBelakang = '';
  String _username = '';
  String _role = '';
  int? _userId;

  bool _loading = true;
  bool _editMode = false;
  bool _saving = false;

  // Controller untuk form edit
  final _namaDepanCtrl = TextEditingController();
  final _namaBelakangCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();

  // Controller untuk ganti password
  final _passwordLamaCtrl = TextEditingController();
  final _passwordBaruCtrl = TextEditingController();
  final _passwordUlangCtrl = TextEditingController();
  bool _showPasswordForm = false;
  bool _savingPassword = false;
  bool _obscureLama = true;
  bool _obscureBaru = true;
  bool _obscureUlang = true;

  @override
  void initState() {
    super.initState();
    _loadFromPrefs();
  }

  @override
  void dispose() {
    _namaDepanCtrl.dispose();
    _namaBelakangCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordLamaCtrl.dispose();
    _passwordBaruCtrl.dispose();
    _passwordUlangCtrl.dispose();
    super.dispose();
  }

  // ── Load data dari SharedPreferences ──────────────────────────────────────
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaDepan = prefs.getString(AppConstants.keyNamaDepan) ?? '';
      _namaBelakang = prefs.getString(AppConstants.keyNamaBelakang) ?? '';
      _username = prefs.getString(AppConstants.keyUsername) ?? '';
      _role = prefs.getString(AppConstants.keyRole) ?? 'siswa';
      _userId = prefs.getInt(AppConstants.keyUserId);
      _loading = false;
    });
    _namaDepanCtrl.text = _namaDepan;
    _namaBelakangCtrl.text = _namaBelakang;
    _usernameCtrl.text = _username;
  }

  // ── Simpan perubahan profil ──────────────────────────────────────────────
  Future<void> _simpanProfil() async {
    final namaDepan = _namaDepanCtrl.text.trim();
    final namaBelakang = _namaBelakangCtrl.text.trim();
    final username = _usernameCtrl.text.trim();

    if (namaDepan.isEmpty || namaBelakang.isEmpty || username.isEmpty) {
      _snackbar('Semua kolom wajib diisi', isError: true);
      return;
    }

    setState(() => _saving = true);

    try {
      final token = await _api.getToken();
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'nama_depan': namaDepan,
          'nama_belakang': namaBelakang,
          'username': username,
        }),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyNamaDepan, namaDepan);
        await prefs.setString(AppConstants.keyNamaBelakang, namaBelakang);
        await prefs.setString(AppConstants.keyUsername, username);

        setState(() {
          _namaDepan = namaDepan;
          _namaBelakang = namaBelakang;
          _username = username;
          _editMode = false;
        });
        _snackbar('✅ Profil berhasil diperbarui');
      } else {
        final msg = decoded['message'] ?? 'Gagal memperbarui profil';
        _snackbar('❌ $msg', isError: true);
      }
    } catch (e) {
      _snackbar('❌ Error jaringan: $e', isError: true);
    }

    if (mounted) setState(() => _saving = false);
  }

  // ── Ganti password ────────────────────────────────────────────────────────
  Future<void> _gantiPassword() async {
    final lama = _passwordLamaCtrl.text;
    final baru = _passwordBaruCtrl.text;
    final ulang = _passwordUlangCtrl.text;

    if (lama.isEmpty || baru.isEmpty || ulang.isEmpty) {
      _snackbar('Semua kolom password wajib diisi', isError: true);
      return;
    }
    if (baru.length < 6) {
      _snackbar('Password baru minimal 6 karakter', isError: true);
      return;
    }
    if (baru != ulang) {
      _snackbar('Konfirmasi password tidak cocok', isError: true);
      return;
    }

    setState(() => _savingPassword = true);

    try {
      final token = await _api.getToken();
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/profile/password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'password_lama': lama,
          'password': baru,
          'password_confirmation': ulang,
        }),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        _passwordLamaCtrl.clear();
        _passwordBaruCtrl.clear();
        _passwordUlangCtrl.clear();
        setState(() => _showPasswordForm = false);
        _snackbar('✅ Password berhasil diubah');
      } else {
        final msg = decoded['message'] ?? 'Gagal mengubah password';
        _snackbar('❌ $msg', isError: true);
      }
    } catch (e) {
      _snackbar('❌ Error jaringan: $e', isError: true);
    }

    if (mounted) setState(() => _savingPassword = false);
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            ),
            title: const Text('Keluar dari Akun?'),
            content: const Text(
              'Kamu akan keluar dari sesi ini. Pastikan kamu sudah menyimpan semua pekerjaan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorRed,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
    if (ok != true) return;
    await _api.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  void _snackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? AppConstants.errorRed : AppConstants.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: CustomAppBar(
        title: 'Profil',
        showBack: true,
        actions: [
          if (!_loading && !_editMode)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
              tooltip: 'Edit Profil',
              onPressed:
                  () => setState(() {
                    _editMode = true;
                    _showPasswordForm = false;
                  }),
            ),
          if (_editMode)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: 'Batal Edit',
              onPressed: () {
                _namaDepanCtrl.text = _namaDepan;
                _namaBelakangCtrl.text = _namaBelakang;
                _usernameCtrl.text = _username;
                setState(() => _editMode = false);
              },
            ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  const PageLabel(title: 'Profil Saya'),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppConstants.paddingPage),
                      child: Column(
                        children: [
                          _buildAvatarCard(),
                          const SizedBox(height: 16),
                          _editMode ? _buildEditForm() : _buildInfoCard(),
                          const SizedBox(height: 16),
                          _buildPasswordSection(),
                          const SizedBox(height: 16),
                          _buildMenuItems(),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      // ✅ TAMBAHKAN BOTTOM NAV
      // bottomNavigationBar: const BottomNavWrapper(currentIndex: 2),
    );
  }

  // ── Avatar + nama + role ─────────────────────────────────────────────────────
  Widget _buildAvatarCard() {
    final namaLengkap = '$_namaDepan $_namaBelakang'.trim();
    final roleLabel = _role == 'mentor' ? 'Mentor' : 'Siswa';
    final roleColor =
        _role == 'mentor' ? AppConstants.blue : AppConstants.greenMain;
    final initial = namaLengkap.isNotEmpty ? namaLengkap[0].toUpperCase() : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppConstants.greenMain, AppConstants.greenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        boxShadow: [
          BoxShadow(
            color: AppConstants.greenMain.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.6),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                initial,
                style: GoogleFonts.jost(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            namaLengkap.isEmpty ? 'Pengguna' : namaLengkap,
            style: GoogleFonts.jost(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@$_username',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roleLabel,
              style: TextStyle(
                color: roleColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info card (mode baca) ────────────────────────────────────────────────────
  Widget _buildInfoCard() {
    return _card(
      title: 'INFORMASI AKUN',
      child: Column(
        children: [
          _infoRow(Icons.person_outline, 'Nama Depan', _namaDepan),
          _infoRow(Icons.person_outline, 'Nama Belakang', _namaBelakang),
          _infoRow(Icons.alternate_email, 'Username', _username),
          _infoRow(
            Icons.school_outlined,
            'Peran',
            _role == 'mentor' ? 'Mentor' : 'Siswa',
          ),
          if (_userId != null) _infoRow(Icons.tag, 'ID Pengguna', '#$_userId'),
        ],
      ),
    );
  }

  // ── Form edit profil ─────────────────────────────────────────────────────────
  Widget _buildEditForm() {
    return _card(
      title: 'EDIT PROFIL',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Nama Depan'),
          _textField(_namaDepanCtrl, 'cth: Budi'),
          const SizedBox(height: 12),
          _fieldLabel('Nama Belakang'),
          _textField(_namaBelakangCtrl, 'cth: Santoso'),
          const SizedBox(height: 12),
          _fieldLabel('Username'),
          _textField(_usernameCtrl, 'cth: budi123'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.greenMain,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _saving ? null : _simpanProfil,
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
                      : const Text(
                        'Simpan Perubahan',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Ganti password ───────────────────────────────────────────────────────────
  Widget _buildPasswordSection() {
    return _card(
      title: 'KEAMANAN AKUN',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _showPasswordForm = !_showPasswordForm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppConstants.menuRabBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        color: AppConstants.menuRabIcon,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Ganti Password',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppConstants.textPrimary,
                      ),
                    ),
                  ],
                ),
                Icon(
                  _showPasswordForm
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppConstants.textSecondary,
                ),
              ],
            ),
          ),
          if (_showPasswordForm) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _fieldLabel('Password Lama'),
            _passwordField(
              _passwordLamaCtrl,
              'Masukkan password lama',
              _obscureLama,
              () => setState(() => _obscureLama = !_obscureLama),
            ),
            const SizedBox(height: 12),
            _fieldLabel('Password Baru'),
            _passwordField(
              _passwordBaruCtrl,
              'Minimal 6 karakter',
              _obscureBaru,
              () => setState(() => _obscureBaru = !_obscureBaru),
            ),
            const SizedBox(height: 12),
            _fieldLabel('Konfirmasi Password Baru'),
            _passwordField(
              _passwordUlangCtrl,
              'Ulangi password baru',
              _obscureUlang,
              () => setState(() => _obscureUlang = !_obscureUlang),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: _savingPassword ? null : _gantiPassword,
                child:
                    _savingPassword
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : const Text(
                          'Ubah Password',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Menu item ──────────────────────────────────────────────────────────────────
  Widget _buildMenuItems() {
    return Column(
      children: [
        _menuTile(
          icon: Icons.logout_rounded,
          iconColor: AppConstants.errorRed,
          bgColor: AppConstants.errorRed.withOpacity(0.1),
          label: 'Keluar dari Akun',
          labelColor: AppConstants.errorRed,
          onTap: _logout,
        ),
      ],
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    Color? labelColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingCard),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? AppConstants.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: labelColor?.withOpacity(0.5) ?? AppConstants.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ── Shared helpers ───────────────────────────────────────────────────────────

  Widget _card({required String title, required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppConstants.paddingCard),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppConstants.textSecondary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppConstants.greenMain.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppConstants.greenMain),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppConstants.textPrimary,
      ),
    ),
  );

  Widget _textField(TextEditingController ctrl, String hint) => TextFormField(
    controller: ctrl,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppConstants.textSecondary,
        fontSize: 13,
      ),
      filled: true,
      fillColor: const Color(0xFFF4F6F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
    ),
  );

  Widget _passwordField(
    TextEditingController ctrl,
    String hint,
    bool obscure,
    VoidCallback toggleObscure,
  ) => TextFormField(
    controller: ctrl,
    obscureText: obscure,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppConstants.textSecondary,
        fontSize: 13,
      ),
      filled: true,
      fillColor: const Color(0xFFF4F6F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
        borderSide: const BorderSide(color: AppConstants.blue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
        borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusBtn),
        borderSide: const BorderSide(color: AppConstants.errorRed, width: 1.5),
      ),
      suffixIcon: IconButton(
        icon: Icon(
          obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 18,
          color: AppConstants.textSecondary,
        ),
        onPressed: toggleObscure,
      ),
    ),
  );
}
