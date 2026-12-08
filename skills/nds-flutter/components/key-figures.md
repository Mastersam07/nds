# Key figures

A row of numbers with short labels that shows results at a glance.

NDS spec: `key-figures`. Category: Content.

Design guidance: https://www.design.gov.ng/components/key-figures/

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `figures` | `List<NdsKeyFigure>` | – | Value and label pairs. |
| `source` | `String?` | – | Where the figures come from, and the date. |
| `alignStart` | `bool` | false | Left-aligned, for cards. |
| `divider` | `bool` | true | Lines between figures. |
| `countUp` | `bool` | true | Animate numbers. |

## Default

Numbers count up once; reduced motion shows them at once.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class KeyFiguresDefaultExample extends StatelessWidget {
  const KeyFiguresDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsKeyFigures(
      figures: [
        NdsKeyFigure(value: '1,284,301', label: 'Passports issued'),
        NdsKeyFigure(value: '37', label: 'Offices nationwide'),
        NdsKeyFigure(value: '96%', label: 'Processed within six weeks'),
      ],
      source: 'Source: Nigeria Immigration Service, January to November 2026.',
    );
  }
}
```
