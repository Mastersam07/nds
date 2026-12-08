# Textarea

A multi-line field for messages, complaints and descriptions.

NDS spec: `textarea`. Category: Forms.

Design guidance: https://www.design.gov.ng/components/textarea/

## Guidance

- Use a textarea when the answer may be more than one sentence.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Visible label. |
| `rows` | `int` | 5 | Starting height in lines. |
| `maxLength` | `int?` | – | Character limit with a live countdown. |
| `hint / errorText` | `String?` | – | As for text input. |
| `required / optional / enabled` | `bool` | – | As for text input. |

## Default

Starts at 5 lines, grows to 12, then scrolls.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaDefaultExample extends StatelessWidget {
  const TextareaDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480),
      child: NdsTextarea(
        label: 'Describe what happened',
        hint: 'Include the date, the office you visited and who you spoke to.',
      ),
    );
  }
}
```

## Character limit

With `maxLength` the hint counts down as people type.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaLimitExample extends StatelessWidget {
  const TextareaLimitExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480),
      child: NdsTextarea(label: 'Your complaint', required: true, maxLength: 200),
    );
  }
}
```
