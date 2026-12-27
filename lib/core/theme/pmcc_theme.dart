import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pmcc_colors.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

/// Reusable Global Border Radius Constants
class PMCCCorners {
  PMCCCorners._();

  static const double small = 8.0;
  static const double button = 10.0;
  static const double input = 10.0;
  static const double card = 14.0;
  static const double image = 12.0;
  static const double dialog = 16.0;
  static const double sheet = 16.0;
  static const double badge = 6.0;

  static BorderRadius get smallRadius => BorderRadius.circular(small);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get inputRadius => BorderRadius.circular(input);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get imageRadius => BorderRadius.circular(image);
  static BorderRadius get dialogRadius => BorderRadius.circular(dialog);
  static BorderRadius get sheetRadius => BorderRadius.circular(sheet);
  static BorderRadius get badgeRadius => BorderRadius.circular(badge);
}

class PMCCTypography {
  PMCCTypography._();

  // Scripture text style using Lora font
  static TextStyle scripture({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double height = 1.6,
  }) {
    return GoogleFonts.lora(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? PMCCColors.textBody,
      height: height,
    );
  }

  // Inspirational heading style using Playfair Display font
  static TextStyle inspirational({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.bold,
    Color? color,
    double height = 1.3,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? PMCCColors.brandPurple,
      height: height,
    );
  }
}

class PMCCTheme {
  PMCCTheme._();

  static TextTheme _buildTextTheme(Color primaryTextColor, Color bodyTextColor, Color secondaryTextColor) {
    final baseTextTheme = GoogleFonts.interTextTheme();
    final headingFont = GoogleFonts.plusJakartaSansTextTheme();

    return baseTextTheme.copyWith(
      displayLarge: headingFont.displayLarge?.copyWith(color: primaryTextColor, fontWeight: FontWeight.bold),
      displayMedium: headingFont.displayMedium?.copyWith(color: primaryTextColor, fontWeight: FontWeight.bold),
      displaySmall: headingFont.displaySmall?.copyWith(color: primaryTextColor, fontWeight: FontWeight.w600),
      headlineLarge: headingFont.headlineLarge?.copyWith(color: primaryTextColor, fontWeight: FontWeight.bold),
      headlineMedium: headingFont.headlineMedium?.copyWith(color: primaryTextColor, fontWeight: FontWeight.w700),
      headlineSmall: headingFont.headlineSmall?.copyWith(color: primaryTextColor, fontWeight: FontWeight.w600),
      titleLarge: headingFont.titleLarge?.copyWith(color: primaryTextColor, fontWeight: FontWeight.w600),
      titleMedium: headingFont.titleMedium?.copyWith(color: primaryTextColor, fontWeight: FontWeight.w600),
      titleSmall: headingFont.titleSmall?.copyWith(color: secondaryTextColor, fontWeight: FontWeight.w500),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: bodyTextColor),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: bodyTextColor),
      bodySmall: baseTextTheme.bodySmall?.copyWith(color: secondaryTextColor),
      labelLarge: baseTextTheme.labelLarge?.copyWith(color: PMCCColors.cleanWhite, fontWeight: FontWeight.w600),
      labelMedium: baseTextTheme.labelMedium?.copyWith(color: secondaryTextColor, fontWeight: FontWeight.w500),
      labelSmall: baseTextTheme.labelSmall?.copyWith(color: secondaryTextColor),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _buildTextTheme(
      PMCCColors.textPrimary,
      PMCCColors.textBody,
      PMCCColors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: PMCCColors.brandPurple,
      scaffoldBackgroundColor: PMCCColors.lightBackground, // #F5F3F7
      colorScheme: const ColorScheme.light(
        primary: PMCCColors.brandPurple,
        onPrimary: PMCCColors.cleanWhite,
        primaryContainer: PMCCColors.softLavender,
        onPrimaryContainer: PMCCColors.deepAubergine,
        secondary: PMCCColors.royalMagenta,
        onSecondary: PMCCColors.cleanWhite,
        secondaryContainer: PMCCColors.paleLavender,
        onSecondaryContainer: PMCCColors.deepAubergine,
        tertiary: PMCCColors.warmGold,
        onTertiary: PMCCColors.deepAubergine,
        error: PMCCColors.red,
        onError: PMCCColors.cleanWhite,
        surface: PMCCColors.cleanWhite, // White cards
        onSurface: PMCCColors.textPrimary,
        surfaceContainerHighest: PMCCColors.paleLavender,
        onSurfaceVariant: PMCCColors.textSecondary,
        outline: PMCCColors.borderLight,
        outlineVariant: PMCCColors.borderLightEmphasis,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: PMCCColors.cleanWhite,
        foregroundColor: PMCCColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: PMCCColors.textPrimary),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: PMCCColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        shape: const Border(
          bottom: BorderSide(color: PMCCColors.borderLight, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PMCCColors.cleanWhite,
        indicatorColor: PMCCColors.softLavender,
        indicatorShape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? PMCCColors.brandPurple : PMCCColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? PMCCColors.brandPurple : PMCCColors.textSecondary,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: PMCCColors.cleanWhite,
        selectedItemColor: PMCCColors.brandPurple,
        unselectedItemColor: PMCCColors.textSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
      ),
      cardTheme: CardThemeData(
        color: PMCCColors.cleanWhite, // White foreground card background
        elevation: 1.5,
        shadowColor: const Color(0x0F0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.cardRadius,
          side: const BorderSide(color: PMCCColors.borderLight, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PMCCColors.paleLavender,
        disabledColor: PMCCColors.paleLavender,
        selectedColor: PMCCColors.brandPurple,
        secondarySelectedColor: PMCCColors.royalMagenta,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: const TextStyle(color: PMCCColors.brandPurple, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: PMCCColors.cleanWhite, fontWeight: FontWeight.w600),
        brightness: Brightness.light,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PMCCColors.cleanWhite,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.dialogRadius,
          side: const BorderSide(color: PMCCColors.borderLight, width: 1),
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: PMCCColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: GoogleFonts.inter(
          color: PMCCColors.textBody,
          fontSize: 15,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: PMCCColors.cleanWhite,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.sheetRadius,
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: PMCCColors.deepAubergine,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PMCCColors.brandPurple,
          foregroundColor: PMCCColors.cleanWhite,
          elevation: 1,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: PMCCColors.cleanWhite,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PMCCColors.brandPurple,
          side: const BorderSide(color: PMCCColors.borderLight, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: PMCCColors.brandPurple,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PMCCColors.brandPurple,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PMCCColors.cleanWhite, // White fill for input fields
        labelStyle: const TextStyle(color: PMCCColors.textSecondary),
        hintStyle: const TextStyle(color: PMCCColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.red, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: PMCCColors.brandPurple,
        foregroundColor: PMCCColors.cleanWhite,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: PMCCCorners.cardRadius),
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = _buildTextTheme(
      PMCCColors.textOnDark,
      PMCCColors.textOnDark,
      PMCCColors.textSubtleDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: PMCCColors.brandPurple,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: PMCCColors.brandPurple,
        onPrimary: PMCCColors.cleanWhite,
        primaryContainer: PMCCColors.darkCard,
        onPrimaryContainer: PMCCColors.textSubtleDark,
        secondary: PMCCColors.royalMagenta,
        onSecondary: PMCCColors.cleanWhite,
        secondaryContainer: PMCCColors.deepAubergine,
        onSecondaryContainer: PMCCColors.textSubtleDark,
        tertiary: PMCCColors.warmGold,
        onTertiary: PMCCColors.deepAubergine,
        error: PMCCColors.red,
        onError: PMCCColors.cleanWhite,
        surface: PMCCColors.darkSurface,
        onSurface: PMCCColors.textOnDark,
        surfaceContainerHighest: PMCCColors.darkCard,
        onSurfaceVariant: PMCCColors.textSubtleDark,
        outline: PMCCColors.borderDark,
        outlineVariant: PMCCColors.borderDarkEmphasis,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: PMCCColors.deepAubergine,
        foregroundColor: PMCCColors.cleanWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: PMCCColors.cleanWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PMCCColors.deepAubergine,
        indicatorColor: PMCCColors.royalMagenta,
        indicatorShape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? PMCCColors.warmGold : PMCCColors.textSubtleDark,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? PMCCColors.warmGold : PMCCColors.textSubtleDark,
          );
        }),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: PMCCColors.deepAubergine,
        selectedItemColor: PMCCColors.warmGold,
        unselectedItemColor: PMCCColors.textSubtleDark,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
      ),
      cardTheme: CardThemeData(
        color: PMCCColors.darkCard,
        elevation: 2,
        shadowColor: const Color(0x4D000000),
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.cardRadius,
          side: BorderSide.none,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xEA1B072D),
        disabledColor: PMCCColors.darkBackground,
        selectedColor: PMCCColors.royalMagenta,
        secondarySelectedColor: PMCCColors.brandPurple,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: const TextStyle(color: PMCCColors.cleanWhite, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: PMCCColors.softLavender, fontWeight: FontWeight.w600),
        brightness: Brightness.dark,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PMCCColors.darkSurface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.dialogRadius,
          side: BorderSide.none,
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: PMCCColors.cleanWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: GoogleFonts.inter(
          color: PMCCColors.softLavender,
          fontSize: 15,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: PMCCColors.darkSurface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: PMCCCorners.sheetRadius,
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: PMCCColors.deepAubergine,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PMCCColors.royalMagenta,
          foregroundColor: PMCCColors.cleanWhite,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: PMCCColors.cleanWhite,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PMCCColors.cleanWhite,
          side: const BorderSide(color: PMCCColors.borderLightEmphasis, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: PMCCColors.cleanWhite,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PMCCColors.softLavender,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.buttonRadius,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PMCCColors.darkSurface,
        labelStyle: const TextStyle(color: PMCCColors.softLavender),
        hintStyle: const TextStyle(color: PMCCColors.textDarkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.borderDarkEmphasis, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: PMCCCorners.inputRadius,
          borderSide: const BorderSide(color: PMCCColors.red, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: PMCCColors.warmGold,
        foregroundColor: PMCCColors.deepAubergine,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: PMCCCorners.cardRadius),
      ),
    );
  }
}
