# Tabs

Splits related content on one screen into panels people switch between.

NDS spec: `tabs`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/tabs/

## Guidance

- Each panel starts with a heading repeating its label.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `tabs` | `List<NdsTab>` | – | 2 to 5 tabs, each a `label` and `content`. |
| `initialIndex / index` | `int` | 0 | Uncontrolled or controlled selection. |
| `onChanged` | `ValueChanged<int>?` | – | Called when a tab opens. |
| `semanticLabel` | `String?` | – | Says what the tabs are about. |

## Default

The 4px bar, not the colour, shows the open tab. Arrow keys move between tabs.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TabsDefaultExample extends StatelessWidget {
  const TabsDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsTabs(
      semanticLabel: 'Passport services',
      tabs: [
        NdsTab(label: 'Eligibility', content: Text('You can apply if you are a Nigerian citizen with a valid NIN.')),
        NdsTab(
          label: 'Documents',
          content: Text('Bring your NIN slip, birth certificate and two passport photographs.'),
        ),
        NdsTab(
          label: 'Fees',
          content: Text('The fee depends on the number of pages and how long the passport is valid.'),
        ),
      ],
    );
  }
}
```
