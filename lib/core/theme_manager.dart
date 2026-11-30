import 'package:flutter/material.dart';

enum AppThemeMode {
  oledDark,
  cleanPaper,
  win95Classic,
  gardenNature,
}

class AppTheme {
  final AppThemeMode mode;

  const AppTheme(this.mode);

  bool get isDark => mode == AppThemeMode.oledDark;
  bool get isWin95 => mode == AppThemeMode.win95Classic;
  bool get isGarden => mode == AppThemeMode.gardenNature;

  String get nameKey {
    switch (mode) {
      case AppThemeMode.oledDark:
        return 'theme_oled_dark';
      case AppThemeMode.cleanPaper:
        return 'theme_clean_paper';
      case AppThemeMode.win95Classic:
        return 'theme_win95_classic';
      case AppThemeMode.gardenNature:
        return 'theme_garden_nature';
    }
  }

  Color get scaffoldBackground {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF000000);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFF8FAFC);
      case AppThemeMode.win95Classic:
        return const Color(0xFFC0C0C0); // Classic Win95 Gray
      case AppThemeMode.gardenNature:
        return const Color(0xFFF1F8F4); // Soft Meadow Green
    }
  }

  Color get cardBackground {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF121215);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFFFFFFF);
      case AppThemeMode.win95Classic:
        return const Color(0xFFC0C0C0);
      case AppThemeMode.gardenNature:
        return const Color(0xFFFFFFFF);
    }
  }

  Color get headerBackground {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF0D0D10);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFF1F5F9);
      case AppThemeMode.win95Classic:
        return const Color(0xFFB0B0B0);
      case AppThemeMode.gardenNature:
        return const Color(0xFFE2F0D9);
    }
  }

  // Unrevealed tile colors
  Color get tileUnrevealed {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF1E1E24);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFE2E8F0);
      case AppThemeMode.win95Classic:
        return const Color(0xFFC0C0C0);
      case AppThemeMode.gardenNature:
        return const Color(0xFFA3D9A5); // Meadow Green
    }
  }

  Color get tileUnrevealedBorder {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF2C2C35);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFCBD5E1);
      case AppThemeMode.win95Classic:
        return const Color(0xFF808080);
      case AppThemeMode.gardenNature:
        return const Color(0xFF81C784);
    }
  }

  // Revealed tile colors
  Color get tileRevealed {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF0A0A0C);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFFFFFFF);
      case AppThemeMode.win95Classic:
        return const Color(0xFFC0C0C0);
      case AppThemeMode.gardenNature:
        return const Color(0xFFFAFDF9);
    }
  }

  Color get tileRevealedBorder {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF18181D);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFE2E8F0);
      case AppThemeMode.win95Classic:
        return const Color(0xFF808080);
      case AppThemeMode.gardenNature:
        return const Color(0xFFC8E6C9);
    }
  }

  // Mine & Detonation colors
  Color get tileDetonated => const Color(0xFFDC2626); // Crimson red
  Color get tileMineRevealed {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF2D1515);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFFEE2E2);
      case AppThemeMode.win95Classic:
        return const Color(0xFFFF0000);
      case AppThemeMode.gardenNature:
        return const Color(0xFFFFEBEE);
    }
  }

  // Flag color
  Color get flagColor {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFFEF4444);
      case AppThemeMode.cleanPaper:
        return const Color(0xFFEF4444);
      case AppThemeMode.win95Classic:
        return const Color(0xFFFF0000);
      case AppThemeMode.gardenNature:
        return const Color(0xFFE91E63); // Rose Pink
    }
  }

  // Hint colors
  Color get hintSafePulse => const Color(0xFF10B981); // Emerald pulse
  Color get hintMinePulse => const Color(0xFFF59E0B); // Amber pulse

  // Primary Text & Icon color
  Color get textPrimary {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFFF4F4F5);
      case AppThemeMode.cleanPaper:
        return const Color(0xFF0F172A);
      case AppThemeMode.win95Classic:
        return const Color(0xFF000000);
      case AppThemeMode.gardenNature:
        return const Color(0xFF1B4332);
    }
  }

  Color get textSecondary {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF71717A);
      case AppThemeMode.cleanPaper:
        return const Color(0xFF64748B);
      case AppThemeMode.win95Classic:
        return const Color(0xFF404040);
      case AppThemeMode.gardenNature:
        return const Color(0xFF40916C);
    }
  }

  Color get iconActive {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF38BDF8);
      case AppThemeMode.cleanPaper:
        return const Color(0xFF0284C7);
      case AppThemeMode.win95Classic:
        return const Color(0xFF000080); // Win95 Navy
      case AppThemeMode.gardenNature:
        return const Color(0xFF2D6A4F);
    }
  }

  Color get iconInactive {
    switch (mode) {
      case AppThemeMode.oledDark:
        return const Color(0xFF52525B);
      case AppThemeMode.cleanPaper:
        return const Color(0xFF94A3B8);
      case AppThemeMode.win95Classic:
        return const Color(0xFF808080);
      case AppThemeMode.gardenNature:
        return const Color(0xFF95D5B2);
    }
  }

  // Number colors for clues 1-8
  Color getNumberColor(int number) {
    if (isWin95) {
      // Original 1990s Windows Colors
      switch (number) {
        case 1:
          return const Color(0xFF0000FF); // Classic Blue
        case 2:
          return const Color(0xFF008000); // Classic Green
        case 3:
          return const Color(0xFFFF0000); // Classic Red
        case 4:
          return const Color(0xFF000080); // Dark Blue
        case 5:
          return const Color(0xFF800000); // Maroon
        case 6:
          return const Color(0xFF008080); // Cyan/Teal
        case 7:
          return const Color(0xFF000000); // Black
        case 8:
          return const Color(0xFF808080); // Gray
        default:
          return textPrimary;
      }
    }

    if (isGarden) {
      switch (number) {
        case 1:
          return const Color(0xFF1E88E5);
        case 2:
          return const Color(0xFF2E7D32);
        case 3:
          return const Color(0xFFC2185B);
        case 4:
          return const Color(0xFF7B1FA2);
        case 5:
          return const Color(0xFFE65100);
        case 6:
          return const Color(0xFF00838F);
        case 7:
          return const Color(0xFFAD1457);
        case 8:
          return const Color(0xFF455A64);
        default:
          return textPrimary;
      }
    }

    switch (number) {
      case 1:
        return const Color(0xFF3B82F6); // Blue
      case 2:
        return const Color(0xFF10B981); // Emerald Green
      case 3:
        return const Color(0xFFEF4444); // Red
      case 4:
        return const Color(0xFF8B5CF6); // Purple
      case 5:
        return const Color(0xFFF59E0B); // Amber
      case 6:
        return const Color(0xFF06B6D4); // Cyan
      case 7:
        return const Color(0xFFEC4899); // Pink
      case 8:
        return isDark ? const Color(0xFFA1A1AA) : const Color(0xFF475569);
      default:
        return textPrimary;
    }
  }

  ThemeData toThemeData() {
    final isDarkEffective = mode == AppThemeMode.oledDark;
    return ThemeData(
      brightness: isDarkEffective ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: scaffoldBackground,
      cardColor: cardBackground,
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: isDarkEffective ? Brightness.dark : Brightness.light,
        primary: iconActive,
        onPrimary: Colors.white,
        secondary: const Color(0xFF10B981),
        onSecondary: Colors.white,
        error: const Color(0xFFEF4444),
        onError: Colors.white,
        surface: cardBackground,
        onSurface: textPrimary,
      ),
    );
  }
}
