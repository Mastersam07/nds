# Search field

Site or list search with a submit button joined to the field.

NDS spec: `search-field`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/search-field/

## Guidance

- Use it for site search in the header, or to search long lists like services and publications.
- Say what it searches in the placeholder: "Search services", not "Search…".
- On a results page, show the label and say what was searched: "12 results for 'passport'".
- When nothing matches, suggest checking the spelling and link to the full list.
- Hide search when it isn't available. Don't show it disabled.
- Search has no error state. An empty search shows a message, not an error.
- Don't use it to filter a short list or to ask a form question.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `onSubmitted` | `ValueChanged<String>` | – | Called on the button or the keyboard search action. |
| `placeholder` | `String` | Search website | Say what it searches, like "Search services". |
| `showLabel` | `bool` | false | Show the label above, for a results page. |
| `label` | `String` | Search | Accessible name; visible only with `showLabel`. |
| `keyboard` | `–` | – | Escape clears the field. |

## Default and labelled

The submit button turns Naija Green while the field is focused.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class SearchFieldDefaultExample extends StatelessWidget {
  const SearchFieldDefaultExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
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
      ],
    ),
  );
}
```
