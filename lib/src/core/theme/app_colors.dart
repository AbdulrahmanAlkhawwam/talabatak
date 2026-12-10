import 'package:flutter/material.dart';

/// Colours from the FlashyCart Figma design: a red brand colour, green for
/// success states and a warm grey background.
abstract final class AppColors {
  static const red = Color(0xFFEF2E29);
  static const green = Color(0xFF30C68D);
  static const amber = Color(0xFFE59A1A);

  /// The warm off-white of the design's icon tile.
  static const paper = Color(0xFFF2F0EF);

  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: red,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFFFDAD5),
    onPrimaryContainer: Color(0xFF410002),
    secondary: green,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFA2F5D5),
    onSecondaryContainer: Color(0xFF003826),
    tertiary: Color(0xFF031723),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFA4C7DD),
    onTertiaryContainer: Color(0xFF00141E),
    error: Color(0xFFC62828),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF8C1D18),
    surface: Color(0xFFF2F0EF),
    onSurface: Color(0xFF252525),
    onSurfaceVariant: Color(0xFF6B6766),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Color(0xFFE9E6E5),
    surfaceContainerHighest: Color(0xFFE2DFDE),
    outline: Color(0xFF8F8A89),
    outlineVariant: Color(0xFFDDDAD9),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFF252525),
    onInverseSurface: Color(0xFFF2F0EF),
    inversePrimary: Color(0xFFFFB4AB),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: red,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF6B1310),
    onPrimaryContainer: Color(0xFFFFDAD5),
    secondary: green,
    onSecondary: Color(0xFF00281A),
    secondaryContainer: Color(0xFF0F5139),
    onSecondaryContainer: Color(0xFFA2F5D5),
    tertiary: Color(0xFFA4C7DD),
    onTertiary: Color(0xFF00141E),
    tertiaryContainer: Color(0xFF1E3A4B),
    onTertiaryContainer: Color(0xFFCDE5F5),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF1C1B1B),
    onSurface: Color(0xFFF2F0EF),
    onSurfaceVariant: Color(0xFFB5B0AF),
    surfaceContainerLowest: Color(0xFF151414),
    surfaceContainerLow: Color(0xFF2A2929),
    surfaceContainer: Color(0xFF2A2929),
    surfaceContainerHigh: Color(0xFF333232),
    surfaceContainerHighest: Color(0xFF3D3C3C),
    outline: Color(0xFF8F8A89),
    outlineVariant: Color(0xFF444242),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFFF2F0EF),
    onInverseSurface: Color(0xFF252525),
    inversePrimary: red,
  );
}
