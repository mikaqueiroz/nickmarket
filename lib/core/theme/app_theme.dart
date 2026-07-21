import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'nickmarket_theme_extension.dart';

/// Constrói os [ThemeData] claro/escuro do NickMarket a partir da paleta e
/// tipografia extraídas do protótipo. Mantém os dois temas simétricos:
/// qualquer token novo deve ser adicionado nos dois.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(NickMarketPalette.light, Brightness.light);

  static ThemeData dark() => _build(NickMarketPalette.dark, Brightness.dark);

  static ThemeData _build(NickMarketPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.green,
      onPrimary: Colors.white,
      secondary: palette.amber,
      onSecondary: palette.ink,
      tertiary: palette.red,
      onTertiary: Colors.white,
      error: palette.red,
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.surface2,
      onSurfaceVariant: palette.inkSoft,
      outline: palette.line,
      outlineVariant: palette.line,
    );

    final textTheme = buildTextTheme(palette.ink);
    final nickMarketColors = NickMarketColors.fromPalette(palette);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bg,
      textTheme: textTheme,
      extensions: [nickMarketColors],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.bg,
        foregroundColor: palette.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(nickMarketColors.cardRadius),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.greenTint,
        labelStyle: nickMarketColors.eyebrowStyle.copyWith(color: palette.greenDeep, fontSize: 11),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(nickMarketColors.controlRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.line, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(nickMarketColors.controlRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.line, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.green, width: 1.5),
        ),
        labelStyle: TextStyle(color: palette.inkSoft, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.greenTint,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? palette.green : palette.inkFaint,
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: palette.line, thickness: 1, space: 1),
    );
  }
}
