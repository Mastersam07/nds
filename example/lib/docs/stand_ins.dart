import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

/// Stand-ins for artwork the docs can't ship. A real service passes the
/// approved coat of arms, its logo, photos, a map widget or a video poster.

/// Where the coat of arms goes. Use the approved artwork from
/// design.gov.ng in your app, for example `Image.asset(...)`.
class ArmsStandIn extends StatelessWidget {
  const ArmsStandIn({super.key});

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    return Container(
      width: 66,
      height: 56,
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        border: Border.all(color: c.borderStrong),
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
      ),
      alignment: Alignment.center,
      child: Text('Arms', style: NdsTheme.of(context).typography.labelSmall.copyWith(color: c.textSecondary)),
    );
  }
}

/// Where an organisation's logo or seal goes.
class LogoStandIn extends StatelessWidget {
  const LogoStandIn({super.key, this.label = 'Logo', this.width = 120, this.height = 44, this.round = false});

  final String label;
  final double width;
  final double height;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.primary.subtle,
        border: Border.all(color: c.primary.border),
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: round ? null : const BorderRadius.all(Radius.circular(NdsRadius.r050)),
      ),
      alignment: Alignment.center,
      child: Text(label, style: NdsTheme.of(context).typography.labelSmall.copyWith(color: c.textLink)),
    );
  }
}

/// A head-and-shoulders photo: initials on a tint.
class PhotoStandIn extends StatelessWidget {
  const PhotoStandIn({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Container(
      width: 240,
      height: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [NdsPalette.brand100, NdsPalette.brand300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(initials, style: theme.typography.displaySmall.copyWith(color: NdsPalette.brand800)),
    );
  }
}

/// A map: streets and a pin, drawn as a placeholder for a real map widget.
class MapStandIn extends StatelessWidget {
  const MapStandIn({super.key});

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    return CustomPaint(
      painter: _StreetsPainter(road: c.surfaceCanvas, block: c.surfaceMuted),
      child: Center(child: NdsIcon(NdsIcons.mapPin, size: 32, color: c.error.surface)),
    );
  }
}

class _StreetsPainter extends CustomPainter {
  _StreetsPainter({required this.road, required this.block});

  final Color road;
  final Color block;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = block);
    final paint = Paint()
      ..color = road
      ..strokeWidth = 10;
    for (var x = 40.0; x < size.width; x += 120) {
      canvas.drawLine(Offset(x, 0), Offset(x + 60, size.height), paint);
    }
    for (var y = 30.0; y < size.height; y += 90) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 20), paint);
    }
  }

  @override
  bool shouldRepaint(_StreetsPainter old) => old.road != road || old.block != block;
}

/// A video poster frame.
class PosterStandIn extends StatelessWidget {
  const PosterStandIn({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 640,
      height: 360,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [NdsPalette.brand800, NdsPalette.brand400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}
