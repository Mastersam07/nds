# Office location

The written address beside a map, with a directions link. The map supports the address; it never replaces it.

NDS spec: `map-embed`. Category: Patterns.

Design guidance: https://www.design.gov.ng/patterns/office-location/

## Guidance

- Always show the written address.
- Show the unavailable state when map cookies are declined.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsOfficeLocation` | `widget` | – | `contact` (usually `NdsContactBlock`) and `map` (usually `NdsMapEmbed`). |
| `NdsMapEmbed.title` | `String` | – | Names the place, like "Map showing the ministry, Abuja". |
| `NdsMapEmbed.state` | `NdsMapEmbedState` | interactive | interactive, static, loading or unavailable. |
| `NdsMapEmbed.map` | `Widget?` | – | Your map widget or image, with one marker centred on the office. |
| `NdsMapEmbed.onDirections` | `VoidCallback?` | – | Opens directions in a maps app. |

## Default

Details on the left on wide screens; the map comes first on phones.

```dart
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
```

## Static, loading and unavailable

When the map can't load, the frame points people to the address and the link.

```dart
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
```
