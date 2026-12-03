import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/karyawan_navigation.dart';

class KaryawanColors {
  static const transparent = Color(0x00000000);
  static const white = Color(0xFFFFFFFF);
  static const background = Color(0xFFF7EDC9);
  static const backgroundTop = Color(0xFFFFF8E7);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFF3E3AD);
  static const primaryLight = Color(0xFFFB923C);
  static const primary = Color(0xFFF97316);
  static const amber = Color(0xFFEFB22D);
  static const title = Color(0xFF2A1600);
  static const body = Color(0xFF343946);
  static const secondary = Color(0xFF5A5F6C);
  static const muted = Color(0xFF979DA8);
  static const mutedAlt = Color(0xFF9CA1AB);
  static const brown = Color(0xFF584730);
  static const brownDark = Color(0xFF603908);
  static const successText = Color(0xFF449964);
  static const successBackground = Color(0xFFDBFCE7);
  static const successAccent = Color(0xFF59AA77);
  static const warningText = Color(0xFF603908);
  static const warningBackground = Color(0xFFF7EDC9);
  static const warningAccent = Color(0xFFEFB22D);
  static const dangerText = Color(0xFFAD6464);
  static const dangerBackground = Color(0xFFFEE2E2);
  static const dangerBorder = Color(0xFFFEDFD5);
  static const dangerAccent = Color(0xFFCA7B7B);
  static const neutralIcon = Color(0xFF979DA8);
  static const ownerOrange = Color(0xFFF26B3A);
  static const ownerYellow = Color(0xFFF9C74F);
  static const ownerGold = Color(0xFFF2B705);
  static const ownerInk = Color(0xFF1F1F1F);
  static const ownerMuted = Color(0xFF8A8A8A);
  static const ownerBarBackground = Color(0xFFFFEFB0);
  static const ownerCard = Color(0xFFFFF8E1);
  static const ownerSuccess = Color(0xFF6F7F1F);
  static const ownerSuccessBackground = Color(0xFFEDE7A8);
  static const ownerDanger = Color(0xFFE5484D);
  static const ownerDangerBackground = Color(0xFFFBE0E3);
  static const ownerLine = Color(0xFFF3E3A8);
  static const ownerOk = Color(0xFF2E9E5B);
  static const ownerOkBackground = Color(0xFFE3F5EA);
  static const ownerAmber = Color(0xFFB7791F);
  static const ownerAmberBackground = Color(0xFFFFF1C9);
  static const ownerBorderLight = Color(0xFFEFEFEF);
  static const ownerProgressGrey = Color(0xFFF1F1F1);
  static const ownerDarkBrown = Color(0xFF5A3A1A);
  static const ownerSplashBackground = Color(0xFFFFF6D6);
  static const ownerSplashBottom = Color(0xFFFAB93D);
  static const ownerSplashWindow = Color(0xFFFFE9A8);
  static const ownerSplashRoof = Color(0xFFE8571E);
  static const ownerTagline = Color(0xFF7A5A3A);
  static const ownerNavGrey = Color(0xFFE4E4E4);
  static const ownerHeaderGrey = Color(0xFFF1F1F1);
}

class KaryawanRadius {
  static const double card = 20;
  static const double hero = 24;
  static const double button = 16;
  static const double iconBox = 14;
  static const double bottomSheet = 24;
  static const double dialog = 20;
  static const double badge = 999;
  static const double bottomBar = 28;
}

class KaryawanSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

class KaryawanTextStyles {
  static TextStyle headline = GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: KaryawanColors.title,
  );

  static TextStyle statistic = GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: KaryawanColors.title,
  );

  static TextStyle sectionTitle = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: KaryawanColors.title,
  );

  static TextStyle cardTitle = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: KaryawanColors.title,
  );

  static TextStyle body = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: KaryawanColors.body,
  );

  static TextStyle label = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: KaryawanColors.secondary,
  );

  static TextStyle badge = GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w700,
  );
}

class KaryawanMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration countUp = Duration(milliseconds: 700);
  static const Duration progress = Duration(milliseconds: 900);
  static const Duration stagger = Duration(milliseconds: 60);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve bidirectional = Curves.easeInOutCubic;

  static Duration duration(BuildContext context, Duration duration) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return duration;
  }
}

class KaryawanTheme {
  static ThemeData get light {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KaryawanColors.background,
      colorScheme: const ColorScheme.light(
        primary: KaryawanColors.primary,
        secondary: KaryawanColors.amber,
        surface: KaryawanColors.card,
        error: KaryawanColors.dangerText,
      ),
      textTheme: textTheme.copyWith(
        headlineMedium: KaryawanTextStyles.headline,
        titleLarge: KaryawanTextStyles.headline,
        titleMedium: KaryawanTextStyles.sectionTitle,
        titleSmall: KaryawanTextStyles.cardTitle,
        bodyLarge: KaryawanTextStyles.body,
        bodyMedium: KaryawanTextStyles.body,
        labelMedium: KaryawanTextStyles.label,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: const KaryawanPageTransitionsBuilder(),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
        },
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
