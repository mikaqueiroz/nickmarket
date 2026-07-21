import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tokens visuais do NickMarket que não têm um lugar natural no
/// [ColorScheme]/[TextTheme] padrão do Material 3 (tons "tint" dos chips,
/// o motivo de "recibo" com perfuração, e a tipografia monoespaçada usada
/// para preços). Acessível via `Theme.of(context).extension<NickMarketColors>()`.
@immutable
class NickMarketColors extends ThemeExtension<NickMarketColors> {
  const NickMarketColors({
    required this.palette,
    required this.priceStyle,
    required this.priceStyleLarge,
    required this.eyebrowStyle,
    required this.cardRadius,
    required this.receiptRadius,
    required this.controlRadius,
  });

  final NickMarketPalette palette;

  /// Estilo monoespaçado (IBM Plex Mono) usado em valores de preço, ex. "R$ 24,90".
  final TextStyle priceStyle;

  /// Variante maior do [priceStyle], usada em destaques como o total economizado no mês.
  final TextStyle priceStyleLarge;

  /// Rótulo pequeno em caixa alta (mono), ex. "ECONOMIZADO ESTE MÊS".
  final TextStyle eyebrowStyle;

  final double cardRadius;
  final double receiptRadius;
  final double controlRadius;

  factory NickMarketColors.light() => NickMarketColors.fromPalette(NickMarketPalette.light);

  factory NickMarketColors.dark() => NickMarketColors.fromPalette(NickMarketPalette.dark);

  factory NickMarketColors.fromPalette(NickMarketPalette palette) {
    return NickMarketColors(
      palette: palette,
      priceStyle: GoogleFonts.ibmPlexMono(
        fontWeight: FontWeight.w600,
        color: palette.ink,
      ),
      priceStyleLarge: GoogleFonts.ibmPlexMono(
        fontWeight: FontWeight.w600,
        fontSize: 24,
        color: palette.greenDeep,
      ),
      eyebrowStyle: GoogleFonts.ibmPlexMono(
        fontWeight: FontWeight.w600,
        fontSize: 11,
        letterSpacing: 0.6,
        color: palette.inkFaint,
      ),
      cardRadius: 16,
      receiptRadius: 20,
      controlRadius: 14,
    );
  }

  @override
  NickMarketColors copyWith({
    NickMarketPalette? palette,
    TextStyle? priceStyle,
    TextStyle? priceStyleLarge,
    TextStyle? eyebrowStyle,
    double? cardRadius,
    double? receiptRadius,
    double? controlRadius,
  }) {
    return NickMarketColors(
      palette: palette ?? this.palette,
      priceStyle: priceStyle ?? this.priceStyle,
      priceStyleLarge: priceStyleLarge ?? this.priceStyleLarge,
      eyebrowStyle: eyebrowStyle ?? this.eyebrowStyle,
      cardRadius: cardRadius ?? this.cardRadius,
      receiptRadius: receiptRadius ?? this.receiptRadius,
      controlRadius: controlRadius ?? this.controlRadius,
    );
  }

  @override
  NickMarketColors lerp(ThemeExtension<NickMarketColors>? other, double t) {
    if (other is! NickMarketColors) return this;
    // As paletas são discretas (claro/escuro), então não há necessidade de
    // interpolar cor a cor — o Flutter troca de tema instantaneamente aqui.
    return t < 0.5 ? this : other;
  }
}
