# Input group

Related fields under one question in a fieldset, such as first, middle and last name.

NDS spec: `input-group`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/input-group/

## Guidance

- Use it for an answer in parts under one question, such as first, middle and last name.
- Ask the question in the legend, like "What is your name?", and label each part.
- Mark optional parts on their own label, like "Middle name (optional)". No asterisk on the legend.
- Keep names stacked on every screen size: long names get cut off in a row.
- Errors name the part to fix: "Enter your last name", not "Name is invalid".
- Use the date input for dates, and separate fields for unrelated questions.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `legend` | `String` | – | The question. No asterisk on the legend. |
| `fields` | `List<Widget>` | – | Usually `NdsTextInput`s. |
| `direction` | `Axis` | vertical | vertical, or horizontal for short related parts. Keep names vertical. |
| `hint` | `String?` | – | Help under the legend. |

## Name

The legend asks the question; each field marks itself as required or optional.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class InputGroupNameExample extends StatelessWidget {
  const InputGroupNameExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 480),
    child: NdsInputGroup(
      legend: 'What is your name?',
      hint: 'As it appears on your NIN slip.',
      fields: [
        NdsTextInput(label: 'First name', required: true, autofillHints: [AutofillHints.givenName]),
        NdsTextInput(label: 'Middle name', optional: true, autofillHints: [AutofillHints.middleName]),
        NdsTextInput(label: 'Last name', required: true, autofillHints: [AutofillHints.familyName]),
      ],
    ),
  );
}
```
