# Lockup

The coat of arms or the organisation's logo with its name, linking home. It sits at the left of the header.

NDS spec: `lockup`. Category: Layout.

Design guidance: https://www.design.gov.ng/components/lockup/

## Guidance

- Use it in the header and at the top of the footer, as one link home. Not in page content, heroes or cards.
- Use the approved coat of arms only, never redrawn, recoloured or animated. See Foundations, Coat of arms.
- Write the full official name, not an acronym. Leave "Federal Ministry of" out for ministries.
- Don't add taglines or slogans. They belong in page content.
- The arms and seal are decorative here: the name beside them is read out. A logo is labelled with the full name.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `type` | `NdsLockupType` | – | ministry, agency, logoWithName, sealName or governmentService. |
| `name` | `String` | – | The full official name. Leave "Federal Ministry of" out for ministries. |
| `coatOfArms / logo / seal` | `Widget?` | – | The approved artwork, such as `Image.asset`. The package ships none. |
| `onPressed` | `VoidCallback?` | – | Goes to the home page. |
| `prefix` | `String` | Federal Ministry of | Shown above ministry names. |
| `mobile` | `bool?` | – | Mobile sizes. Null follows the screen size. |
| `onPressed null` | `–` | – | Without `onPressed` the lockup is plain labelled content, not a link. |

## Types

The type comes from the site's setup. These use stand-ins: pass the approved artwork.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LockupTypesExample extends StatelessWidget {
  const LockupTypesExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Pass the approved coat of arms and logos, for example Image.asset(...).
    const arms = ArmsStandIn();
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        NdsLockup(type: .ministry, name: 'Example Affairs', coatOfArms: arms, onPressed: () {}),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(type: .agency, name: 'Example Records Agency', coatOfArms: arms, onPressed: () {}),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: .logoWithName,
          name: 'Example Records Agency',
          coatOfArms: arms,
          logo: const LogoStandIn(label: 'Agency logo'),
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: .sealName,
          name: 'Example Standards Commission',
          seal: const LogoStandIn(label: 'Seal', width: 72, height: 72, round: true),
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: .governmentService,
          name: 'Example Postal Service',
          logo: const LogoStandIn(label: 'Service logo', width: 90, height: 56),
          onPressed: () {},
        ),
      ],
    );
  }
}
```

## Mobile

Smaller marks, and the name wraps within 249px.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LockupMobileExample extends StatelessWidget {
  const LockupMobileExample({super.key});

  @override
  Widget build(BuildContext context) => NdsLockup(
    type: .ministry,
    name: 'Example Affairs and Long Names',
    coatOfArms: const ArmsStandIn(),
    mobile: true,
    onPressed: () {},
  );
}
```
