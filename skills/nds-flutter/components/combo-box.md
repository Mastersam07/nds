# Combo box

A text field with a filterable list, for long catalogues such as LGAs, countries or ministries.

NDS spec: `combo-box`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/combo-box/

## Guidance

- Use a combo box for lists of more than about 15 options people know the answer to, like LGAs or countries.
- Use a select for 7 to 15 options, and radios for fewer than 7.
- Write the label in full: "Local government area (LGA)", not "LGA".
- Add a hint such as "Start typing, then choose from the list".
- Keep matches in the same order as the full list.
- Make no-match and error text say how to recover: "No LGA matches 'lkj'. Check the spelling."
- The list scrolls after six options, with a visible scrollbar on desktop.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `options` | `List<NdsOption<T>>` | – | The full list. |
| `value` | `T?` | – | The chosen value, or null. |
| `onChanged` | `ValueChanged<T?>?` | – | Null when the text is cleared. |
| `emptyText` | `String` | No results found | Shown when nothing matches. Say what to try next. |
| `filter` | `bool Function(option, query)?` | – | Custom matching. Defaults to a case-insensitive "contains". |
| `optional / focusNode` | `bool / FocusNode?` | – | As on select. |
| `emptyTextBuilder` | `String Function(String query)?` | – | Builds the no-match message from the query, like "No LGA matches 'lkj'". |
| `behaviour` | `–` | – | The number of matches is announced politely. Typed text stays in the field on blur. |

## Default

Type to filter. Only listed values are accepted.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ComboBoxDefaultExample extends StatefulWidget {
  const ComboBoxDefaultExample({super.key});

  @override
  State<ComboBoxDefaultExample> createState() => _ComboBoxDefaultExampleState();
}

class _ComboBoxDefaultExampleState extends State<ComboBoxDefaultExample> {
  String? _lga;

  static const _lgas = [
    'Agege',
    'Ajeromi-Ifelodun',
    'Alimosho',
    'Amuwo-Odofin',
    'Apapa',
    'Badagry',
    'Epe',
    'Eti-Osa',
    'Ibeju-Lekki',
    'Ifako-Ijaiye',
    'Ikeja',
    'Ikorodu',
    'Kosofe',
    'Lagos Island',
    'Lagos Mainland',
    'Mushin',
    'Ojo',
    'Oshodi-Isolo',
    'Shomolu',
    'Surulere',
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: NdsComboBox<String>(
      label: 'Local government area',
      hint: 'Start typing, then choose from the list.',
      options: [for (final l in _lgas) NdsOption(value: l, label: l)],
      value: _lga,
      onChanged: (v) => setState(() => _lga = v),
    ),
  );
}
```
