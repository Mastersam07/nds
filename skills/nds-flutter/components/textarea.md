# Textarea

A multi-line field for messages, complaints and descriptions.

NDS spec: `textarea`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/textarea/

## Guidance

- Use a textarea when the answer may be more than one line. Use a text input for short answers.
- Say the limit in the hint before people type: "You can enter up to 500 characters".
- Label it with what to write, like "Your message".
- Use the hint to say what to leave out, such as NIN, BVN or bank details.
- Error messages say how to fix it, like "Enter your message", and keep what people wrote.
- Don't use a large textarea for a short answer: it invites long replies.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Visible label. |
| `rows` | `int` | 5 | Starting height in lines. |
| `maxLength` | `int?` | – | Character limit. Shows "N characters remaining", then "N characters too many". Typing is never cut off. |
| `hint / errorText` | `String?` | – | As for text input. |
| `required / optional / enabled` | `bool` | – | As for text input. |
| `behaviour` | `–` | – | Over the limit the field shows an error and the count; the count is announced once typing pauses. |

## Default

Starts at 5 lines, grows to 12, then scrolls.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaDefaultExample extends StatelessWidget {
  const TextareaDefaultExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 480),
    child: NdsTextarea(
      label: 'Describe what happened',
      hint: 'Include the date, the office you visited and who you spoke to.',
    ),
  );
}
```

## Character limit

With `maxLength` the hint counts the characters remaining, then how many are too many.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaLimitExample extends StatelessWidget {
  const TextareaLimitExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 480),
    child: NdsTextarea(label: 'Your complaint', required: true, maxLength: 200),
  );
}
```
