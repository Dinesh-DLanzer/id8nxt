import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable static light palette for Fieldnote v2 (see `design.md`).
abstract final class FieldnoteColors {
  static const Color canvas = Color(0xFFF4F5F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEEF0F2);
  static const Color border = Color(0xFFE6E9EC);
  static const Color borderStrong = Color(0xFFCFD6DB);

  // Deep forest-obsidian hero surface for high-contrast focal summary.
  static const Color heroSurface = Color(0xFF111816);
  static const Color heroTrack = Color(0xFF24332E);
  static const Color heroBorder = Color(0xFF23302C);
  static const Color heroMutedText = Color(0xFF9EACA6);

  static const Color primary = Color(0xFF0F5C43);
  static const Color primaryPressed = Color(0xFF0B4633);
  static const Color primaryBright = Color(0xFF22C58B);
  static const Color primaryContainer = Color(0xFFE7F5EE);

  static const Color textPrimary = Color(0xFF111816);
  static const Color textSecondary = Color(0xFF55615C);
  static const Color textHint = Color(0xFF74807B);
  static const Color iconMuted = Color(0xFF74807B);

  static const Color syncedText = Color(0xFF0A6646);
  static const Color syncedSurface = Color(0xFFE7F6EF);
  static const Color syncedBorder = Color(0xFFBCE5D2);

  static const Color pendingAccent = Color(0xFFE59500);
  static const Color pendingText = Color(0xFF9A5B04);
  static const Color pendingSurface = Color(0xFFFEF5E4);
  static const Color pendingBorder = Color(0xFFF5DCAA);

  static const Color failedAccent = Color(0xFFD92D20);
  static const Color failedText = Color(0xFFB42318);
  static const Color failedSurface = Color(0xFFFEF0EE);
  static const Color failedBorder = Color(0xFFF5C2BD);

  static const Color slateText = Color(0xFF475467);
  static const Color slateSurface = Color(0xFFF0F2F5);

  static const Color infoText = Color(0xFF344054);
  static const Color infoSurface = Color(0xFFEBF0F5);

  static const Color disabledSurface = Color(0xFFDFE3E6);
  static const Color disabledText = Color(0xFF5E6864);
}

/// Shared spacing, radius, shadow, and layout constants (4px base rhythm).
abstract final class FieldnoteSpacing {
  static const double maxContentWidth = 640;
  static const double minTouchTarget = 48;
  static const double buttonHeight = 56;
  static const double cardRadius = 20;
  static const double heroRadius = 24;
  static const double controlRadius = 16;

  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardRadius),
  );
  static const BorderRadius heroBorderRadius = BorderRadius.all(
    Radius.circular(heroRadius),
  );
  static const BorderRadius controlBorderRadius = BorderRadius.all(
    Radius.circular(controlRadius),
  );
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(999),
  );

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x0A111816), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x06111816), blurRadius: 3, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x08111816), blurRadius: 10, offset: Offset(0, 3)),
  ];

  static const List<BoxShadow> heroShadow = [
    BoxShadow(color: Color(0x26111816), blurRadius: 24, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x14111816), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> ctaShadow = [
    BoxShadow(color: Color(0x400F5C43), blurRadius: 20, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x1A0F5C43), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static double gutter(double viewportWidth) => viewportWidth >= 520 ? 24 : 20;

  static Duration motionDuration(BuildContext context, [int ms = 180]) {
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: ms);
  }
}

/// App-wide Material 3 theme customized for Fieldnote v2.
ThemeData get fieldnoteTheme {
  const enabledBorder = OutlineInputBorder(
    borderRadius: FieldnoteSpacing.controlBorderRadius,
    borderSide: BorderSide(color: FieldnoteColors.border),
  );

  return ThemeData(
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    brightness: Brightness.light,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: FieldnoteColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: FieldnoteColors.primary,
      onPrimary: FieldnoteColors.surface,
      primaryContainer: FieldnoteColors.primaryContainer,
      onPrimaryContainer: FieldnoteColors.syncedText,
      error: FieldnoteColors.failedText,
      onError: FieldnoteColors.surface,
      surface: FieldnoteColors.surface,
      onSurface: FieldnoteColors.textPrimary,
      onSurfaceVariant: FieldnoteColors.textSecondary,
      outline: FieldnoteColors.borderStrong,
      outlineVariant: FieldnoteColors.border,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -1.0,
        color: FieldnoteColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.7,
        color: FieldnoteColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.35,
        color: FieldnoteColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16.5,
        fontWeight: FontWeight.w600,
        height: 1.26,
        letterSpacing: -0.25,
        color: FieldnoteColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.1,
        color: FieldnoteColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15.5,
        height: 1.45,
        color: FieldnoteColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        height: 1.42,
        color: FieldnoteColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        height: 1.38,
        color: FieldnoteColors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: 0.1,
        color: FieldnoteColors.textSecondary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: FieldnoteColors.canvas,
      foregroundColor: FieldnoteColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    dividerTheme: const DividerThemeData(
      color: FieldnoteColors.border,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: FieldnoteColors.surface,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(fontSize: 15, color: FieldnoteColors.textHint),
      errorStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: FieldnoteColors.failedText,
      ),
      errorMaxLines: 2,
      border: enabledBorder,
      enabledBorder: enabledBorder,
      disabledBorder: enabledBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: FieldnoteSpacing.controlBorderRadius,
        borderSide: BorderSide(color: FieldnoteColors.primary, width: 1.75),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: FieldnoteSpacing.controlBorderRadius,
        borderSide: BorderSide(
          color: FieldnoteColors.failedAccent,
          width: 1.25,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: FieldnoteSpacing.controlBorderRadius,
        borderSide: BorderSide(color: FieldnoteColors.failedText, width: 1.75),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(0, FieldnoteSpacing.buttonHeight),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        elevation: const WidgetStatePropertyAll<double>(0),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: FieldnoteSpacing.pillBorderRadius,
          ),
        ),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return FieldnoteColors.disabledSurface;
          }
          if (states.contains(WidgetState.pressed)) {
            return FieldnoteColors.primaryPressed;
          }
          return FieldnoteColors.primary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          return states.contains(WidgetState.disabled)
              ? FieldnoteColors.disabledText
              : FieldnoteColors.surface;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(
          FieldnoteSpacing.minTouchTarget,
          FieldnoteSpacing.minTouchTarget,
        ),
        backgroundColor: FieldnoteColors.surface,
        foregroundColor: FieldnoteColors.textPrimary,
        side: const BorderSide(color: FieldnoteColors.borderStrong),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const RoundedRectangleBorder(
          borderRadius: FieldnoteSpacing.pillBorderRadius,
        ),
        textStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: FieldnoteColors.primary,
    ),
  );
}
