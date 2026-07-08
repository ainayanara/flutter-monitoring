import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vardhatani/utils/constants.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final List<Widget>? actions;
  final VoidCallback? onBack;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.actions,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  String _username = 'user';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString(AppConstants.keyNamaDepan) ?? '';
    final username = prefs.getString(AppConstants.keyUsername) ?? 'user';
    setState(() {
      _username = nama.isNotEmpty ? nama : username;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showBack) {
      return AppBar(
        backgroundColor: AppConstants.greenMain,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: widget.onBack ?? () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: GoogleFonts.jost(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: widget.actions,
      );
    }

    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: AppConstants.textPrimary,
      elevation: 0,
      automaticallyImplyLeading: false,
      shadowColor: Colors.black.withOpacity(0.25),
      surfaceTintColor: Colors.white,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppConstants.greenPale.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppConstants.greenMain.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 20,
              color: AppConstants.greenMain,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _username, // ✅ PAKAI USERNAME DARI SHAREDPREFERENCES
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppConstants.textPrimary,
            ),
          ),
        ],
      ),
      actions: [
        ...(widget.actions ?? []),
        IconButton(
          icon: const Icon(
            Icons.settings_outlined,
            color: AppConstants.textPrimary,
            size: 22,
          ),
          onPressed: () => Navigator.pushNamed(context, '/profil'),
        ),
      ],
    );
  }
}
