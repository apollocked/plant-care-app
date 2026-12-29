import 'package:flutter/material.dart';

/// A filled surface and the colour that reads on it.
typedef Tone = ({Color bg, Color fg});

/// The Countdown palette: white page, black ink, and a few loud fills that
/// each mean one thing.
abstract final class AppColors {
  /// [color] for use as text or as a thin icon on the page. The colours below
  /// are fills; as text on the light theme they fall under the 4.5:1 contrast
  /// people need to read them, so they are darkened there.
  static Color readable(Color color, Brightness brightness) =>
      brightness == Brightness.light
      ? Color.lerp(color, Colors.black, 0.45)!
      : color;

  // ── Page ──
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFEEF0EF); // fields and quiet tiles
  static const Color lightText = Color(0xFF101312);
  static const Color lightSubtext = Color(0xFF575F5C);
  static const Color lightOff = Color(0xFFA8B0AD);

  static const Color darkBg = Color(0xFF0C0F0E);
  static const Color darkSurface = Color(0xFF1F2524);
  static const Color darkText = Color(0xFFF3F6F4);
  static const Color darkSubtext = Color(0xFFA3AEAA);
  static const Color darkOff = Color(0xFF48514E);

  // ── Brand ──
  static const Color primaryGreen = Color(0xFF2E7D52);
  static const Color primaryGreenDark = Color(0xFF4CAF82);

  // ── Meaning ──
  static const Color water = Color(0xFF1746E0);
  static const Color warning = Color(0xFFF5B800); // "look at this"
  static const Color success = Color(0xFF1F9D55);
  static const Color error = Color(0xFFE5484D);
  static const Color errorFill = Color(
    0xFFD2333A,
  ); // dark enough for white text

  // ── Tiles ──
  static const Tone waterTone = (bg: water, fg: Colors.white);
  static const Tone foodTone = (bg: Color(0xFFFFC928), fg: Color(0xFF241A00));
  static const Tone otherTone = (bg: Color(0xFFCBB5FF), fg: Color(0xFF1E1045));

  static Tone okTone(Brightness b) => b == Brightness.light
      ? (bg: const Color(0xFFD5F0D6), fg: const Color(0xFF0D3A1F))
      : (bg: const Color(0xFF183A25), fg: const Color(0xFFC4F0CD));

  static Tone alertTone(Brightness b) => b == Brightness.light
      ? (bg: const Color(0xFFFFD9CF), fg: const Color(0xFF5A1A0C))
      : (bg: const Color(0xFF4B211A), fg: const Color(0xFFFFD9CF));

  static Tone fieldTone(Brightness b) => b == Brightness.light
      ? (bg: lightSurface, fg: lightText)
      : (bg: darkSurface, fg: darkText);

  /// The black button of the light theme, the white one of the dark theme.
  static Tone inkTone(Brightness b) => b == Brightness.light
      ? (bg: lightText, fg: lightBg)
      : (bg: darkText, fg: darkBg);

  // ── Tour ──
  static const Color tooltipBg = Color(0xFF101312);
  static const Color tooltipBgDark = Color(0xFF2A3230);
  static const Color overlay = Color(0xFF000000);

  // ── SnackBar ──
  static const Color snackbarBg = Color(0xFF101312);
  static const Color snackbarBgDark = Color(0xFF2A3230);
  static const Color snackbarText = Colors.white;
  static const Color snackbarAction = Color(0xFF7DE0A6);
}
