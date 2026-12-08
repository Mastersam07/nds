# Radio

Lets people choose exactly one answer from a short list.

NDS spec: `radio`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/radio/

## Guidance

- Use radios for up to about 6 options; use a select beyond that.
- Order options logically, not alphabetically, unless the list is long.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsRadioGroup<T>` | `widget` | – | `legend`, `options`, `value`, `onChanged`, `hint`, `errorText`, `direction`. |
| `NdsRadio<T>` | `widget` | – | `label`, `value`, `groupValue`, `onChanged`, `hasError`. |

## Group

Options sit 12px apart.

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
  Widget build(BuildContext context) {
    return ConstrainedBox(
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
}
```

## Inline

For two short answers like Yes and No.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class RadioInlineExample extends StatefulWidget {
  const RadioInlineExample({super.key});

  @override
  State<RadioInlineExample> createState() => _RadioInlineExampleState();
}

class _RadioInlineExampleState extends State<RadioInlineExample> {
  bool? _yes;

  @override
  Widget build(BuildContext context) {
    return NdsRadioGroup<bool>(
      legend: 'Have you applied before?',
      direction: .horizontal,
      options: const [
        NdsRadioOption(value: true, label: 'Yes'),
        NdsRadioOption(value: false, label: 'No'),
      ],
      value: _yes,
      onChanged: (v) => setState(() => _yes = v),
    );
  }
}
```
