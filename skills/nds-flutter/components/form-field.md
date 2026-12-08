# Form field

The parts around every question: a label, an optional hint, an error message after a failed submit, and a legend for groups.

Category: Forms.

Design guidance: https://www.design.gov.ng/components/form-field/

## Guidance

- Give every field a visible label. Never use placeholder text instead.
- Add a hint only when most people need help.
- Show errors only after people have answered and submitted.
- Use a legend for a group of fields, not for a single field: its label does that.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsFieldLayout` | `widget` | – | `label`, `hint`, `error`, `required`, `optional`, `enabled` around a `control`. |
| `NdsFieldLabel` | `widget` | – | The label, with a red asterisk for `required` or "(optional)". |
| `NdsFieldHint` | `widget` | – | Help most people need: a format, where to find a number, or why we ask. |
| `NdsFieldError` | `widget` | – | What went wrong and how to fix it, shown only after a submit fails. |
| `semantics` | `–` | – | The hint and the error are part of the field's screen-reader description, and the field is marked invalid. The error replaces the hint on screen. |

## Label, hint and error

Every field component builds these parts. The error takes the hint's place, below the control.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FormFieldPartsExample extends StatelessWidget {
  const FormFieldPartsExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        // Label, then hint, then the control. Every field component builds these for you.
        NdsTextInput(label: 'First name', hint: 'As it appears on your ID', initialValue: 'Ada'),
        SizedBox(height: NdsSpacing.s300),
        // After a failed submit the error takes the hint's place, below the control.
        NdsTextInput(label: 'National Identification Number', errorText: 'Enter your NIN as 11 digits'),
        SizedBox(height: NdsSpacing.s300),
        NdsTextInput(label: 'Middle name', optional: true),
      ],
    ),
  );
}
```

## Your own control, and a legend

`NdsFieldLayout` puts the parts around any control. Groups ask their question in a legend.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FormFieldCustomExample extends StatelessWidget {
  const FormFieldCustomExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          // NdsFieldLayout puts the parts around a control of your own.
          NdsFieldLayout(
            label: 'Your photo',
            hint: 'A recent photo on a plain, light background',
            control: Container(
              height: 120,
              decoration: BoxDecoration(
                color: theme.colors.surfaceSubtle,
                border: .all(color: theme.colors.borderStrong),
                borderRadius: const .all(.circular(NdsRadius.r050)),
              ),
              alignment: .center,
              child: Text('Your control', style: theme.typography.bodySmall),
            ),
          ),
          const SizedBox(height: NdsSpacing.s400),
          // For a group, the legend asks the question.
          NdsRadioGroup<String>(
            legend: 'How would you like to be contacted?',
            hint: 'We only use this to tell you about your application.',
            options: const [
              NdsRadioOption(value: 'email', label: 'Email'),
              NdsRadioOption(value: 'sms', label: 'Text message'),
            ],
            value: 'email',
            onChanged: (_) {},
          ),
        ],
      ),
    );
  }
}
```
