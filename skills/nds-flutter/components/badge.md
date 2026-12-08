# Badge

A compact label for status, category or count.

NDS spec: `badge`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/badge/

## Guidance

- Use a badge to label a status or category, show a count, or show a filter people can remove.
- Don't use a badge for sentences or messages. Use an alert, toast or banner.
- Don't make a badge a button or link. Only dismissible badges, for filters, can be pressed.
- Keep labels to one or two words in sentence case, and use one word per status everywhere.
- Say the status in words. Never rely on colour alone.
- Say what a numeric badge counts, in nearby text and in `countLabel`.
- Name what the remove button removes: "Remove Lagos filter".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | One or two words, sentence case. |
| `variant` | `NdsBadgeVariant` | neutral | neutral, info, success, warning or error. |
| `icon` | `NdsIconData?` | – | Leading icon on standard badges. |
| `NdsBadge.numeric` | `constructor` | – | `count` and `countLabel` (what it counts, for screen readers). |
| `NdsBadge.dismissible` | `constructor` | – | `onRemove` and `removeLabel`, like "Remove Lagos filter". |

## Variants

Use the same variant for the same status everywhere.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BadgeVariantsExample extends StatelessWidget {
  const BadgeVariantsExample({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: NdsSpacing.s100,
    runSpacing: NdsSpacing.s100,
    alignment: .center,
    children: [
      NdsBadge(label: 'Draft'),
      NdsBadge(label: 'In review', variant: .info),
      NdsBadge(label: 'Approved', variant: .success),
      NdsBadge(label: 'Action needed', variant: .warning),
      NdsBadge(label: 'Rejected', variant: .error),
    ],
  );
}
```

## Icon, numeric and dismissible

Dismissible badges remove a filter.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BadgeTypesExample extends StatefulWidget {
  const BadgeTypesExample({super.key});

  @override
  State<BadgeTypesExample> createState() => _BadgeTypesExampleState();
}

class _BadgeTypesExampleState extends State<BadgeTypesExample> {
  final Set<String> _filters = {'Lagos', 'Abuja'};

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NdsSpacing.s100,
    runSpacing: NdsSpacing.s100,
    crossAxisAlignment: .center,
    alignment: .center,
    children: [
      NdsBadge(label: 'Verified', variant: .success, icon: NdsIcons.success),
      const NdsBadge.numeric(count: 12, countLabel: 'unread messages', variant: .info),
      for (final f in _filters)
        NdsBadge.dismissible(
          label: f,
          removeLabel: 'Remove $f filter',
          onRemove: () => setState(() => _filters.remove(f)),
        ),
    ],
  );
}
```
