import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'tokens.dart';

/// [Color.lerp] is only null when both ends are null.
Color _lerpColor(Color a, Color b, double t) => Color.lerp(a, b, t) ?? b;

@immutable
class NdsActionColors {
  const NdsActionColors({
    required this.base,
    required this.hover,
    required this.pressed,
    required this.subtle,
    required this.border,
    required this.text,
    required this.disabled,
  });

  final Color base;
  final Color hover;
  final Color pressed;
  final Color subtle;
  final Color border;
  final Color text;
  final Color disabled;

  static NdsActionColors lerp(NdsActionColors a, NdsActionColors b, double t) => NdsActionColors(
    base: _lerpColor(a.base, b.base, t),
    hover: _lerpColor(a.hover, b.hover, t),
    pressed: _lerpColor(a.pressed, b.pressed, t),
    subtle: _lerpColor(a.subtle, b.subtle, t),
    border: _lerpColor(a.border, b.border, t),
    text: _lerpColor(a.text, b.text, t),
    disabled: _lerpColor(a.disabled, b.disabled, t),
  );
}

@immutable
class NdsStatusColors {
  const NdsStatusColors({required this.background, required this.surface, required this.border});

  /// Panel background.
  final Color background;

  /// Solid fill, icons and text.
  final Color surface;

  /// Outline; also a fill for hairlines and dividers.
  final Color border;

  static NdsStatusColors lerp(NdsStatusColors a, NdsStatusColors b, double t) => NdsStatusColors(
    background: _lerpColor(a.background, b.background, t),
    surface: _lerpColor(a.surface, b.surface, t),
    border: _lerpColor(a.border, b.border, t),
  );
}

/// NDS colour roles: text, surface, border, action and status.
///
/// These are the only colours components use. Names and values follow the
/// NDS `color.*` tokens exactly.
///
/// Design guidance: https://www.design.gov.ng/foundations/color/
@immutable
class NdsColors {
  const NdsColors({
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.textWhite,
    required this.textLink,
    required this.surfaceCanvas,
    required this.surfaceSubtle,
    required this.surfaceMuted,
    required this.surfaceContainer,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderSubtle,
    required this.borderDivider,
    required this.borderDark,
    required this.borderFocus,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.info,
    required this.infoHover,
    required this.infoPressed,
    required this.success,
    required this.warning,
    required this.error,
    required this.brand900,
    required this.scrim,
    this.control,
  });

  static const NdsColors naijaGreen = NdsColors(
    textPrimary: Color(0xFF171717),
    textSecondary: Color(0xFF5C5C5C),
    textMuted: Color(0xFF5C5C5C),
    textDisabled: Color(0xFFA3A3A3),
    textWhite: Color(0xFFFDFDFD),
    textLink: Color(0xFF007345),
    surfaceCanvas: Color(0xFFFDFDFD),
    surfaceSubtle: Color(0xFFFAFAFA),
    surfaceMuted: Color(0xFFF5F5F5),
    surfaceContainer: Color(0xFFEBEBEB),
    borderDefault: Color(0xFFD1D1D1),
    borderStrong: Color(0xFF7B7B7B),
    borderSubtle: Color(0xFFEBEBEB),
    borderDivider: Color(0xFFEBEBEB),
    borderDark: Color(0xFF292929),
    borderFocus: NdsPalette.brand500,
    primary: NdsActionColors(
      base: Color(0xFF007345),
      hover: Color(0xFF005C37),
      pressed: Color(0xFF00452A),
      subtle: Color(0xFFE6F5EE),
      border: Color(0xFF007345),
      text: Color(0xFFFDFDFD),
      disabled: Color(0xFFEBEBEB),
    ),
    secondary: NdsActionColors(
      base: Color(0xFF292929),
      hover: Color(0xFF333333),
      pressed: Color(0xFF1C1C1C),
      subtle: Color(0xFFF5F5F5),
      border: Color(0xFF333333),
      text: Color(0xFFFDFDFD),
      disabled: Color(0xFFEBEBEB),
    ),
    tertiary: NdsActionColors(
      base: Color(0xFFFAFAFA),
      hover: Color(0xFFEBEBEB),
      pressed: Color(0xFFD1D1D1),
      subtle: Color(0xFFF5F5F5),
      border: Color(0xFFEBEBEB),
      text: Color(0xFF1C1C1C),
      disabled: Color(0xFFEBEBEB),
    ),
    info: NdsStatusColors(background: Color(0xFFF4F7FE), surface: Color(0xFF235BE6), border: Color(0xFFD5E1FA)),
    infoHover: Color(0xFF1D49BF),
    infoPressed: Color(0xFF183A99),
    success: NdsStatusColors(background: Color(0xFFE6F5EE), surface: Color(0xFF007345), border: Color(0xFF99D5B8)),
    warning: NdsStatusColors(background: Color(0xFFFFFBEB), surface: Color(0xFFA16207), border: Color(0xFFFEF08A)),
    error: NdsStatusColors(background: Color(0xFFFFF5F5), surface: Color(0xFFD32F2F), border: Color(0xFFFDD8D8)),
    brand900: NdsPalette.brand900,
    scrim: Color(0x80171717),
  );

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;
  final Color textWhite;
  final Color textLink;

  final Color surfaceCanvas;
  final Color surfaceSubtle;
  final Color surfaceMuted;
  final Color surfaceContainer;

  /// Cards and layout edges. Decorative only.
  final Color borderDefault;

  /// Field and control borders. Meets 3:1.
  final Color borderStrong;
  final Color borderSubtle;
  final Color borderDivider;

  /// Active field border.
  final Color borderDark;

  /// Keyboard focus ring.
  final Color borderFocus;

  final NdsActionColors primary;
  final NdsActionColors secondary;
  final NdsActionColors tertiary;

  final NdsStatusColors info;
  final Color infoHover;
  final Color infoPressed;
  final NdsStatusColors success;
  final NdsStatusColors warning;
  final NdsStatusColors error;

  /// Text on the current page marker in pagination.
  final Color brand900;

  /// Modal backdrop: static black at 50%.
  final Color scrim;

  /// The selected state of radios, checkboxes, toggles and stepper markers.
  /// Null uses [primary]'s base, as the published Naija Green does.
  /// [NdsColorsBrand.withBrand] sets it when the brand's fill is too light to
  /// reach 3:1 on the page (WCAG 1.4.11).
  final Color? control;

  /// What selected controls are drawn in: [control], or the primary fill.
  Color get controlSelected => control ?? primary.base;

  /// A tick or dot on [controlSelected]: white or dark, whichever contrasts
  /// more.
  Color get onControlSelected {
    double ratio(Color a, Color b) {
      final (la, lb) = (a.computeLuminance(), b.computeLuminance());
      final (hi, lo) = la > lb ? (la, lb) : (lb, la);
      return (hi + 0.05) / (lo + 0.05);
    }

    final fill = controlSelected;
    return ratio(textWhite, fill) >= ratio(textPrimary, fill) ? textWhite : textPrimary;
  }

  Color get staticWhite => NdsPalette.white;
  Color get staticBlack => NdsPalette.black;
  Color get staticNaijaGreen => NdsPalette.naijaGreen;
  Color get staticNaijaRed => NdsPalette.naijaRed;
  Color get staticNaijaYellow => NdsPalette.naijaYellow;

  NdsStatusColors status(NdsStatus status) => switch (status) {
    .info => info,
    .success => success,
    .warning => warning,
    .error => error,
  };

  NdsColors copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? textWhite,
    Color? textLink,
    Color? surfaceCanvas,
    Color? surfaceSubtle,
    Color? surfaceMuted,
    Color? surfaceContainer,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderSubtle,
    Color? borderDivider,
    Color? borderDark,
    Color? borderFocus,
    NdsActionColors? primary,
    NdsActionColors? secondary,
    NdsActionColors? tertiary,
    NdsStatusColors? info,
    Color? infoHover,
    Color? infoPressed,
    NdsStatusColors? success,
    NdsStatusColors? warning,
    NdsStatusColors? error,
    Color? brand900,
    Color? scrim,
    Color? control,
  }) => NdsColors(
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    textWhite: textWhite ?? this.textWhite,
    textLink: textLink ?? this.textLink,
    surfaceCanvas: surfaceCanvas ?? this.surfaceCanvas,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    borderDefault: borderDefault ?? this.borderDefault,
    borderStrong: borderStrong ?? this.borderStrong,
    borderSubtle: borderSubtle ?? this.borderSubtle,
    borderDivider: borderDivider ?? this.borderDivider,
    borderDark: borderDark ?? this.borderDark,
    borderFocus: borderFocus ?? this.borderFocus,
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    tertiary: tertiary ?? this.tertiary,
    info: info ?? this.info,
    infoHover: infoHover ?? this.infoHover,
    infoPressed: infoPressed ?? this.infoPressed,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    brand900: brand900 ?? this.brand900,
    scrim: scrim ?? this.scrim,
    control: control ?? this.control,
  );

  static NdsColors lerp(NdsColors a, NdsColors b, double t) {
    Color c(Color x, Color y) => _lerpColor(x, y, t);
    return NdsColors(
      textPrimary: c(a.textPrimary, b.textPrimary),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textMuted: c(a.textMuted, b.textMuted),
      textDisabled: c(a.textDisabled, b.textDisabled),
      textWhite: c(a.textWhite, b.textWhite),
      textLink: c(a.textLink, b.textLink),
      surfaceCanvas: c(a.surfaceCanvas, b.surfaceCanvas),
      surfaceSubtle: c(a.surfaceSubtle, b.surfaceSubtle),
      surfaceMuted: c(a.surfaceMuted, b.surfaceMuted),
      surfaceContainer: c(a.surfaceContainer, b.surfaceContainer),
      borderDefault: c(a.borderDefault, b.borderDefault),
      borderStrong: c(a.borderStrong, b.borderStrong),
      borderSubtle: c(a.borderSubtle, b.borderSubtle),
      borderDivider: c(a.borderDivider, b.borderDivider),
      borderDark: c(a.borderDark, b.borderDark),
      borderFocus: c(a.borderFocus, b.borderFocus),
      primary: .lerp(a.primary, b.primary, t),
      secondary: .lerp(a.secondary, b.secondary, t),
      tertiary: .lerp(a.tertiary, b.tertiary, t),
      info: .lerp(a.info, b.info, t),
      infoHover: c(a.infoHover, b.infoHover),
      infoPressed: c(a.infoPressed, b.infoPressed),
      success: .lerp(a.success, b.success, t),
      warning: .lerp(a.warning, b.warning, t),
      error: .lerp(a.error, b.error, t),
      brand900: c(a.brand900, b.brand900),
      scrim: c(a.scrim, b.scrim),
      control: switch ((a.control, b.control)) {
        (null, null) => null,
        _ => c(a.controlSelected, b.controlSelected),
      },
    );
  }
}

enum NdsStatus { info, success, warning, error }
