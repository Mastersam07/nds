# Select

A single choice from a list such as state, LGA or service category.

NDS spec: `select`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/select/

## Guidance

- Use a select for about 7 to 15 options people can scan, like a state or service category.
- Use radios for fewer than 7 options or a yes/no question, and a combo box for more than 15.
- Use plain labels like "State" or "Local government area".
- Make the placeholder say what to choose: "Select a state".
- Order states and LGAs alphabetically. Put common options first only with evidence.
- Error messages say what to do, like "Select your state", not "Invalid selection".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Visible label. |
| `options` | `List<NdsOption<T>>` | – | Value and label pairs. |
| `value` | `T?` | – | The chosen value. |
| `onChanged` | `ValueChanged<T>?` | – | Null disables the select. |
| `placeholder` | `String` | Select an option | Shown until something is chosen, like "Select a state". |
| `hint / errorText` | `String?` | – | As for text input. |
| `keyboard` | `–` | – | Type a letter to jump to the first option that starts with it. |

## Default, error and disabled

The list opens in place under the field. Arrow keys, Enter and Escape work.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class SelectDefaultExample extends StatefulWidget {
  const SelectDefaultExample({super.key});

  @override
  State<SelectDefaultExample> createState() => _SelectDefaultExampleState();
}

class _SelectDefaultExampleState extends State<SelectDefaultExample> {
  String? _state;
  String? _office;

  static const _states = [
    'Abia',
    'Adamawa',
    'Akwa Ibom',
    'Anambra',
    'Bauchi',
    'Benue',
    'Borno',
    'Ekiti',
    'FCT',
    'Lagos',
    'Ondo',
    'Oyo',
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        NdsSelect<String>(
          label: 'State of residence',
          placeholder: 'Select a state',
          hint: 'The state you live in now.',
          options: [for (final s in _states) NdsOption(value: s, label: s)],
          value: _state,
          onChanged: (v) => setState(() => _state = v),
        ),
        const SizedBox(height: NdsSpacing.s300),
        NdsSelect<String>(
          label: 'Passport office',
          optional: true,
          errorText: _office == null ? 'Select the office you will visit' : null,
          options: const [
            NdsOption(value: 'ikoyi', label: 'Ikoyi, Lagos'),
            NdsOption(value: 'alausa', label: 'Alausa, Lagos'),
            NdsOption(value: 'abuja', label: 'Garki, Abuja'),
          ],
          value: _office,
          onChanged: (v) => setState(() => _office = v),
        ),
        const SizedBox(height: NdsSpacing.s300),
        const NdsSelect<String>(label: 'Local government area', options: [], value: null, onChanged: null),
      ],
    ),
  );
}
```
