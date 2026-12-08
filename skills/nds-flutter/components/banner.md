# Banner

A full-width bar for site-wide announcements, or to mark an official government service.

NDS spec: `banner`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/banner/

## Guidance

- Put the official banner at the very top of every screen of a government service.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsBanner.official` | `constructor` | – | `officialText`, `knowText`, `onKnow`. |
| `NdsBanner.siteWide` | `constructor` | – | `message` (90 characters at most on mobile), `linkText`, `onLink`, `onDismiss`. |

## Official and site-wide

The official banner uses the shield in Naija Green.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BannerTypesExample extends StatefulWidget {
  const BannerTypesExample({super.key});

  @override
  State<BannerTypesExample> createState() => _BannerTypesExampleState();
}

class _BannerTypesExampleState extends State<BannerTypesExample> {
  bool _showAnnouncement = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        NdsBanner.official(onKnow: () {}),
        const SizedBox(height: NdsSpacing.s200),
        if (_showAnnouncement)
          NdsBanner.siteWide(
            message: 'New passport fees apply from 1 January 2027.',
            linkText: 'See the new fees',
            onLink: () {},
            onDismiss: () => setState(() => _showAnnouncement = false),
          )
        else
          NdsButton(
            label: 'Show announcement again',
            variant: .tertiary,
            onPressed: () => setState(() => _showAnnouncement = true),
          ),
      ],
    );
  }
}
```
