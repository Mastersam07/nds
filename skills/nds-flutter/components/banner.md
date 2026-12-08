# Banner

A full-width bar for site-wide announcements, or to mark an official government service.

NDS spec: `banner`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/banner/

## Guidance

- Put the official banner at the very top of every screen of a government service, above the header. It can't be dismissed.
- Use a site-wide banner only for time-bound notices that affect more than one page, like planned maintenance.
- Say what and when: "Online services unavailable Saturday 8 November, 10pm to 2am."
- Aim for one line of about 45 characters, and 90 at most on phones.
- Include one link at most, named by where it goes. No buttons.
- Show one site-wide banner at a time, and remove it when it expires.
- Don't use a banner for marketing, cookie choices, or a problem on one page (use an alert).

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsBanner.official` | `constructor` | – | `officialText`, `knowText`, `onKnow`. Reads "An official website of the Federal Government of Nigeria", shortened to "Official government website" on phones. |
| `NdsBanner.siteWide` | `constructor` | – | `message` (90 characters at most on mobile), `linkText`, `onLink`, `onDismiss`. |
| `officialTextShort` | `String` | Official government website | Shown on phones. |
| `semanticLabel` | `String?` | Official website / Site announcement | Names the banner region. |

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
  Widget build(BuildContext context) => Column(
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
```
