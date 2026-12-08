import 'package:flutter/widgets.dart';

import 'icon_data.dart';
import 'tokens.dart';

/// Paints an [NdsIconData] in the current text colour unless [color] is set.
///
/// Icons are decorative by default. Pass [semanticLabel] only when the icon
/// carries meaning that no visible text gives.
///
/// Design guidance: https://www.design.gov.ng/foundations/icons/
class NdsIcon extends StatelessWidget {
  const NdsIcon(
    this.icon, {
    super.key,
    this.size = NdsIconSize.md,
    this.color,
    this.semanticLabel,
  });

  final NdsIconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF171717);
    final painted = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _NdsIconPainter(icon, resolved)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painted);
    return Semantics(label: semanticLabel, image: true, child: ExcludeSemantics(child: painted));
  }
}

class _NdsIconPainter extends CustomPainter {
  _NdsIconPainter(this.icon, this.color);

  final NdsIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final vb = icon.viewBox;
    canvas.save();
    canvas.scale(size.width / vb.width, size.height / vb.height);
    canvas.translate(-vb.left, -vb.top);
    for (final shape in icon.shapes) {
      final paint = Paint()
        ..color = color
        ..isAntiAlias = true;
      final stroke = shape.strokeWidth;
      if (stroke != null) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;
      }
      canvas.drawPath(shape.path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NdsIconPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
