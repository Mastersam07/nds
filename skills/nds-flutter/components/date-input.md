# Date input

Lets people enter a date by typing day, month and year.

NDS spec: `date-input`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/date-input/

## Guidance

- Use typed boxes for dates people know, like a date of birth. Don't use a calendar or dropdowns for those.
- Give an example in the hint: "For example, 27 3 2007".
- Validate on submit, not while people type, and don't move focus between the boxes for them.
- Show one message for the date, and mark only the parts at fault with `errorParts`.
- Say what to fix: "Enter your date of birth", "Date of birth must include a month".
- Check the date makes sense: "Date of birth must be a real date", "Date of birth must be in the past".
- For approximate dates, ask for the month and year only, or use a text input.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `legend` | `String` | – | The question. |
| `hint` | `String?` | – | An example date in the format you expect. |
| `errorText` | `String?` | – | One message for the whole date. |
| `errorParts` | `Set<NdsDatePart>?` | – | Which parts are wrong; only those turn red. All parts when null. |
| `onChanged` | `ValueChanged<NdsDateParts>?` | – | `parts.date` is null until all three make a real date. |
| `initialValue` | `DateTime?` | – | Pre-fills the parts. |
| `autofill` | `bool` | true | Adds the birthday day, month and year autofill hints. |
| `month` | `–` | – | The month box also accepts names, like "Mar" or "March". |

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
