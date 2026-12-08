# Checkbox

Lets people pick one or more answers from a list, or confirm something in a single box.

NDS spec: `checkbox`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/checkbox/

## Guidance

- Use checkboxes when people can pick several answers, or to confirm one thing, like agreeing to terms.
- Use radios for exactly one answer, and a toggle for a setting that applies straight away.
- Ask the question in the legend, with "Select all that apply" as the hint.
- Keep options short and positive: "Send me updates", not "Don't send me updates".
- Stack options one per line on every screen size, never in columns.
- Show one error for the group that says what to do: "Select how you want to be contacted".
- Explain why an option is unavailable instead of only disabling it.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | The option. The whole label is clickable. |
| `value` | `bool` | – | Ticked or not. |
| `onChanged` | `ValueChanged<bool>?` | – | Null disables it. |
| `hasError` | `bool` | false | Red border. |
| `NdsCheckboxGroup` | `widget` | – | `legend`, `options`, `values` (a Set), `onChanged`, `hint`, `errorText`. |

## Group

`NdsCheckboxGroup` handles the legend, hint and the set of values.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CheckboxGroupExample extends StatefulWidget {
  const CheckboxGroupExample({super.key});

  @override
  State<CheckboxGroupExample> createState() => _CheckboxGroupExampleState();
}

class _CheckboxGroupExampleState extends State<CheckboxGroupExample> {
  Set<String> _docs = {'nin'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: NdsCheckboxGroup<String>(
      legend: 'Which documents do you have?',
      hint: 'Select all that apply.',
      options: const [
        NdsCheckboxOption(value: 'nin', label: 'National Identity Number slip'),
        NdsCheckboxOption(value: 'passport', label: 'International passport'),
        NdsCheckboxOption(value: 'licence', label: "Driver's licence"),
        NdsCheckboxOption(value: 'pvc', label: "Voter's card (PVC)", enabled: false),
      ],
      values: _docs,
      onChanged: (v) => setState(() => _docs = v),
    ),
  );
}
```

## Single confirmation

Errors appear above the options with an icon.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CheckboxSingleExample extends StatefulWidget {
  const CheckboxSingleExample({super.key});

  @override
  State<CheckboxSingleExample> createState() => _CheckboxSingleExampleState();
}

class _CheckboxSingleExampleState extends State<CheckboxSingleExample> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: NdsChoiceGroup(
      errorText: _agreed ? null : 'Confirm the information is correct to continue',
      children: [
        NdsCheckbox(
          label: 'I confirm the information I have given is correct',
          value: _agreed,
          hasError: !_agreed,
          onChanged: (v) => setState(() => _agreed = v),
        ),
      ],
    ),
  );
}
```
