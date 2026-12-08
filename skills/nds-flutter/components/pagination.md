# Pagination

Moves through a long list split into pages.

NDS spec: `pagination`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/pagination/

## Guidance

- Use pagination for lists of more than about 20 items, such as search results or publications.
- Don't use it for form steps. Use Continue and Back.
- Put it after the list, left-aligned, with one pager per list.
- Show the range above the list, like "Showing 61–70 of 196 results".
- Use "Previous" and "Next", not "Back", "Older" or bare arrows.
- After a page change, move focus to the result count or list heading, and put the page number in the title.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `currentPage` | `int` | – | From 1 to `totalPages`. |
| `totalPages` | `int` | – | Hide pagination when there is one page. |
| `onPageChanged` | `ValueChanged<int>` | – | Called with the new page. |
| `type` | `NdsPaginationType` | numbered | numbered or prevNext. |
| `behaviour` | `–` | – | Every number shows up to 7 pages on wide screens; an ellipsis stands for two or more pages. Previous and Next are hidden, not disabled, at the ends, and can't be focused. |

## Numbered

The current page is filled. Labels hide on phones.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class PaginationNumberedExample extends StatefulWidget {
  const PaginationNumberedExample({super.key});

  @override
  State<PaginationNumberedExample> createState() => _PaginationNumberedExampleState();
}

class _PaginationNumberedExampleState extends State<PaginationNumberedExample> {
  int _page = 7;

  @override
  Widget build(BuildContext context) =>
      NdsPagination(currentPage: _page, totalPages: 20, onPageChanged: (p) => setState(() => _page = p));
}
```

## Previous and next

"Page 1 of 4" between the links.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class PaginationPrevNextExample extends StatefulWidget {
  const PaginationPrevNextExample({super.key});

  @override
  State<PaginationPrevNextExample> createState() => _PaginationPrevNextExampleState();
}

class _PaginationPrevNextExampleState extends State<PaginationPrevNextExample> {
  int _page = 1;

  @override
  Widget build(BuildContext context) => NdsPagination(
    type: .prevNext,
    currentPage: _page,
    totalPages: 4,
    onPageChanged: (p) => setState(() => _page = p),
  );
}
```
