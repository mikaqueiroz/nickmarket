import 'package:flutter/material.dart';

/// Paleta de cores extraída do protótipo (`nickmarket_prototype.html`).
/// Mantém os nomes das variáveis CSS originais para facilitar a
/// correspondência visual entre o protótipo e o app.
class NickMarketPalette {
  const NickMarketPalette({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.green,
    required this.greenDeep,
    required this.greenTint,
    required this.amber,
    required this.amberTint,
    required this.red,
    required this.redTint,
    required this.line,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color green;
  final Color greenDeep;
  final Color greenTint;
  final Color amber;
  final Color amberTint;
  final Color red;
  final Color redTint;
  final Color line;

  static const light = NickMarketPalette(
    bg: Color(0xFFF6F3EA),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEEE9DA),
    ink: Color(0xFF1C231D),
    inkSoft: Color(0xFF6B7268),
    inkFaint: Color(0xFF9A9F92),
    green: Color(0xFF3F7A5B),
    greenDeep: Color(0xFF2A5A40),
    greenTint: Color(0xFFE4EEE6),
    amber: Color(0xFFDD8F35),
    amberTint: Color(0xFFFBEEDC),
    red: Color(0xFFC1502E),
    redTint: Color(0xFFF7E4DD),
    line: Color(0xFFDCD5C1),
  );

  static const dark = NickMarketPalette(
    bg: Color(0xFF12160F),
    surface: Color(0xFF1A2018),
    surface2: Color(0xFF212820),
    ink: Color(0xFFEFEDE3),
    inkSoft: Color(0xFFA9B0A0),
    inkFaint: Color(0xFF6D7566),
    green: Color(0xFF63A583),
    greenDeep: Color(0xFF8FCBA9),
    greenTint: Color(0xFF1E2C24),
    amber: Color(0xFFE8A960),
    amberTint: Color(0xFF2C2418),
    red: Color(0xFFDD7A5C),
    redTint: Color(0xFF2E1E19),
    line: Color(0xFF2B322A),
  );
}
