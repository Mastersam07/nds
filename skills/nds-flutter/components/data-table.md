# Data table

Rows and columns people read and compare, like published figures or office details.

NDS spec: `data-table`. Category: Content.

Design guidance: https://www.design.gov.ng/components/data-table/

## Guidance

- Use a table for figures people read and compare. Don't use it for layout or for one value per item.
- Write a caption that says what the table shows, and when.
- Put units in the header, like "Average wait (days)", not in every cell.
- Never leave a cell blank or use a dash or 0 for a missing value. Write "Not available" and say why.
- Name the row in link text, like "Form A for Lagos", not just "Download".
- Give the source and date.
- Right-align numbers and use tabular figures so digits line up.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `caption` | `String` | – | Says what the table shows, and when. |
| `columns` | `List<NdsTableColumn<T>>` | – | Label, `cell`, optional `sortKey`, `numeric`, `flex`. |
| `rows` | `List<T>` | – | Your data. |
| `initialSortColumn` | `int?` | – | Start sorted on a useful column. |
| `behaviour` | `–` | – | Sorting is stable and announced politely, like "Sorted by Wait, ascending". The first column is emphasised as the row header. |

## Sortable

Sortable headers are buttons. Units go in the header. Narrow screens scroll sideways.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class DataTableSortableExample extends StatelessWidget {
  const DataTableSortableExample({super.key});

  @override
  Widget build(BuildContext context) => NdsDataTable<Office>(
    caption: 'Applications by office, November 2026',
    initialSortColumn: 2,
    columns: [
      NdsTableColumn(label: 'Office', cell: (o) => o.name, sortKey: (o) => o.name, flex: 3),
      NdsTableColumn(label: 'State', cell: (o) => o.state, sortKey: (o) => o.state),
      NdsTableColumn(
        label: 'Applications',
        cell: (o) => '${o.applications}',
        sortKey: (o) => o.applications,
        numeric: true,
        flex: 2,
      ),
      NdsTableColumn(
        label: 'Average wait (days)',
        cell: (o) => '${o.waitDays}',
        sortKey: (o) => o.waitDays,
        numeric: true,
        flex: 2,
      ),
    ],
    rows: const [
      Office('Ikoyi passport office', 'Lagos', 4210, 12),
      Office('Alausa passport office', 'Lagos', 3125, 9),
      Office('Garki passport office', 'FCT', 2890, 7),
      Office('Kano passport office', 'Kano', 1544, 15),
      Office('Enugu passport office', 'Enugu', 1302, 11),
    ],
  );
}

class Office {
  const Office(this.name, this.state, this.applications, this.waitDays);

  final String name;
  final String state;
  final int applications;
  final int waitDays;
}
```
