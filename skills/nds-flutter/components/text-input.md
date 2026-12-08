# Text input

A single-line field with a label, an optional hint and an error message.

NDS spec: `text-input`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/text-input/

## Guidance

- Labels are short and sentence case. Put extra help in the hint, not the label.
- Never use the placeholder as the label. Only search uses a placeholder.
- Error messages say what to do: "Enter your NIN as 11 digits".

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Visible label and accessible name. |
| `type` | `NdsTextInputType` | text | text, email, tel, password, number, url or phone. Sets keyboard and autofill. |
| `controller / initialValue` | `TextEditingController? / String?` | – | Owns the value. |
| `hint` | `String?` | – | Help shown under the field. |
| `errorText` | `String?` | – | Puts the field in its error state and shows the message. |
| `required / optional` | `bool` | false | Red asterisk, or "(optional)". |
| `enabled` | `bool` | true | Disabled fields cannot be focused. |
| `prefixText` | `String?` | – | Fixed text before the value, like "₦". |
| `width` | `double?` | – | Fixed control width for short answers. |
| `onChanged / onSubmitted` | `ValueChanged<String>?` | – | Value callbacks. |

## Default

Mark the fewer of required or optional fields, not both.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputDefaultExample extends StatelessWidget {
  const TextInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          NdsTextInput(label: 'Full name', required: true, autofillHints: [AutofillHints.name]),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Email address', type: .email, hint: 'We will only use this to send your receipt.'),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Middle name', optional: true),
        ],
      ),
    );
  }
}
```

## Error, disabled and fixed width

Errors say what to do. A fixed `width` hints at the answer length.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputStatesExample extends StatelessWidget {
  const TextInputStatesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          NdsTextInput(
            label: 'National Identification Number (NIN)',
            initialValue: '1234',
            type: .number,
            errorText: 'Enter your NIN as 11 digits',
          ),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Reference number', initialValue: 'NDS-2026-0042', enabled: false),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Postcode', width: 120, hint: 'For example, 100001'),
        ],
      ),
    );
  }
}
```

## Phone

`NdsTextInputType.phone` shows the fixed +234 prefix, which is not part of the value.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputPhoneExample extends StatelessWidget {
  const TextInputPhoneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: NdsTextInput(
        label: 'Phone number',
        type: .phone,
        hint: 'We will text you a code. Leave out the first 0.',
        placeholder: '803 123 4567',
      ),
    );
  }
}
```
