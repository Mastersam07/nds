import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'layout.dart';

part 'typography.g.dart';

/// The 29 NDS text styles. Display, headline and the larger title styles
/// change size by device, exactly as the NDS CSS does at its breakpoints.
///
/// Design guidance: https://www.design.gov.ng/foundations/typography/
@immutable
class NdsTypography {
  const NdsTypography({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleLargeRegular,
    required this.titleMedium,
    required this.titleMediumRegular,
    required this.titleSmall,
    required this.titleSmallRegular,
    required this.bodyLarge,
    required this.bodyLargeEmphasized,
    required this.bodyMedium,
    required this.bodyMediumEmphasized,
    required this.bodySmall,
    required this.bodySmallEmphasized,
    required this.labelLarge,
    required this.labelLargeRegular,
    required this.labelLargeEmphasized,
    required this.labelMedium,
    required this.labelMediumRegular,
    required this.labelMediumEmphasized,
    required this.labelSmall,
    required this.labelSmallRegular,
    required this.labelSmallEmphasized,
    required this.utilityCaption,
    required this.utilityOverline,
  });

  factory NdsTypography.forDevice(
    NdsDevice device, {
    String? fontFamily,
    List<String>? fontFamilyFallback,
    TextStyle Function(TextStyle style)? fontBuilder,
  }) {
    final base = switch (device) {
      NdsDevice.mobile => _mobile,
      NdsDevice.tablet => _tablet,
      NdsDevice.desktop => _desktop,
    };
    var result = base;
    if (fontFamily != null || fontFamilyFallback != null) {
      result = result.apply(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback);
    }
    if (fontBuilder != null) result = result.map(fontBuilder);
    return result;
  }

  /// Hero headline, one per page.
  final TextStyle displayLarge;

  /// Campaign headline.
  final TextStyle displayMedium;

  /// Section opener.
  final TextStyle displaySmall;

  /// Page title.
  final TextStyle headlineLarge;

  /// Section heading.
  final TextStyle headlineMedium;

  /// Sub-section heading.
  final TextStyle headlineSmall;

  /// Card title.
  final TextStyle titleLarge;
  final TextStyle titleLargeRegular;

  /// Small card title.
  final TextStyle titleMedium;
  final TextStyle titleMediumRegular;

  /// Group headings, legends, list titles.
  final TextStyle titleSmall;
  final TextStyle titleSmallRegular;

  /// Lead paragraphs.
  final TextStyle bodyLarge;
  final TextStyle bodyLargeEmphasized;

  /// Default body text and form values.
  final TextStyle bodyMedium;
  final TextStyle bodyMediumEmphasized;

  /// Hints and supporting text.
  final TextStyle bodySmall;

  /// Error messages.
  final TextStyle bodySmallEmphasized;

  /// Buttons, links, tags, navigation.
  final TextStyle labelLarge;
  final TextStyle labelLargeRegular;
  final TextStyle labelLargeEmphasized;
  final TextStyle labelMedium;
  final TextStyle labelMediumRegular;

  /// Table headers and contact labels.
  final TextStyle labelMediumEmphasized;

  /// Tags. Smallest label size.
  final TextStyle labelSmall;
  final TextStyle labelSmallRegular;
  final TextStyle labelSmallEmphasized;

  /// Captions, timestamps. Smallest text size.
  final TextStyle utilityCaption;

  /// Eyebrows above headings. Set in uppercase.
  final TextStyle utilityOverline;

  List<TextStyle> get _all => [
        displayLarge,
        displayMedium,
        displaySmall,
        headlineLarge,
        headlineMedium,
        headlineSmall,
        titleLarge,
        titleLargeRegular,
        titleMedium,
        titleMediumRegular,
        titleSmall,
        titleSmallRegular,
        bodyLarge,
        bodyLargeEmphasized,
        bodyMedium,
        bodyMediumEmphasized,
        bodySmall,
        bodySmallEmphasized,
        labelLarge,
        labelLargeRegular,
        labelLargeEmphasized,
        labelMedium,
        labelMediumRegular,
        labelMediumEmphasized,
        labelSmall,
        labelSmallRegular,
        labelSmallEmphasized,
        utilityCaption,
        utilityOverline,
      ];

  static NdsTypography _fromList(List<TextStyle> s) {
    return NdsTypography(
      displayLarge: s[0],
      displayMedium: s[1],
      displaySmall: s[2],
      headlineLarge: s[3],
      headlineMedium: s[4],
      headlineSmall: s[5],
      titleLarge: s[6],
      titleLargeRegular: s[7],
      titleMedium: s[8],
      titleMediumRegular: s[9],
      titleSmall: s[10],
      titleSmallRegular: s[11],
      bodyLarge: s[12],
      bodyLargeEmphasized: s[13],
      bodyMedium: s[14],
      bodyMediumEmphasized: s[15],
      bodySmall: s[16],
      bodySmallEmphasized: s[17],
      labelLarge: s[18],
      labelLargeRegular: s[19],
      labelLargeEmphasized: s[20],
      labelMedium: s[21],
      labelMediumRegular: s[22],
      labelMediumEmphasized: s[23],
      labelSmall: s[24],
      labelSmallRegular: s[25],
      labelSmallEmphasized: s[26],
      utilityCaption: s[27],
      utilityOverline: s[28],
    );
  }

  NdsTypography apply({String? fontFamily, List<String>? fontFamilyFallback}) {
    return _fromList([
      for (final style in _all)
        style.copyWith(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback),
    ]);
  }

  NdsTypography map(TextStyle Function(TextStyle style) transform) {
    return _fromList([for (final style in _all) transform(style)]);
  }

  static NdsTypography lerp(NdsTypography a, NdsTypography b, double t) {
    final xs = a._all;
    final ys = b._all;
    return _fromList([
      for (var i = 0; i < xs.length; i++) TextStyle.lerp(xs[i], ys[i], t)!,
    ]);
  }

  static List<String> get styleNames => _styleNames;
}
