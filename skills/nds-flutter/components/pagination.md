# Pagination

Moves through a long list split into pages.

NDS spec: `pagination`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/pagination/

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `currentPage` | `int` | – | From 1 to `totalPages`. |
| `totalPages` | `int` | – | Hide pagination when there is one page. |
| `onPageChanged` | `ValueChanged<int>` | – | Called with the new page. |
| `type` | `NdsPaginationType` | numbered | numbered or prevNext. |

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
  Widget build(BuildContext context) {
    return NdsPagination(currentPage: _page, totalPages: 20, onPageChanged: (p) => setState(() => _page = p));
  }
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
  Widget build(BuildContext context) {
    return NdsPagination(
      type: .prevNext,
      currentPage: _page,
      totalPages: 4,
      onPageChanged: (p) => setState(() => _page = p),
    );
  }
}
```
