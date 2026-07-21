import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Monta o [TextTheme] do app a partir de duas famílias do protótipo:
/// Space Grotesk para títulos/display e Inter para texto corrido. A terceira
/// família do protótipo (IBM Plex Mono, usada só em preços/eyebrows) vive em
/// [NickMarketColors] por não ter um slot natural no TextTheme do Material.
TextTheme buildTextTheme(Color onSurface) {
  final base = GoogleFonts.interTextTheme();
  final display = GoogleFonts.spaceGroteskTextTheme();

  return base.copyWith(
    displayLarge: display.displayLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    displayMedium: display.displayMedium?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    displaySmall: display.displaySmall?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    headlineLarge: display.headlineLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    headlineMedium: display.headlineMedium?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    headlineSmall: display.headlineSmall?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    titleLarge: display.titleLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w600, fontSize: 19),
    titleMedium: display.titleMedium?.copyWith(color: onSurface, fontWeight: FontWeight.w600, fontSize: 14.5),
    titleSmall: display.titleSmall?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    bodyLarge: base.bodyLarge?.copyWith(color: onSurface),
    bodyMedium: base.bodyMedium?.copyWith(color: onSurface),
    bodySmall: base.bodySmall?.copyWith(color: onSurface),
    labelLarge: base.labelLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w700),
    labelMedium: base.labelMedium?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
    labelSmall: base.labelSmall?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
  );
}
