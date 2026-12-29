import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'plant_icons.dart';

class AppTheme {
  static const String font = 'Estedad';

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final bool light = b == Brightness.light;
    final Color bg = light ? AppColors.lightBg : AppColors.darkBg;
    final Color ink = light ? AppColors.lightText : AppColors.darkText;
    final Color muted = light ? AppColors.lightSubtext : AppColors.darkSubtext;
    final Color field = light ? AppColors.lightSurface : AppColors.darkSurface;
    final Color off = light ? AppColors.lightOff : AppColors.darkOff;
    final Color sheet = light ? bg : const Color(0xFF161B1A);

    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          brightness: b,
        ).copyWith(
          // The action colour is the ink itself: black buttons on white.
          primary: ink,
          onPrimary: bg,
          primaryContainer: field,
          onPrimaryContainer: ink,
          secondary: light
              ? AppColors.primaryGreen
              : AppColors.primaryGreenDark,
          onSecondary: light ? Colors.white : AppColors.darkBg,
          secondaryContainer: field,
          onSecondaryContainer: ink,
          // The time picker paints its chosen AM/PM half with these two.
          tertiaryContainer: ink,
          onTertiaryContainer: bg,
          surface: bg,
          onSurface: ink,
          onSurfaceVariant: muted,
          surfaceContainerLowest: bg,
          surfaceContainerLow: sheet,
          surfaceContainer: sheet,
          surfaceContainerHigh: sheet,
          surfaceContainerHighest: field,
          surfaceTint: Colors.transparent,
          outline: off,
          outlineVariant: field,
          error: AppColors.error,
          onError: Colors.white,
        );

    TextStyle t(double size, FontWeight w, Color c, {double? ls, double? h}) =>
        TextStyle(
          fontFamily: font,
          fontSize: size,
          fontWeight: w,
          color: c,
          // Extra spacing would pull joined Arabic and Kurdish letters apart.
          letterSpacing: ls ?? 0,
          height: h,
        );
    const FontWeight black = FontWeight.w900;
    const FontWeight bold = FontWeight.w700;

    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    final RoundedRectangleBorder control = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    // A text style set on a button replaces the theme's, font included.
    final TextStyle buttonText = t(15, bold, ink);

    return ThemeData(
      useMaterial3: true,
      fontFamily: font,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardColor: field,
      dividerColor: off.withValues(alpha: 0.35),
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        displayLarge: t(57, black, ink, ls: -2, h: 1.0),
        displayMedium: t(45, black, ink, ls: -1.5, h: 1.02),
        displaySmall: t(36, black, ink, ls: -1.2, h: 1.05),
        headlineLarge: t(32, black, ink, ls: -1, h: 1.08),
        headlineMedium: t(28, black, ink, ls: -0.8, h: 1.1),
        headlineSmall: t(24, black, ink, ls: -0.6, h: 1.15),
        titleLarge: t(22, black, ink, ls: -0.5),
        titleMedium: t(16, bold, ink, ls: -0.1),
        titleSmall: t(14, bold, ink),
        bodyLarge: t(16, FontWeight.w400, ink),
        bodyMedium: t(14, FontWeight.w400, muted),
        bodySmall: t(12, FontWeight.w400, muted),
        labelLarge: t(14, bold, ink),
        labelMedium: t(12, FontWeight.w500, muted),
        labelSmall: t(11, FontWeight.w500, muted),
      ),
      iconTheme: IconThemeData(color: ink),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(PlantIcons.back),
        closeButtonIconBuilder: (_) => const Icon(PlantIcons.close),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t(22, black, ink, ls: -0.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        border: inputBorder,
        enabledBorder: inputBorder,
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: ink, width: 2),
        ),
        labelStyle: TextStyle(color: muted),
        floatingLabelStyle: TextStyle(color: ink, fontWeight: bold),
        hintStyle: TextStyle(color: muted),
        errorStyle: TextStyle(color: AppColors.alertTone(b).fg),
        prefixIconColor: ink,
        suffixIconColor: ink,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: bg,
          disabledBackgroundColor: field,
          disabledForegroundColor: off,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: control,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: bg,
          shape: control,
          minimumSize: const Size(64, 52),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: field,
          side: BorderSide.none,
          shape: control,
          minimumSize: const Size(64, 52),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          shape: control,
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: ink),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: field,
        selectedColor: ink,
        disabledColor: field,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        labelStyle: t(14, bold, ink),
        secondaryLabelStyle: t(14, bold, bg),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(bg),
        trackColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => s.contains(WidgetState.selected) ? ink : off,
        ),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: ink,
        inactiveTrackColor: field,
        thumbColor: ink,
        overlayColor: ink.withValues(alpha: 0.08),
        trackHeight: 6,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: ink,
        linearTrackColor: field,
        circularTrackColor: field,
      ),
      dividerTheme: DividerThemeData(
        color: off.withValues(alpha: 0.35),
        thickness: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ink,
        titleTextStyle: t(15, bold, ink),
        subtitleTextStyle: t(13, FontWeight.w400, muted),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: t(22, black, ink, ls: -0.5),
        contentTextStyle: t(14, FontWeight.w400, muted, h: 1.5),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: off,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: sheet,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: t(14, bold, ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: control,
        backgroundColor: light
            ? AppColors.snackbarBg
            : AppColors.snackbarBgDark,
        contentTextStyle: t(14, FontWeight.w500, AppColors.snackbarText),
        actionTextColor: AppColors.snackbarAction,
      ),
    );
  }
}
