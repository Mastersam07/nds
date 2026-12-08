# Footer

The last thing on every screen: who runs the service, where to find contact details, policies and the main sections.

NDS spec: `footer`. Category: Layout.

Design guidance: https://www.design.gov.ng/components/footer/

## Guidance

- Use one footer at the bottom of every screen, with one layout per site.
- Always include the legal links, in the standard order, and the copyright line.
- Use plain group names like "Services", "About us" or "News and media".
- Give general enquiry details, not a person's, so they stay valid when staff change.
- Link only to the organisation's own social accounts, each named in text.
- Make Cookie settings reopen the cookie banner.
- Don't copy the whole menu into the footer.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `layout` | `NdsFooterLayout` | columns | columns, split, compact or twoTone. One layout per site. |
| `name / prefix / logo / onHome` | `String / String? / Widget? / VoidCallback?` | – | The identity. |
| `parentName / onParent` | `String? / VoidCallback?` | – | An agency's parent ministry, in split. |
| `groups` | `List<NdsFooterGroup>` | – | Up to four groups of up to six links. |
| `contact` | `NdsFooterContact?` | – | General enquiries: email, phone and address. |
| `social` | `List<NdsSocialLink>` | – | Official accounts only. |
| `legal` | `List<NdsFooterLink>` | – | Privacy policy, cookie settings, accessibility statement, terms of use, freedom of information. |
| `copyright` | `String` | – | One line, like "© 2026 Organisation name". No "All rights reserved". |
| `maxWidth` | `double?` | – | Caps the content width. Null uses the full width. |
| `NdsFooterLink.isButton` | `bool` | false | Announce the entry as a button, as for "Cookie settings". |
| `semanticLabel` | `String` | Site footer | Names the footer. |

## Columns

Identity and social, link groups with contact details, then the legal row.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterColumnsExample extends StatelessWidget {
  const FooterColumnsExample({super.key});

  @override
  Widget build(BuildContext context) => NdsFooter(
    layout: .columns,
    prefix: 'Federal Ministry of',
    name: 'Example Affairs',
    copyright: '© 2026 Federal Ministry of Example Affairs',
    logo: const ArmsStandIn(),
    onHome: () {},
    groups: [
      NdsFooterGroup(
        heading: 'Services',
        links: [
          NdsFooterLink(label: 'Passports', onPressed: () {}),
          NdsFooterLink(label: 'Births and deaths', onPressed: () {}),
          NdsFooterLink(label: 'Fees and payments', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'About us',
        links: [
          NdsFooterLink(label: 'Who we are', onPressed: () {}),
          NdsFooterLink(label: 'Leadership', onPressed: () {}),
          NdsFooterLink(label: 'Careers', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'News and media',
        links: [
          NdsFooterLink(label: 'Press releases', onPressed: () {}),
          NdsFooterLink(label: 'Publications', onPressed: () {}),
        ],
      ),
    ],
    contact: NdsFooterContact(
      email: 'info@example.gov.ng',
      onEmail: () {},
      phone: '0800 000 0000',
      onPhone: () {},
      region: 'Federal Capital Territory',
      address: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
    ),
    social: [
      NdsSocialLink(platform: .facebook, onPressed: () {}),
      NdsSocialLink(platform: .x, onPressed: () {}),
      NdsSocialLink(platform: .instagram, onPressed: () {}),
      NdsSocialLink(platform: .linkedin, onPressed: () {}),
      NdsSocialLink(platform: .youtube, onPressed: () {}),
    ],
    legal: [
      NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
      // Cookie settings reopens the banner, so it is a button.
      NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
      NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
      NdsFooterLink(label: 'Terms of use', onPressed: () {}),
    ],
  );
}
```

## Split

For agencies: identity, parent ministry, contact and social beside the link groups.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterSplitExample extends StatelessWidget {
  const FooterSplitExample({super.key});

  @override
  Widget build(BuildContext context) => NdsFooter(
    layout: .split,
    name: 'Example Records Agency',
    parentName: 'Federal Ministry of Example Affairs',
    onParent: () {},
    copyright: '© 2026 Example Records Agency',
    logo: const ArmsStandIn(),
    onHome: () {},
    groups: [
      NdsFooterGroup(
        heading: 'Services',
        links: [
          NdsFooterLink(label: 'Passports', onPressed: () {}),
          NdsFooterLink(label: 'Births and deaths', onPressed: () {}),
          NdsFooterLink(label: 'Fees and payments', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'About us',
        links: [
          NdsFooterLink(label: 'Who we are', onPressed: () {}),
          NdsFooterLink(label: 'Leadership', onPressed: () {}),
          NdsFooterLink(label: 'Careers', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'News and media',
        links: [
          NdsFooterLink(label: 'Press releases', onPressed: () {}),
          NdsFooterLink(label: 'Publications', onPressed: () {}),
        ],
      ),
    ],
    contact: NdsFooterContact(
      email: 'info@example.gov.ng',
      onEmail: () {},
      phone: '0800 000 0000',
      onPhone: () {},
      region: 'Federal Capital Territory',
      address: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
    ),
    social: [
      NdsSocialLink(platform: .facebook, onPressed: () {}),
      NdsSocialLink(platform: .x, onPressed: () {}),
      NdsSocialLink(platform: .instagram, onPressed: () {}),
      NdsSocialLink(platform: .linkedin, onPressed: () {}),
      NdsSocialLink(platform: .youtube, onPressed: () {}),
    ],
    legal: [
      NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
      // Cookie settings reopens the banner, so it is a button.
      NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
      NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
      NdsFooterLink(label: 'Terms of use', onPressed: () {}),
    ],
  );
}
```

## Compact

Identity, social and the legal row only.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterCompactExample extends StatelessWidget {
  const FooterCompactExample({super.key});

  @override
  Widget build(BuildContext context) => NdsFooter(
    layout: .compact,
    prefix: 'Federal Ministry of',
    name: 'Example Affairs',
    copyright: '© 2026 Federal Ministry of Example Affairs',
    logo: const ArmsStandIn(),
    onHome: () {},
    social: [
      NdsSocialLink(platform: .facebook, onPressed: () {}),
      NdsSocialLink(platform: .x, onPressed: () {}),
      NdsSocialLink(platform: .instagram, onPressed: () {}),
      NdsSocialLink(platform: .linkedin, onPressed: () {}),
      NdsSocialLink(platform: .youtube, onPressed: () {}),
    ],
    legal: [
      NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
      // Cookie settings reopens the banner, so it is a button.
      NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
      NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
      NdsFooterLink(label: 'Terms of use', onPressed: () {}),
    ],
  );
}
```

## Two-tone

Contact and links on a light band; identity and legal on a darker band.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterTwoToneExample extends StatelessWidget {
  const FooterTwoToneExample({super.key});

  @override
  Widget build(BuildContext context) => NdsFooter(
    layout: .twoTone,
    prefix: 'Federal Ministry of',
    name: 'Example Affairs',
    copyright: '© 2026 Federal Ministry of Example Affairs',
    logo: const ArmsStandIn(),
    onHome: () {},
    groups: [
      NdsFooterGroup(
        heading: 'Services',
        links: [
          NdsFooterLink(label: 'Passports', onPressed: () {}),
          NdsFooterLink(label: 'Births and deaths', onPressed: () {}),
          NdsFooterLink(label: 'Fees and payments', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'About us',
        links: [
          NdsFooterLink(label: 'Who we are', onPressed: () {}),
          NdsFooterLink(label: 'Leadership', onPressed: () {}),
          NdsFooterLink(label: 'Careers', onPressed: () {}),
        ],
      ),
      NdsFooterGroup(
        heading: 'News and media',
        links: [
          NdsFooterLink(label: 'Press releases', onPressed: () {}),
          NdsFooterLink(label: 'Publications', onPressed: () {}),
        ],
      ),
    ],
    contact: NdsFooterContact(
      email: 'info@example.gov.ng',
      onEmail: () {},
      phone: '0800 000 0000',
      onPhone: () {},
      region: 'Federal Capital Territory',
      address: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
    ),
    social: [
      NdsSocialLink(platform: .facebook, onPressed: () {}),
      NdsSocialLink(platform: .x, onPressed: () {}),
      NdsSocialLink(platform: .instagram, onPressed: () {}),
      NdsSocialLink(platform: .linkedin, onPressed: () {}),
      NdsSocialLink(platform: .youtube, onPressed: () {}),
    ],
    legal: [
      NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
      // Cookie settings reopens the banner, so it is a button.
      NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
      NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
      NdsFooterLink(label: 'Terms of use', onPressed: () {}),
    ],
  );
}
```
