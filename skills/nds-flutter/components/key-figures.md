# Key figures

A row of numbers with short labels that shows results at a glance.

NDS spec: `key-figures`. Category: Content.

Design guidance: https://www.design.gov.ng/components/key-figures/

## Guidance

- Use key figures for headline results with a clear source and date, usually three in a row.
- Don't show more than four figures in a row, or figures without a source.
- Use exact figures, like 1,748, not "over 1,700".
- Show the unit in the number or the label, and say briefly what it counts.
- Show results, not targets.
- Give the source and date in `source`.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `figures` | `List<NdsKeyFigure>` | – | Value and label pairs. |
| `source` | `String?` | – | Where the figures come from, and the date. |
| `alignStart` | `bool` | false | Left-aligned, for cards. |
| `divider` | `bool` | true | Lines between figures. |
| `countUp` | `bool` | true | Animate numbers. |

## Default

Numbers count up once; reduced motion shows them at once. Figures stack when they don't fit side by side, and a number never breaks across lines.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class KeyFiguresDefaultExample extends StatelessWidget {
  const KeyFiguresDefaultExample({super.key});

  @override
  Widget build(BuildContext context) => const NdsKeyFigures(
    figures: [
      NdsKeyFigure(value: '1,284,301', label: 'Passports issued'),
      NdsKeyFigure(value: '37', label: 'Offices nationwide'),
      NdsKeyFigure(value: '96%', label: 'Processed within six weeks'),
    ],
    source: 'Source: Nigeria Immigration Service, January to November 2026.',
  );
}
```
