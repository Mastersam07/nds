import 'dart:ui';

import 'package:flutter/foundation.dart';

@immutable
class NdsIconShape {
  const NdsIconShape.fill(this.path) : strokeWidth = null;

  const NdsIconShape.stroke(this.path, {required double width}) : strokeWidth = width;

  /// Geometry in the icon's view box coordinates.
  final Path path;

  /// Null for filled shapes.
  final double? strokeWidth;
}

/// Vector icon geometry. Paths are in [viewBox] units and scaled at paint time.
@immutable
class NdsIconData {
  const NdsIconData({required this.name, required this.viewBox, required this.shapes});

  final String name;
  final Rect viewBox;
  final List<NdsIconShape> shapes;

  @override
  String toString() => 'NdsIconData($name)';
}
