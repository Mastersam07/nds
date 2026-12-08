# Link

Moves people to another screen or page. Medium weight, underlined, in the action colour.

NDS spec: `link`. Category: Actions.

Design guidance: https://www.design.gov.ng/components/link/

## Guidance

- Use a link to go somewhere and a button to do something.
- Avoid "click here". Name the destination.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Link text. Make it make sense out of context. |
| `onPressed` | `VoidCallback?` | – | Called on tap or Enter. |
| `size` | `NdsLinkSize` | md | sm 12/16, md 14/20, lg 16/20. |
| `standalone` | `bool` | false | Adds 4px or 8px of vertical padding. |
| `visited` | `bool` | false | Shows the visited (muted) colour. |
| `trailingIcon` | `NdsIconData?` | – | For example `NdsIcons.externalLink` for links that leave the app. |
| `color` | `Color?` | – | Overrides every state, for links on coloured fills. |

## Sizes and states

`standalone` adds vertical padding for links on their own line.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkSizesExample extends StatelessWidget {
  const LinkSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        NdsLink(label: 'Small link', size: .sm, standalone: true, onPressed: () {}),
        NdsLink(label: 'Medium link', standalone: true, onPressed: () {}),
        NdsLink(label: 'Large link', size: .lg, standalone: true, onPressed: () {}),
        NdsLink(label: 'Visited link', size: .lg, visited: true, standalone: true, onPressed: () {}),
        NdsLink(
          label: 'Open the NIPOST site',
          size: .lg,
          trailingIcon: NdsIcons.externalLink,
          standalone: true,
          onPressed: () {},
        ),
      ],
    );
  }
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
  Widget build(BuildContext context) {
    return ConstrainedBox(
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
}
```
