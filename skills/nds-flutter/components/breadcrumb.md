# Breadcrumb

Shows where a screen sits, so people can go back up a level.

NDS spec: `breadcrumb`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/breadcrumb/

## Guidance

- Use a breadcrumb on sites more than two levels deep. Put it under the header, above the page heading.
- Don't use it on the home page or for steps in a form. Use a back link there.
- Call the first link "Home", and use each page's title as its link text.
- Never cut a title short with "…". The ellipsis only stands for hidden levels.
- Show the same trail however people arrived. If a page sits in two places, pick the main one.
- On phones, name the parent: "‹ Births and deaths", not "‹ Back".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `List<NdsCrumb>` | – | From Home to the parent, in order. |
| `current` | `String` | – | The screen people are on. Not a link. |
| `mobile` | `NdsBreadcrumbMobile` | parent | parent or trail on small screens. |
| `collapse` | `bool` | true | Collapse long trails. |
| `keyboard` | `–` | – | After the ellipsis expands the trail, focus moves to the first revealed level. |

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
