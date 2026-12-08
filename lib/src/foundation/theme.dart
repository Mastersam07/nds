import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'layout.dart';
import 'typography.dart';

@immutable
class NdsThemeData {
  NdsThemeData({
    NdsColors? colors,
    this.device = NdsDevice.mobile,
    this.fontFamily,
    this.fontFamilyFallback,
    this.fontBuilder,
    NdsTypography? typography,
    NdsLayout? layout,
  })  : colors = colors ?? NdsColors.naijaGreen,
        typography = typography ??
            NdsTypography.forDevice(
              device,
              fontFamily: fontFamily,
              fontFamilyFallback: fontFamilyFallback,
              fontBuilder: fontBuilder,
            ),
        layout = layout ?? NdsLayout.forDevice(device);

  final NdsColors colors;
  final NdsDevice device;

  /// NDS asks for Inter when available and the system stack otherwise.
  /// Leave null to use the platform font, or bundle Inter and name it here.
  final String? fontFamily;
  final List<String>? fontFamilyFallback;

  /// Sets the face for each style, for fonts whose family name depends on
  /// the weight, as with `google_fonts`:
  /// `NdsThemeData(fontBuilder: (s) => GoogleFonts.inter(textStyle: s))`.
  final TextStyle Function(TextStyle style)? fontBuilder;
  final NdsTypography typography;
  final NdsLayout layout;
  final Map<NdsDevice, NdsThemeData> _variants = {};

  /// Same theme with device-dependent type and layout for [device].
  NdsThemeData forDevice(NdsDevice device) {
    if (device == this.device) return this;
    return _variants[device] ??= NdsThemeData(
      colors: colors,
      device: device,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontBuilder: fontBuilder,
    );
  }

  /// [style] in the theme's face, for a style changed after it left
  /// [typography], such as a different weight.
  TextStyle font(TextStyle style) => fontBuilder?.call(style) ?? style;

  NdsThemeData copyWith({
    NdsColors? colors,
    NdsDevice? device,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    TextStyle Function(TextStyle style)? fontBuilder,
  }) {
    return NdsThemeData(
      colors: colors ?? this.colors,
      device: device ?? this.device,
      fontFamily: fontFamily ?? this.fontFamily,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      fontBuilder: fontBuilder ?? this.fontBuilder,
    );
  }

  TextStyle get baseTextStyle => font(typography.bodyMedium).copyWith(
        color: colors.textPrimary,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        decoration: TextDecoration.none,
      );
}

/// Provides [NdsThemeData] to descendants.
///
/// With [responsive] on (the default) the device-dependent type scale and
/// layout follow the width of the nearest [MediaQuery].
class NdsTheme extends StatelessWidget {
  const NdsTheme({
    super.key,
    required this.data,
    this.responsive = true,
    required this.child,
  });

  final NdsThemeData data;
  final bool responsive;
  final Widget child;

  static NdsThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_NdsThemeScope>();
    assert(scope != null, 'No NdsTheme found. Wrap your app in NdsApp or NdsTheme.');
    return scope!.data;
  }

  static NdsThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_NdsThemeScope>()?.data;
  }

  @override
  Widget build(BuildContext context) {
    var resolved = data;
    if (responsive) {
      final width = MediaQuery.maybeSizeOf(context)?.width;
      if (width != null) resolved = data.forDevice(NdsDevice.fromWidth(width));
    }
    return _NdsThemeScope(
      data: resolved,
      child: DefaultTextStyle(
        style: resolved.baseTextStyle,
        child: IconTheme(
          data: IconThemeData(color: resolved.colors.textPrimary, size: 20),
          child: child,
        ),
      ),
    );
  }
}

class _NdsThemeScope extends InheritedWidget {
  const _NdsThemeScope({required this.data, required super.child});

  final NdsThemeData data;

  @override
  bool updateShouldNotify(_NdsThemeScope oldWidget) => !identical(data, oldWidget.data);
}

extension NdsThemeContext on BuildContext {
  NdsThemeData get nds => NdsTheme.of(this);
}
