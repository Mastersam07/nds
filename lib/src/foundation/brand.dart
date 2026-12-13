import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'colors.dart';
import 'tokens.dart';

/// The 50–950 brand scale that action colours, links and the focus ring
/// follow.
///
/// [naijaGreen] holds the published NDS values. NDS also names Naija Red
/// and Naija Yellow brand modes but publishes only the green scale, so
/// [NdsBrandScale.fromSeed] builds the others on the green scale's ladder
/// of lightness, with the seed at step 600.
///
/// Design guidance: https://www.design.gov.ng/foundations/color/
@immutable
class NdsBrandScale {
  const NdsBrandScale({
    required this.s50,
    required this.s100,
    required this.s200,
    required this.s300,
    required this.s400,
    required this.s500,
    required this.s600,
    required this.s700,
    required this.s800,
    required this.s900,
    required this.s950,
  });

  static const NdsBrandScale naijaGreen = NdsBrandScale(
    s50: NdsPalette.brand50,
    s100: NdsPalette.brand100,
    s200: NdsPalette.brand200,
    s300: NdsPalette.brand300,
    s400: NdsPalette.brand400,
    s500: NdsPalette.brand500,
    s600: NdsPalette.brand600,
    s700: NdsPalette.brand700,
    s800: NdsPalette.brand800,
    s900: NdsPalette.brand900,
    s950: NdsPalette.brand950,
  );

  /// Derived from Naija Red. Not a published NDS scale.
  static final NdsBrandScale naijaRed = .fromSeed(NdsPalette.naijaRed);

  /// Derived from Naija Yellow. Not a published NDS scale. White text fails
  /// contrast on it, so [NdsColors.withBrand] puts dark text on its fills.
  static final NdsBrandScale naijaYellow = .fromSeed(NdsPalette.naijaYellow);

  factory NdsBrandScale.fromSeed(Color seed) {
    final ladder = naijaGreen.steps.map((c) => HSLColor.fromColor(c).lightness).toList();
    final anchor = ladder[6];
    final hsl = HSLColor.fromColor(seed);
    final l = hsl.lightness;
    Color step(int i) {
      final lightness = i < 6 ? l + (ladder[i] - anchor) / (1 - anchor) * (1 - l) : l * ladder[i] / anchor;
      final saturation = i < 3 ? math.min(hsl.saturation, 0.6) : hsl.saturation;
      return hsl.withLightness(lightness.clamp(0.0, 1.0).toDouble()).withSaturation(saturation).toColor();
    }

    return NdsBrandScale(
      s50: step(0),
      s100: step(1),
      s200: step(2),
      s300: step(3),
      s400: step(4),
      s500: step(5),
      s600: seed,
      s700: step(7),
      s800: step(8),
      s900: step(9),
      s950: step(10),
    );
  }

  final Color s50;
  final Color s100;
  final Color s200;
  final Color s300;
  final Color s400;
  final Color s500;
  final Color s600;
  final Color s700;
  final Color s800;
  final Color s900;
  final Color s950;

  List<Color> get steps => [s50, s100, s200, s300, s400, s500, s600, s700, s800, s900, s950];
}

/// WCAG 2 contrast ratio between two opaque colours, from 1 to 21.
double ndsContrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

extension NdsColorsBrand on NdsColors {
  /// These roles on another brand scale: the primary action, links, the
  /// focus ring and the current-page marker. Labels on the fill switch to
  /// dark text where white would fall below 4.5:1. Links step darker until
  /// they reach 4.5:1 on the canvas, and selected controls and the focus ring
  /// until they reach 3:1. Override the ring with `copyWith(borderFocus:)`,
  /// for example to keep a navy ring on a gold brand.
  NdsColors withBrand(NdsBrandScale brand) {
    final onFill = ndsContrast(textWhite, brand.s600) >= 4.5 ? textWhite : textPrimary;
    // The first shade dark enough for its job on the page: 4.5:1 for link
    // text, 3:1 for controls and the focus ring (WCAG 1.4.3, 1.4.11).
    // A seed so light that even its darkest shade fails falls back to the
    // text colour, so contrast always holds.
    Color firstReaching(double ratio, List<Color> shades) =>
        shades.firstWhere((shade) => ndsContrast(shade, surfaceCanvas) >= ratio, orElse: () => textPrimary);
    final darker = [brand.s600, brand.s700, brand.s800, brand.s900, brand.s950];
    final control = firstReaching(3, darker);
    return copyWith(
      textLink: firstReaching(4.5, darker),
      borderFocus: firstReaching(3, [brand.s500, ...darker]),
      // Light brands keep their colour as the button fill but draw selected
      // controls in a darker shade, so they stay visible on the page.
      control: control,
      brand900: brand.s900,
      primary: NdsActionColors(
        base: brand.s600,
        hover: brand.s700,
        pressed: brand.s800,
        subtle: brand.s50,
        border: brand.s600,
        text: onFill,
        disabled: primary.disabled,
      ),
    );
  }
}
