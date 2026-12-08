# Accordion

Headers that each open and close a panel of related content.

NDS spec: `accordion`. Category: Content.

Design guidance: https://www.design.gov.ng/components/accordion/

## Guidance

- Use an accordion for short, parallel sections people scan, such as FAQs, or details most people can skip.
- Don't hide content everyone needs, like terms or deadlines. Use headings instead.
- Use tabs for views of equal weight, and headings for steps done in order.
- Keep titles short and in sentence case, with the keywords first.
- Keep panels short and link out for long content.
- Leave out instructions like "Click to expand".
- Don't close other panels when one opens.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `String` | – | Says what is inside, as a question or short phrase. |
| `content / child` | `String? / Widget?` | – | The panel. |
| `initiallyOpen` | `bool` | false | Start open. |
| `open / onChanged` | `bool? / ValueChanged<bool>?` | – | Controlled mode. |
| `semantics` | `–` | – | Each header is announced as a heading and a button, with its expanded state. |

## Group

Panels open and close independently.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AccordionGroupExample extends StatelessWidget {
  const AccordionGroupExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 560),
    child: NdsAccordionGroup(
      children: [
        NdsAccordion(
          title: 'Who can apply?',
          initiallyOpen: true,
          content: 'Any Nigerian citizen aged 18 or over with a National Identification Number.',
        ),
        NdsAccordion(
          title: 'How long does it take?',
          content: 'Most applications are processed within six weeks of your capture appointment.',
        ),
        NdsAccordion(
          title: 'Can someone collect it for me?',
          content: 'No. You must collect your passport in person so we can confirm your identity.',
        ),
      ],
    ),
  );
}
```
