# Card

One self-contained item, such as a news story, a service or a report.

NDS spec: `card`. Category: Content.

Design guidance: https://www.design.gov.ng/components/card/

## Guidance

- Use a card for one self-contained item with a title and a short summary, often in a set people scan.
- Use a table for lists people compare or sort, an alert for urgent messages, and a person card for people.
- Make the title say what the item is. Avoid "Learn more" or "Click here".
- Keep the body to one or two sentences and the caption to one short line, like a date.
- Don't put buttons or links inside a clickable card. The whole card is one link, named by its title.
- Give images a description, or mark them as decorative.
- Keep the parts and their order the same across a set.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title / body / caption` | `String?` | – | Caption is one line, like the date. |
| `onPressed` | `VoidCallback?` | – | Makes the whole card a link. |
| `media` | `Widget?` | – | Cropped to `mediaAspectRatio` (default 4:3). |
| `horizontal` | `bool` | false | Media at the side on wide layouts. |
| `size` | `NdsCardSize` | small | small or large. |
| `padding` | `NdsCardPadding` | padded | padded or fullBleed. |
| `actions` | `List<Widget>` | – | Static cards only: one link, or one or two buttons. |

## Clickable and static

Clickable cards are one link named by the title. Static cards may carry actions.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CardDefaultExample extends StatelessWidget {
  const CardDefaultExample({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cards = [
        NdsCard(
          caption: '3 December 2026',
          title: 'New passport offices open in Kano and Enugu',
          body: 'Two new offices cut the wait for capture appointments in the north and east.',
          onPressed: () {},
        ),
        NdsCard(
          title: 'Renew your passport',
          body: 'Apply online if your passport expires within a year.',
          actions: [NdsButton(label: 'Start now', size: .sm, onPressed: () {})],
        ),
        NdsCard(
          size: .large,
          title: 'Annual report 2025',
          body: 'How we spent our budget and what we delivered.',
          onPressed: () {},
        ),
      ];
      final columns = constraints.maxWidth >= 720 ? 3 : 1;
      return Wrap(
        spacing: NdsSpacing.s200,
        runSpacing: NdsSpacing.s200,
        children: [
          for (final card in cards)
            SizedBox(width: (constraints.maxWidth - NdsSpacing.s200 * (columns - 1)) / columns, child: card),
        ],
      );
    },
  );
}
```

## With media

Side-by-side from 640px; full-bleed for grids.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CardMediaExample extends StatelessWidget {
  const CardMediaExample({super.key});

  @override
  Widget build(BuildContext context) {
    final photo = Container(
      width: 400,
      height: 300,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [NdsPalette.brand700, NdsPalette.brand300],
          begin: .topLeft,
          end: .bottomRight,
        ),
      ),
    );
    return Column(
      mainAxisSize: .min,
      children: [
        NdsCard(
          media: photo,
          caption: 'Guide',
          title: 'Prepare for your capture appointment',
          body: 'What to bring, what to wear and how long it takes.',
          horizontal: true,
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s300),
        SizedBox(
          width: 320,
          child: NdsCard(
            media: photo,
            mediaAspectRatio: 16 / 9,
            padding: .fullBleed,
            title: 'Watch: applying online',
            body: 'A two-minute walkthrough of the form.',
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}
```
