# Contact block

The organisation's email, phone, address and opening hours in one block, for a contact page or a footer.

NDS spec: `contact-block`. Category: Content.

Design guidance: https://www.design.gov.ng/components/contact-block/

## Guidance

- Use the full block on contact and service pages, and the compact one in sidebars and footers.
- Give the office's general enquiry details, not a named person's.
- List up to 3 numbers or offices under one label. Link to a page for more.
- Label addresses by purpose, like "Visiting addresses".
- Group phone digits, like 0800 123 4567, and say if a number is toll free.
- Write hours in words: "Monday to Friday, 8am to 4pm". Put closed days on their own line.
- Make phone numbers and email addresses the link text, opening the dialler or mail app.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `List<NdsContactItem>` | – | Use `.email`, `.phone`, `.address` and `.hours`, or the main constructor with an icon. |
| `heading` | `String?` | Contact us | Use the right level for the page. Null leaves it out. |
| `type` | `NdsContactBlockType` | full | full or compact. |

## Full

Row labels and large links. Several offices list one entry per region, under "Visiting addresses".

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ContactBlockFullExample extends StatelessWidget {
  const ContactBlockFullExample({super.key});

  @override
  Widget build(BuildContext context) => NdsContactBlock(
    items: [
      NdsContactItem.email('info@example.gov.ng', onPressed: () {}),
      NdsContactItem.phone([
        NdsContactLink(label: '0800 000 0000', onPressed: () {}),
        NdsContactLink(label: '0800 000 0001', onPressed: () {}),
      ]),
      NdsContactItem.address(const [
        NdsContactEntry(
          region: 'Federal Capital Territory',
          text: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
        ),
        NdsContactEntry(region: 'Lagos', text: 'Alausa Secretariat, Block 5\nIkeja'),
        NdsContactEntry(region: 'Kano', text: 'Audu Bako Secretariat\nKano'),
      ], label: 'Visiting addresses'),
      NdsContactItem.hours('Monday to Friday, 8am to 4pm\nClosed on public holidays'),
    ],
  );
}
```

## Compact

Labels for screen readers only, smaller text and medium links, for sidebars.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ContactBlockCompactExample extends StatelessWidget {
  const ContactBlockCompactExample({super.key});

  @override
  Widget build(BuildContext context) => NdsContactBlock(
    type: .compact,
    items: [
      NdsContactItem.email('info@example.gov.ng', onPressed: () {}),
      NdsContactItem.phone([NdsContactLink(label: '0800 000 0000', onPressed: () {})]),
      NdsContactItem.address(const [
        NdsContactEntry(region: 'Federal Capital Territory', text: 'Federal Secretariat, Phase 1, Abuja'),
      ]),
    ],
  );
}
```
