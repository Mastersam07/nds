# Contact block

The organisation's email, phone, address and opening hours in one block, for a contact page or a footer.

NDS spec: `contact-block`. Category: Content.

Design guidance: https://www.design.gov.ng/components/contact-block/

## Guidance

- Give general enquiries, not a named person's details.
- Make phone numbers and email addresses actions that open the dialler or mail app.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `List<NdsContactItem>` | – | Use `.email`, `.phone`, `.address` and `.hours`, or the main constructor with an icon. |
| `heading` | `String?` | Contact us | Use the right level for the page. Null leaves it out. |
| `type` | `NdsContactBlockType` | full | full or compact. |

## Full

Row labels and large links. Several offices list one entry per region.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ContactBlockFullExample extends StatelessWidget {
  const ContactBlockFullExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsContactBlock(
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
        ], label: 'Offices'),
        NdsContactItem.hours('Monday to Friday, 8am to 4pm\nClosed on public holidays'),
      ],
    );
  }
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
  Widget build(BuildContext context) {
    return NdsContactBlock(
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
}
```
