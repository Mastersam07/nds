import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

void main() {
  final brands = {
    'Naija Green': NdsColors.naijaGreen,
    'Naija Red': NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaRed),
    'Naija Yellow': NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaYellow),
    'Custom #FDD700': NdsColors.naijaGreen.withBrand(NdsBrandScale.fromSeed(const Color(0xFFFDD700))),
    'Custom #C2A400': NdsColors.naijaGreen.withBrand(NdsBrandScale.fromSeed(const Color(0xFFC2A400))),
    'Custom #FFF59D': NdsColors.naijaGreen.withBrand(NdsBrandScale.fromSeed(const Color(0xFFFFF59D))),
  };

  group('every brand meets WCAG contrast on the page', () {
    for (final MapEntry(key: name, value: c) in brands.entries) {
      test(name, () {
        final canvas = c.surfaceCanvas;
        expect(ndsContrast(c.controlSelected, canvas), greaterThanOrEqualTo(3), reason: 'selected control (1.4.11)');
        expect(ndsContrast(c.borderFocus, canvas), greaterThanOrEqualTo(3), reason: 'focus ring (1.4.11)');
        expect(ndsContrast(c.onControlSelected, c.controlSelected), greaterThanOrEqualTo(3), reason: 'tick or dot');
        expect(ndsContrast(c.textLink, canvas), greaterThanOrEqualTo(4.5), reason: 'link text (1.4.3)');
      });
    }
  });

  test('Naija Green is unchanged', () {
    const green = NdsColors.naijaGreen;
    final rebranded = green.withBrand(NdsBrandScale.naijaGreen);
    expect(green.controlSelected, green.primary.base);
    expect(rebranded.controlSelected, green.primary.base);
    expect(rebranded.borderFocus, green.borderFocus);
    expect(green.onControlSelected, green.textWhite);
  });

  test('a light brand keeps its colour as the button fill', () {
    final yellow = NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaYellow);
    expect(yellow.primary.base, NdsBrandScale.naijaYellow.s600);
    expect(yellow.controlSelected, isNot(yellow.primary.base));
  });

  test('withBrand twice does not keep the earlier control shade', () {
    final back = NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaYellow).withBrand(NdsBrandScale.naijaGreen);
    expect(back.controlSelected, NdsBrandScale.naijaGreen.s600);
  });
}
