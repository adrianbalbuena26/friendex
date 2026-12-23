import 'package:flutter/material.dart';

/// Friendex Design System Tokens — strictly flat 2D, ZERO shadows,
/// Pokédex hardware × Stardew wooden-gold frames × wooden plank UI.
/// All 3 retro pixel fonts are bundled locally in assets/fonts/ for 100% offline use.
abstract final class FriendexColors {
  // Pokédex Hardware
  static const Color hardwareShell = Color(0xFFC83E37);
  static const Color hardwareShellDark = Color(0xFF7E1E19);
  static const Color hardwareLens = Color(0xFF52D6F4);
  static const Color hardwareLensRing = Color(0xFF249CC0);

  // Parchment & Surfaces
  static const Color screenBg = Color(0xFFF7F0DB);
  static const Color card = Color(0xFFFDF8EB);
  static const Color cavity = Color(0xFFFDF4DC);
  static const Color cardWarm = Color(0xFFEFE1C1);
  static const Color surfaceTan = Color(0xFFE5CBA3);
  static const Color desktopBackdrop = Color(0xFF24130B);

  // Pixel Ink & Borders
  static const Color pixelInk = Color(0xFF3B170A);
  static const Color textPrimary = Color(0xFF3B2114);
  static const Color textSecondary = Color(0xFF633E2B);
  static const Color textMuted = Color(0xFF8C6650);
  static const Color textInverse = Color(0xFFFDF8EB);

  // WCAG AA Deep Semantic Inks (for text on light parchment)
  static const Color textEmerald = Color(0xFF1F5930);
  static const Color textCobalt = Color(0xFF1E4E7F);
  static const Color textAmber = Color(0xFF8A440B);
  static const Color textCrimson = Color(0xFF8F1D18);

  // Vivid RPG Semantic Fills & Accents
  static const Color accentCrimson = Color(0xFFC83E37);
  static const Color accentEmerald = Color(0xFF4FA866);
  static const Color accentCobalt = Color(0xFF4A8FD1);
  static const Color accentAmber = Color(0xFFE68A35);
  static const Color accentGold = Color(0xFFF2B749);
  static const Color accentPlum = Color(0xFF8C5EB8);
  static const Color accentRose = Color(0xFFD95763);

  // Soft Chip Tints
  static const Color mintTint = Color(0xFFD7EFE2);
  static const Color roseTint = Color(0xFFF8D8DC);
  static const Color skyTint = Color(0xFFD9E8F6);

  // Wooden-Gold Stardew Container Frame
  static const Color woodOutline = Color(0xFF3B170A);
  static const Color woodDark = Color(0xFF7A2E10);
  static const Color woodMid = Color(0xFFB9581D);
  static const Color woodLight = Color(0xFFE39432);
  static const Color woodGold = Color(0xFFF7C968);

  // Category/Type badge fill & ink lookup
  static Color accentForTone(String toneKey) {
    switch (toneKey.toLowerCase()) {
      case 'emerald':
      case 'family':
        return accentEmerald;
      case 'cobalt':
      case 'work':
        return accentCobalt;
      case 'amber':
      case 'gold':
      case 'coffee':
        return accentAmber;
      case 'plum':
      case 'college':
        return accentPlum;
      case 'rose':
        return accentRose;
      case 'crimson':
      case 'close friend':
      default:
        return accentCrimson;
    }
  }
}

abstract final class FriendexText {
  static TextStyle displayBrand({Color color = FriendexColors.textInverse}) =>
      TextStyle(
        fontFamily: 'PressStart2P',
        fontSize: 15,
        height: 1.35,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle entryNumber({Color color = FriendexColors.textInverse}) =>
      TextStyle(
        fontFamily: 'PressStart2P',
        fontSize: 10,
        height: 1.4,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle headingScreen({Color color = FriendexColors.textPrimary}) =>
      TextStyle(
        fontFamily: 'Silkscreen',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: color,
      );

  static TextStyle headingCard({Color color = FriendexColors.textPrimary}) =>
      TextStyle(
        fontFamily: 'Silkscreen',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: color,
      );

  static TextStyle sectionTag({Color color = FriendexColors.pixelInk}) =>
      TextStyle(
        fontFamily: 'Silkscreen',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle badge({Color color = FriendexColors.textPrimary}) =>
      TextStyle(
        fontFamily: 'Silkscreen',
        fontSize: 9,
        fontWeight: FontWeight.w400,
        height: 1.2,
        letterSpacing: 0.3,
        color: color,
      );

  static TextStyle bodyPrimary({Color color = FriendexColors.textPrimary}) =>
      TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  static TextStyle bodySecondary({Color color = FriendexColors.textPrimary}) =>
      TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.42,
        color: color,
      );

  static TextStyle caption({Color color = FriendexColors.textSecondary}) =>
      TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: color,
      );
}

ThemeData buildFriendexTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'PixelifySans',
    scaffoldBackgroundColor: FriendexColors.screenBg,
    colorScheme: const ColorScheme.light(
      primary: FriendexColors.hardwareShell,
      onPrimary: FriendexColors.textInverse,
      secondary: FriendexColors.accentEmerald,
      onSecondary: FriendexColors.textInverse,
      surface: FriendexColors.cavity,
      onSurface: FriendexColors.textPrimary,
      outline: FriendexColors.pixelInk,
    ),
    // Strictly flat 2D — zero elevation/shadows everywhere
    cardTheme: const CardThemeData(elevation: 0, shadowColor: Colors.transparent),
    appBarTheme: const AppBarTheme(elevation: 0, shadowColor: Colors.transparent),
    dialogTheme: const DialogThemeData(
      elevation: 0,
      shadowColor: Colors.transparent,
      backgroundColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'PixelifySans',
          bodyColor: FriendexColors.textPrimary,
          displayColor: FriendexColors.textPrimary,
        ),
  );
}
