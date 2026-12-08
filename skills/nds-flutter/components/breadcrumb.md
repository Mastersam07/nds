# Breadcrumb

Shows where a screen sits, so people can go back up a level.

NDS spec: `breadcrumb`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/breadcrumb/

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `List<NdsCrumb>` | – | From Home to the parent, in order. |
| `current` | `String` | – | The screen people are on. Not a link. |
| `mobile` | `NdsBreadcrumbMobile` | parent | parent or trail on small screens. |
| `collapse` | `bool` | true | Collapse long trails. |

## Trail, collapsed and parent

Trails over four steps collapse; tap the ellipsis to expand. On phones the default shows one ‹ Parent link.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BreadcrumbDefaultExample extends StatelessWidget {
  const BreadcrumbDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final trail = [
      NdsCrumb(label: 'Home', onPressed: () {}),
      NdsCrumb(label: 'Services', onPressed: () {}),
      NdsCrumb(label: 'Passports', onPressed: () {}),
      NdsCrumb(label: 'Renewals', onPressed: () {}),
    ];
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        NdsBreadcrumb(items: trail.take(2).toList(), current: 'Passports', mobile: .trail),
        const SizedBox(height: NdsSpacing.s200),
        NdsBreadcrumb(items: trail, current: 'Renew an adult passport', mobile: .trail),
        const SizedBox(height: NdsSpacing.s200),
        NdsBreadcrumb(items: trail, current: 'Renew an adult passport'),
      ],
    );
  }
}
```
