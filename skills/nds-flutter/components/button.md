# Button

Starts an action, like submitting a form or saving a change. Disabled when `onPressed` is null.

NDS spec: `button`. Category: Actions.

Design guidance: https://www.design.gov.ng/components/button/

## Guidance

- Use one primary button per screen, for the action most people should take.
- Write labels as verbs: "Continue", "Save changes". Never "OK" or "Submit" on its own.
- Explain why an action is unavailable instead of leaving a disabled button with no reason.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `label` | `String` | – | Visible text. Say exactly what happens, like "Submit application". |
| `onPressed` | `VoidCallback?` | – | Called on tap, Enter or Space. Null disables the button. |
| `variant` | `NdsButtonVariant` | primary | primary, secondary, tertiary, outline or special. |
| `size` | `NdsButtonSize` | md | sm (32px) or md (40px). |
| `fullWidth` | `bool` | false | Stretch to the available width. |
| `leadingIcon / trailingIcon` | `NdsIconData?` | – | 16px icon before or after the label. |
| `NdsButton.icon` | `constructor` | – | Icon-only. Requires `icon` and `semanticLabel`. |

## Variants

`primary` for the main action, one per screen. `special` is Naija Red, kept for ReportGov.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonVariantsExample extends StatelessWidget {
  const ButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      alignment: .center,
      children: [
        NdsButton(label: 'Continue', onPressed: () {}),
        NdsButton(label: 'Learn more', variant: .secondary, onPressed: () {}),
        NdsButton(label: 'Save draft', variant: .tertiary, onPressed: () {}),
        NdsButton(label: 'Cancel', variant: .outline, onPressed: () {}),
        NdsButton(label: 'Report to ReportGov', variant: .special, onPressed: () {}),
      ],
    );
  }
}
```

## Sizes

`md` is 40px tall, `sm` is 32px.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonSizesExample extends StatelessWidget {
  const ButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      crossAxisAlignment: .center,
      children: [
        NdsButton(label: 'Small', size: .sm, onPressed: () {}),
        NdsButton(label: 'Medium', onPressed: () {}),
      ],
    );
  }
}
```

## With icons

Icons sit 8px from the label. Icon-only buttons need a `semanticLabel`.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonIconsExample extends StatelessWidget {
  const ButtonIconsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      crossAxisAlignment: .center,
      children: [
        NdsButton(label: 'Continue', trailingIcon: NdsIcons.arrowRight, onPressed: () {}),
        NdsButton(label: 'Download form', leadingIcon: NdsIcons.download, variant: .tertiary, onPressed: () {}),
        NdsButton.icon(icon: NdsIcons.arrowRight, semanticLabel: 'Continue', onPressed: () {}),
      ],
    );
  }
}
```

## Full width

For the submit button at the end of a form on a phone.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonFullWidthExample extends StatelessWidget {
  const ButtonFullWidthExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 375),
      child: Column(
        mainAxisSize: .min,
        children: [
          NdsButton(label: 'Submit application', fullWidth: true, onPressed: () {}),
          const SizedBox(height: NdsSpacing.s200),
          const NdsButton(label: 'Unavailable', fullWidth: true, onPressed: null),
        ],
      ),
    );
  }
}
```
