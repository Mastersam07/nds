# Toggle

Changes a setting straight away, like turning on email updates.

NDS spec: `toggle`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/toggle/

## Guidance

- Use a toggle only for changes that apply immediately. In a form with a submit button, use a checkbox.
- Use radios for more than two options, and a checkbox to agree to terms.
- Name the setting briefly, not as a question: "Email updates", not "Do you want email updates?".
- Avoid double negatives: "Show my phone number", not "Hide my phone number".
- Confirm each change, like "Email updates turned on".
- If a toggle is disabled, say why next to it.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | The setting. Also the switch's accessible name. |
| `value` | `bool` | – | On or off. |
| `onChanged` | `ValueChanged<bool>?` | – | Null disables it. |
| `hint` | `String?` | – | What happens when the setting is on. |
| `onText / offText` | `String` | On / Off | Status words. |

## Default

Shows "On" or "Off" beside the switch, so colour is never the only cue.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToggleDefaultExample extends StatefulWidget {
  const ToggleDefaultExample({super.key});

  @override
  State<ToggleDefaultExample> createState() => _ToggleDefaultExampleState();
}

class _ToggleDefaultExampleState extends State<ToggleDefaultExample> {
  bool _email = true;
  bool _sms = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: .min,
      children: [
        NdsToggle(
          label: 'Email updates',
          value: _email,
          hint: 'We will email you when your application status changes.',
          onChanged: (v) => setState(() => _email = v),
        ),
        const SizedBox(height: NdsSpacing.s300),
        NdsToggle(label: 'Text message updates', value: _sms, onChanged: (v) => setState(() => _sms = v)),
        const SizedBox(height: NdsSpacing.s300),
        const NdsToggle(label: 'Paper letters', value: false, onChanged: null),
      ],
    ),
  );
}
```
