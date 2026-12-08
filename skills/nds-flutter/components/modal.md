# Modal

A panel over a dimmed screen for one focused task: a decision people must make, or a notice they must see.

NDS spec: `modal`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/modal/

## Guidance

- Use a modal only when people must deal with something before going on.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `type` | `NdsModalType` | dialog | dialog (decision) or alert (notice). |
| `title` | `String?` | – | Names the modal. |
| `semanticLabel` | `String?` | – | Names it when there is no visible title. |
| `message / content` | `String? / Widget?` | – | Body. |
| `confirmLabel` | `String` | Agree | The main action, like "Submit". Never "OK". |
| `cancelLabel / showCancel` | `String / bool` | Disagree / true | Secondary action on dialogs. |
| `onConfirm / onCancel / onClose` | `VoidCallback?` | – | Actions. |

## Dialog

`showNdsModal` returns whatever the modal pops with.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ModalDialogExample extends StatelessWidget {
  const ModalDialogExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsButton(
      label: 'Withdraw application',
      variant: .secondary,
      onPressed: () async {
        final withdraw = await showNdsModal<bool>(
          context: context,
          builder: (context) => NdsModal(
            title: 'Withdraw your application?',
            message: 'You will need to start again and pay the fee a second time.',
            confirmLabel: 'Withdraw',
            cancelLabel: 'Keep application',
            onConfirm: () => Navigator.of(context).pop(true),
            onCancel: () => Navigator.of(context).pop(false),
            onClose: () => Navigator.of(context).pop(),
          ),
        );
        if (withdraw == true && context.mounted) {
          NdsToast.show(context, message: 'Your application has been withdrawn.');
        }
      },
    );
  }
}
```

## Alert, and the panel inline

The panel can also sit inline, as on the right.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ModalAlertExample extends StatelessWidget {
  const ModalAlertExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      alignment: .center,
      children: [
        NdsButton(
          label: 'Show notice',
          variant: .tertiary,
          onPressed: () => showNdsModal<void>(
            context: context,
            builder: (context) => NdsModal(
              type: .alert,
              title: 'Service unavailable tonight',
              message: 'Online renewals will be down from 10pm to 2am for maintenance.',
              onClose: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        const NdsModal(
          title: 'Accept the terms?',
          message: 'You must accept the terms of use to continue.',
          content: NdsCheckbox(label: 'Do not show this again', value: false, onChanged: null),
          confirmLabel: 'Accept',
          cancelLabel: 'Decline',
        ),
      ],
    );
  }
}
```
