import 'package:material_ui/material_ui.dart';

import 'leo_colors.dart';

/// Tema chiaro di LEO. Poppins per titoli e brand, Inter per testi e dati.
abstract final class LeoTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      // Il teal di brand è lo sfondo dei pulsanti principali; sopra va il
      // navy (7,7:1), non il bianco (2,1:1).
      primary: LeoColors.teal,
      onPrimary: LeoColors.navy,
      primaryContainer: Color(0xFFCCF4F1),
      onPrimaryContainer: LeoColors.navy,
      secondary: LeoColors.purple,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE6E3FF),
      onSecondaryContainer: LeoColors.navy,
      tertiary: LeoColors.coral,
      onTertiary: LeoColors.navy,
      error: Color(0xFFB42318),
      onError: Colors.white,
      surface: LeoColors.offWhite,
      onSurface: LeoColors.textPrimary,
      onSurfaceVariant: LeoColors.textSecondary,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      outline: LeoColors.outline,
      outlineVariant: LeoColors.outline,
    );

    const heading = 'Poppins';
    const body = 'Inter';
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: body,
      scaffoldBackgroundColor: LeoColors.offWhite,
    );

    TextStyle? h(TextStyle? s, FontWeight w) =>
        s?.copyWith(fontFamily: heading, fontWeight: w, color: LeoColors.navy);

    final t = base.textTheme;
    return base.copyWith(
      textTheme: t.copyWith(
        displaySmall: h(t.displaySmall, FontWeight.w700),
        headlineMedium: h(t.headlineMedium, FontWeight.w700),
        headlineSmall: h(t.headlineSmall, FontWeight.w600),
        titleLarge: h(t.titleLarge, FontWeight.w600),
        titleMedium: h(t.titleMedium, FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LeoColors.offWhite,
        foregroundColor: LeoColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: heading,
          fontWeight: FontWeight.w600,
          fontSize: 22,
          color: LeoColors.navy,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: LeoColors.outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFCCF4F1),
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: body,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? LeoColors.navy
                : LeoColors.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? LeoColors.navy
                : LeoColors.textSecondary,
          ),
        ),
      ),
      // Material usa il colore primario (teal) per testo e bordi dei
      // pulsanti secondari: su fondo chiaro fa 2:1. Qui si usa il navy.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LeoColors.navy,
          side: const BorderSide(color: LeoColors.navy),
          minimumSize: const Size(64, 48),
          textStyle: const TextStyle(
            fontFamily: body,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LeoColors.navy,
          textStyle: const TextStyle(
            fontFamily: body,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: LeoColors.navy,
        actionTextColor: LeoColors.teal, // 7,7:1 sul navy
        contentTextStyle: TextStyle(fontFamily: body, color: Colors.white),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        floatingLabelStyle: TextStyle(color: LeoColors.tealText),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: LeoColors.tealText, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Target touch ampio: uso con una mano (PDF, sezione 19).
          minimumSize: const Size(64, 52),
          textStyle: const TextStyle(
            fontFamily: body,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
