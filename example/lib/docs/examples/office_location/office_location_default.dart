import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class OfficeLocationDefaultExample extends StatelessWidget {
  const OfficeLocationDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsOfficeLocation(
      contact: NdsContactBlock(
        heading: 'Visit us',
        items: [
          NdsContactItem.address(const [
            NdsContactEntry(
              region: 'Federal Capital Territory',
              text: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
            ),
          ]),
          NdsContactItem.hours('Monday to Friday, 8am to 4pm\nClosed on public holidays'),
          NdsContactItem.phone([NdsContactLink(label: '0800 000 0000', onPressed: () {})]),
        ],
      ),
      // Your map widget, such as one from package:google_maps_flutter, with
      // one marker centred on the office.
      map: NdsMapEmbed(
        title: 'Map showing the Federal Secretariat, Abuja',
        map: const MapStandIn(),
        onDirections: () {},
      ),
    );
  }
}
