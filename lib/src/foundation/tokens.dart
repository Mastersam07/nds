import 'dart:ui';

/// Raw NDS palette values from `@nigerian-design-system/tokens` 1.2.0.
///
/// Widgets never read these directly; they read [NdsColors] roles from the
/// theme so a site can re-theme without touching components.
abstract final class NdsPalette {
  static const Color brand50 = Color(0xFFE6F5EE);
  static const Color brand100 = Color(0xFFC2E7D5);
  static const Color brand200 = Color(0xFF99D5B9);
  static const Color brand300 = Color(0xFF6FBF98);
  static const Color brand400 = Color(0xFF3DA778);
  static const Color brand500 = Color(0xFF008751);
  static const Color brand600 = Color(0xFF007345);
  static const Color brand700 = Color(0xFF005C37);
  static const Color brand800 = Color(0xFF00452A);
  static const Color brand900 = Color(0xFF002F1B);
  static const Color brand950 = Color(0xFF001C10);

  static const Color naijaGreen = Color(0xFF007345);
  static const Color naijaRed = Color(0xFFD32F2F);
  static const Color naijaYellow = Color(0xFFCA8A04);
  static const Color white = Color(0xFFFDFDFD);
  static const Color black = Color(0xFF171717);
}

/// 4px-based spacing scale. `s100` is 8px, `s050` is 4px.
///
/// Design guidance: https://www.design.gov.ng/foundations/spacing/
abstract final class NdsSpacing {
  static const double s0 = 0;
  static const double s025 = 2;
  static const double s050 = 4;
  static const double s075 = 6;
  static const double s100 = 8;
  static const double s150 = 12;
  static const double s200 = 16;
  static const double s250 = 20;
  static const double s300 = 24;
  static const double s400 = 32;
  static const double s500 = 40;
  static const double s600 = 48;
  static const double s800 = 64;
  static const double s1000 = 80;
}

/// Design guidance: https://www.design.gov.ng/foundations/spacing/
abstract final class NdsRadius {
  /// Hairline rounding.
  static const double r025 = 2;

  /// Fields, buttons, checkboxes, calendar days, tags.
  static const double r050 = 4;

  /// Controls, menus, the calendar, media.
  static const double r100 = 8;

  /// Cards and large containers; radios and toggles.
  static const double r200 = 16;
}

abstract final class NdsBorderWidth {
  static const double thin = 1;

  /// Emphasis stroke. Show state by changing width, never opacity.
  static const double thick = 2;
}

abstract final class NdsIconSize {
  static const double sm = 16;
  static const double md = 20;
}

abstract final class NdsMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
}

abstract final class NdsBreakpoints {
  static const double tablet = 768;
  static const double desktop = 1280;
}
