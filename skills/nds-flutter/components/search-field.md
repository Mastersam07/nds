# Search field

Site or list search with a submit button joined to the field.

NDS spec: `search-field`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/search-field/

## Guidance

- Search has no error state. An empty search shows a message, not an error.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `onSubmitted` | `ValueChanged<String>` | – | Called on the button or the keyboard search action. |
| `placeholder` | `String` | Search website | Say what it searches, like "Search services". |
| `showLabel` | `bool` | false | Show the label above, for a results page. |
| `label` | `String` | Search | Accessible name; visible only with `showLabel`. |

## Default, labelled and disabled

The submit button turns Naija Green while the field is focused.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class SearchFieldDefaultExample extends StatelessWidget {
  const SearchFieldDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          NdsSearchField(
            placeholder: 'Search services',
            onSubmitted: (q) =>
                NdsToast.show(context, message: q.isEmpty ? 'Enter a word to search for.' : 'Searching for "$q"'),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSearchField(
            label: 'Search publications',
            showLabel: true,
            placeholder: 'Search publications',
            onSubmitted: (_) {},
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSearchField(enabled: false, onSubmitted: (_) {}),
        ],
      ),
    );
  }
}
```
