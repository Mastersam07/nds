# Link

Moves people to another screen or page. Medium weight, underlined, in the action colour.

NDS spec: `link`. Category: Actions.

Design guidance: https://www.design.gov.ng/components/link/

## Guidance

- Use a link to go somewhere and a button to do something.
- Make link text say where it goes. Avoid "click here", "read more" and bare URLs.
- When a link leaves the app or opens a new tab, say so in the text: "(opens in a new tab)".
- Don't add icons to links. If an action needs an icon, use a tertiary button.
- Keep the underline in every state, so links never rely on colour alone.
- Don't put two links side by side without space or a separator.
- Write link text in sentence case.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Link text. Make it make sense out of context, and add "(opens in a new tab)" when it leaves the app. |
| `onPressed` | `VoidCallback?` | – | Called on tap or Enter. |
| `size` | `NdsLinkSize` | md | sm 12/16, md 14/20, lg 16/20. |
| `standalone` | `bool` | false | Adds 4px or 8px of vertical padding. |
| `visited` | `bool` | false | Shows the visited (muted) colour. |
| `trailingIcon` | `NdsIconData?` | – | NDS links have no icons, so leave this out. If an action needs an icon, use a tertiary button. |
| `color` | `Color?` | – | Overrides every state, for links on coloured fills. |
| `ndsLinkSpan` | `function` | – | A link inside `Text.rich`. It can't take keyboard focus: use `NdsLink`, or a `WidgetSpan` holding one, when keyboard access matters. |

## Sizes and states

`standalone` adds vertical padding for links on their own line. A link that leaves the app says so in its text.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkSizesExample extends StatelessWidget {
  const LinkSizesExample({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      NdsLink(label: 'Small link', size: .sm, standalone: true, onPressed: () {}),
      NdsLink(label: 'Medium link', standalone: true, onPressed: () {}),
      NdsLink(label: 'Large link', size: .lg, standalone: true, onPressed: () {}),
      NdsLink(label: 'Visited link', size: .lg, visited: true, standalone: true, onPressed: () {}),
      NdsLink(label: 'NIPOST website (opens in a new tab)', size: .lg, standalone: true, onPressed: () {}),
    ],
  );
}
```

## Inside a sentence

`ndsLinkSpan` puts a link inside `Text.rich`.

```dart
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkInlineExample extends StatefulWidget {
  const LinkInlineExample({super.key});

  @override
  State<LinkInlineExample> createState() => _LinkInlineExampleState();
}

class _LinkInlineExampleState extends State<LinkInlineExample> {
  late final TapGestureRecognizer _recognizer = TapGestureRecognizer()
    ..onTap = () => NdsToast.show(context, message: 'You opened the eligibility rules.');

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Before you apply, read the '),
          ndsLinkSpan(context, text: 'eligibility rules', recognizer: _recognizer),
          const TextSpan(text: ' so you have the right documents ready.'),
        ],
      ),
    ),
  );
}
```
