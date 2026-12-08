# Date input

Lets people enter a date by typing day, month and year.

NDS spec: `date-input`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/date-input/

## Guidance

- Use typed boxes for dates people know, like a date of birth.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `legend` | `String` | – | The question. |
| `hint` | `String?` | – | An example date in the format you expect. |
| `errorText` | `String?` | – | One message for the whole date; every part turns red. |
| `onChanged` | `ValueChanged<NdsDateParts>?` | – | `parts.date` is null until all three make a real date. |
| `initialValue` | `DateTime?` | – | Pre-fills the parts. |

## Typed date

Press Continue with an impossible date, like 31 2 2000, to see the error.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class DateInputDefaultExample extends StatefulWidget {
  const DateInputDefaultExample({super.key});

  @override
  State<DateInputDefaultExample> createState() => _DateInputDefaultExampleState();
}

class _DateInputDefaultExampleState extends State<DateInputDefaultExample> {
  NdsDateParts _parts = const NdsDateParts();
  bool _touched = false;

  @override
  Widget build(BuildContext context) {
    final invalid = _touched && _parts.date == null;
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        NdsDateInput(
          legend: 'What is your date of birth?',
          hint: 'For example, 27 3 1990',
          required: true,
          errorText: invalid ? 'Date of birth must be a real date' : null,
          onChanged: (p) => setState(() => _parts = p),
        ),
        const SizedBox(height: NdsSpacing.s300),
        NdsButton(label: 'Continue', onPressed: () => setState(() => _touched = true)),
      ],
    );
  }
}
```
