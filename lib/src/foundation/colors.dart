import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'tokens.dart';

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

  static NdsActionColors lerp(NdsActionColors a, NdsActionColors b, double t) {
    return NdsActionColors(
      base: Color.lerp(a.base, b.base, t)!,
      hover: Color.lerp(a.hover, b.hover, t)!,
      pressed: Color.lerp(a.pressed, b.pressed, t)!,
      subtle: Color.lerp(a.subtle, b.subtle, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      disabled: Color.lerp(a.disabled, b.disabled, t)!,
    );
  }
}

@immutable
class NdsStatusColors {
  const NdsStatusColors({
    required this.background,
    required this.surface,
    required this.border,
  });

  /// Panel background.
  final Color background;

  /// Solid fill, icons and text.
  final Color surface;

  /// Outline; also a fill for hairlines and dividers.
  final Color border;

  static NdsStatusColors lerp(NdsStatusColors a, NdsStatusColors b, double t) {
    return NdsStatusColors(
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      border: Color.lerp(a.border, b.border, t)!,
    );
  }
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
    info: NdsStatusColors(
      background: Color(0xFFF4F7FE),
      surface: Color(0xFF235BE6),
      border: Color(0xFFD5E1FA),
    ),
    infoHover: Color(0xFF1D49BF),
    infoPressed: Color(0xFF183A99),
    success: NdsStatusColors(
      background: Color(0xFFE6F5EE),
      surface: Color(0xFF007345),
      border: Color(0xFF99D5B8),
    ),
    warning: NdsStatusColors(
      background: Color(0xFFFFFBEB),
      surface: Color(0xFFA16207),
      border: Color(0xFFFEF08A),
    ),
    error: NdsStatusColors(
      background: Color(0xFFFFF5F5),
      surface: Color(0xFFD32F2F),
      border: Color(0xFFFDD8D8),
    ),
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

  Color get staticWhite => NdsPalette.white;
  Color get staticBlack => NdsPalette.black;
  Color get staticNaijaGreen => NdsPalette.naijaGreen;
  Color get staticNaijaRed => NdsPalette.naijaRed;
  Color get staticNaijaYellow => NdsPalette.naijaYellow;

  NdsStatusColors status(NdsStatus status) => switch (status) {
        NdsStatus.info => info,
        NdsStatus.success => success,
        NdsStatus.warning => warning,
        NdsStatus.error => error,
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
  }) {
    return NdsColors(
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
    );
  }

  static NdsColors lerp(NdsColors a, NdsColors b, double t) {
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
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
      primary: NdsActionColors.lerp(a.primary, b.primary, t),
      secondary: NdsActionColors.lerp(a.secondary, b.secondary, t),
      tertiary: NdsActionColors.lerp(a.tertiary, b.tertiary, t),
      info: NdsStatusColors.lerp(a.info, b.info, t),
      infoHover: c(a.infoHover, b.infoHover),
      infoPressed: c(a.infoPressed, b.infoPressed),
      success: NdsStatusColors.lerp(a.success, b.success, t),
      warning: NdsStatusColors.lerp(a.warning, b.warning, t),
      error: NdsStatusColors.lerp(a.error, b.error, t),
      brand900: c(a.brand900, b.brand900),
      scrim: c(a.scrim, b.scrim),
    );
  }
}

enum NdsStatus { info, success, warning, error }