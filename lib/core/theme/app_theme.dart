import 'package:flutter/material.dart';

class SatsColors {
  static const Color primaryAccent = Color(0xFF00B4D8);
  static const Color darkInk = Color(0xFF1E2432);
  static const Color borderGrey = Color(0xFFE2E8F0);
  static const Color errorRed = Color(0xFFE53935);
  static const Color successLime = Color(0xFF8BC34A);
  static const Color canvasBg = Color(0xFFF8FAFC);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: SatsColors.canvasBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SatsColors.primaryAccent,
        primary: SatsColors.primaryAccent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: SatsColors.darkInk,
        elevation: 0.5,
      ),
    );
  }
}

/// Shared Figma-matched module AppBar with Back Arrow, Title, and SATS pill badge
class SatsModuleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;

  const SatsModuleAppBar({super.key, required this.title, this.onBackPressed});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: SatsColors.darkInk),
        onPressed: onBackPressed ?? () => Navigator.maybePop(context),
      ),
      titleSpacing: 0,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: SatsColors.darkInk,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: SatsColors.primaryAccent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'SATS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
