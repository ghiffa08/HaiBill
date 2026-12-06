import 'package:flutter/material.dart';

import '../../data/database.dart';

/// Palet warna identik dengan referensi "Expense Tracker 15+ Screens iOS App UI Kit".
abstract final class AppColors {
  /// Header krem hangat khas UI Kit (`Top Categories`, `All Categories`, `Scan`, `Statistics`).
  static const canvasBeige = Color(0xFFEAE4DF);
  static const canvasBeigeDark = Color(0xFF2B303C);

  /// Latar bawah slate gelap di belakang kartu putih melayang & bottom capsule bar.
  static const canvasDark = Color(0xFF464E5E);
  static const canvasLight = Color(0xFFF6F5F3);

  /// Header peach-coral hangat untuk layar Setup PIN (`Sign in` di UI Kit).
  static const headerPeach = Color(0xFFFF986A);

  /// Kartu utama putih bersih.
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceCardDark = Color(0xFF232834);
  static const tileSoft = Color(0xFFF8F8FA);

  /// Aksen brand & status.
  static const primaryCoral = Color(0xFFFF8552);
  static const secondaryBlue = Color(0xFF2F80ED);
  static const budgetSafeGreen = Color(0xFF19C463);
  static const budgetWarnAmber = Color(0xFFFF9F43);
  static const budgetOverRed = Color(0xFFEA5455);

  /// Tipografi & garis.
  static const textPrimary = Color(0xFF242A38);
  static const textMuted = Color(0xFF939AA8);
  static const dividerSoft = Color(0xFFECEEF3);
  static const barActiveSlate = Color(0xFF464E5E);
  static const barInactive = Color(0xFFD8DEE8);
}

class CategoryPastel {
  final Color bg;
  final Color fg;
  final Color cardActive;
  const CategoryPastel({
    required this.bg,
    required this.fg,
    required this.cardActive,
  });
}

/// 6 pasangan warna pastel lembut identik dengan badge & kartu kategori di UI Kit.
const List<CategoryPastel> categoryPastelPalette = [
  CategoryPastel(
    bg: Color(0xFFEDE7FF),
    fg: Color(0xFF8B75F3),
    cardActive: Color(0xFFB39DDB),
  ), // Lavender Pastel (Clothes / Rumah)
  CategoryPastel(
    bg: Color(0xFFFFEBE6),
    fg: Color(0xFFFF8A73),
    cardActive: Color(0xFFFFAB98),
  ), // Peach-Coral Pastel (Grocery / Belanja)
  CategoryPastel(
    bg: Color(0xFFE0F9FA),
    fg: Color(0xFF26C6DA),
    cardActive: Color(0xFF64D8E5),
  ), // Aqua Cyan Pastel (Coffee / Hiburan)
  CategoryPastel(
    bg: Color(0xFFFFE8F3),
    fg: Color(0xFFF472B6),
    cardActive: Color(0xFFF79AC8),
  ), // Rose Pink Pastel (Drinks / Kesehatan)
  CategoryPastel(
    bg: Color(0xFFE6F9EE),
    fg: Color(0xFF22C55E),
    cardActive: Color(0xFF6EE7A0),
  ), // Mint Green Pastel
  CategoryPastel(
    bg: Color(0xFFE8F1FF),
    fg: Color(0xFF4B8BF5),
    cardActive: Color(0xFF8AB4F8),
  ), // Sky Blue Pastel (Electric / Transport)
];

/// Memetakan kategori ke warna pastel UI Kit secara konsisten.
CategoryPastel pastelForCategory(Category c) {
  return switch (c.icon) {
    'cart' || 'grocery' || 'bakery' => categoryPastelPalette[1], // Peach-Coral (Grocery)
    'restaurant' || 'pizza' || 'coffee' || 'drinks' => categoryPastelPalette[2], // Aqua Cyan (Coffee/Makan)
    'car' || 'fuel' || 'bus' || 'train' || 'taxi' => categoryPastelPalette[5], // Sky Blue
    'home' || 'bolt' || 'water' || 'wifi' => categoryPastelPalette[0], // Lavender
    'health' || 'pharmacy' || 'medication' => categoryPastelPalette[3], // Rose Pink
    'bag' || 'clothes' || 'electronics' => categoryPastelPalette[0], // Lavender (Clothes)
    'movie' || 'games' || 'music' || 'party' => categoryPastelPalette[3], // Rose Pink
    _ => categoryPastelPalette[c.id.abs() % categoryPastelPalette.length],
  };
}

abstract final class AppTheme {
  static const double cardRadius = 34;

  static List<BoxShadow> softCardShadow({bool isDark = false}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.08),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> subtleTileShadow({bool isDark = false}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.055),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static TextStyle moneyStyle(
    BuildContext context, {
    double fontSize = 32,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: -0.6,
      color: color ?? (isDark ? Colors.white : AppColors.textPrimary),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData build(Brightness brightness, {Color? seed}) {
    final isDark = brightness == Brightness.dark;
    final primary = seed ?? AppColors.primaryCoral;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: AppColors.primaryCoral,
      secondary: AppColors.secondaryBlue,
      error: AppColors.budgetOverRed,
      surface: isDark ? AppColors.surfaceCardDark : AppColors.surfaceCard,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF1B1F29) : AppColors.canvasBeige,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: isDark ? Colors.white : AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.surfaceCardDark : AppColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF2B3140) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: isDark ? Colors.white12 : const Color(0xFFE4E7EE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: isDark ? Colors.white12 : const Color(0xFFE4E7EE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.primaryCoral, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.budgetOverRed, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.budgetOverRed, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryCoral,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 48),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.9),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white10 : AppColors.dividerSoft,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF323949) : AppColors.canvasBeigeDark,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        actionTextColor: AppColors.primaryCoral,
        closeIconColor: Colors.white70,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
    );
  }
}
