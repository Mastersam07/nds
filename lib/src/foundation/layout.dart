import 'package:flutter/foundation.dart';

import 'tokens.dart';

part 'layout.g.dart';

enum NdsDevice {
  mobile,
  tablet,
  desktop;

  static NdsDevice fromWidth(double width) {
    if (width >= NdsBreakpoints.desktop) return .desktop;
    if (width >= NdsBreakpoints.tablet) return .tablet;
    return .mobile;
  }
}

/// Device-dependent grid and layout tokens.
///
/// Design guidance: https://www.design.gov.ng/foundations/spacing/
@immutable
class NdsLayout {
  const NdsLayout({
    required this.device,
    required this.gridColumns,
    required this.gridGutter,
    required this.gridMargin,
    required this.containerMax,
    required this.sectionGap,
    required this.blockGap,
    required this.cardPadding,
    required this.navHeight,
  });

  factory NdsLayout.forDevice(NdsDevice device) => switch (device) {
    .mobile => _mobileLayout,
    .tablet => _tabletLayout,
    .desktop => _desktopLayout,
  };

  final NdsDevice device;
  final int gridColumns;

  /// Space between columns.
  final double gridGutter;

  /// Minimum page side margin.
  final double gridMargin;

  /// Maximum content width on every device. Content centres beyond it.
  final double containerMax;

  /// Vertical space between page sections.
  final double sectionGap;

  /// Space between groups inside a section.
  final double blockGap;

  /// Inset for cards, panels and modals.
  final double cardPadding;

  /// Top navigation bar height.
  final double navHeight;

  bool get isMobile => device == .mobile;
  bool get isWide => device != .mobile;
}
