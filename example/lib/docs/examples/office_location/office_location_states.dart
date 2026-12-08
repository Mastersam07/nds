import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class OfficeLocationStatesExample extends StatelessWidget {
  const OfficeLocationStatesExample({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'Map showing the Federal Secretariat, Abuja';
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        // Static: an image. The whole frame opens the directions.
        NdsMapEmbed(title: title, state: .static, map: const MapStandIn(), onDirections: () {}),
        const SizedBox(height: NdsSpacing.s400),
        NdsMapEmbed(title: title, state: .loading, onDirections: () {}),
        const SizedBox(height: NdsSpacing.s400),
        // The map failed or map cookies were declined.
        NdsMapEmbed(title: title, state: .unavailable, onDirections: () {}),
      ],
    );
  }
}
