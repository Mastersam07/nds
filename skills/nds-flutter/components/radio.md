# Radio

Lets people choose exactly one answer from a short list.

NDS spec: `radio`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/radio/

## Guidance

- Use radios when there is exactly one answer and fewer than 7 options, or for a yes/no question.
- Use checkboxes when more than one answer is allowed, and a select for 7 or more options.
- Stack options vertically, one per line, never in columns.
- Ask the question in the legend and keep options short: "Yes" and "No", not sentences.
- Put the most common option first. Add "None of these" or "Prefer not to say" when they apply.
- Don't preselect an option, so people make a real choice.
- Show one error for the group that says what to do: "Select if you have changed your name".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsRadioGroup<T>` | `widget` | – | `legend`, `options`, `value`, `onChanged`, `hint`, `errorText`. |
| `direction` | `Axis` | vertical | On `NdsRadioGroup`. NDS stacks options vertically and never in columns, so keep the default. |
| `NdsRadio<T>` | `widget` | – | `label`, `value`, `groupValue`, `onChanged`, `hasError`. |
| `keyboard` | `–` | – | The group is one Tab stop. Arrow keys move to the next option and select it. |

## Group

Options are stacked, 12px apart.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class RadioGroupExample extends StatefulWidget {
  const RadioGroupExample({super.key});

  @override
  State<RadioGroupExample> createState() => _RadioGroupExampleState();
}

class _RadioGroupExampleState extends State<RadioGroupExample> {
  String? _contact;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: NdsRadioGroup<String>(
      legend: 'How should we contact you?',
      options: const [
        NdsRadioOption(value: 'email', label: 'Email'),
        NdsRadioOption(value: 'sms', label: 'Text message'),
        NdsRadioOption(value: 'post', label: 'Post', enabled: false),
      ],
      value: _contact,
      errorText: _contact == null ? 'Select how we should contact you' : null,
      onChanged: (v) => setState(() => _contact = v),
    ),
  );
}
```
