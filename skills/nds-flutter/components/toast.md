# Toast

A short, temporary message that confirms an action or reports a change.

NDS spec: `toast`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/toast/

## Guidance

- Use a toast to confirm something people just did, like "Changes saved", or a failed action they can retry.
- Never put the only copy of important information in a toast. Keep reference numbers on the page, in an alert.
- Don't use toasts for form errors. Use an error summary and field errors.
- Say what happened in plain words: "Changes saved", not "Success!".
- For errors, say what to do next. Don't show codes like "Error 500".
- Show one toast at a time. Combine events that happen together into one message.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `NdsToast.show` | `static` | – | `context`, `status`, `title`, `message`, `duration`. One toast at a time, at the top right; full width at the top on phones. |
| `status` | `NdsStatus` | info | Sets the icon and colour. |
| `title` | `String?` | – | A few words. Leave it out for one line. |
| `message` | `String` | – | One or two sentences. |
| `duration` | `Duration` | 5 seconds | Info and success toasts close after it. Warnings and errors stay until dismissed. |
| `closeLabel` | `String` | Close notification | Accessible name of the close button. |
| `statusLabel` | `String?` | – | On `show`: the hidden status word read first, like "Error:". Defaults by status. |

## Showing a toast

`NdsToast.show` uses the host that `NdsApp` adds.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToastTriggerExample extends StatelessWidget {
  const ToastTriggerExample({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NdsSpacing.s200,
    runSpacing: NdsSpacing.s200,
    alignment: .center,
    children: [
      NdsButton(
        label: 'Save changes',
        onPressed: () => NdsToast.show(context, status: .success, message: 'Your changes have been saved.'),
      ),
      NdsButton(
        label: 'Trigger an error',
        variant: .tertiary,
        onPressed: () => NdsToast.show(
          context,
          status: .error,
          title: 'Upload failed',
          message: 'The file is larger than 2 MB. Choose a smaller file.',
        ),
      ),
    ],
  );
}
```

## States

Errors use a red disc with an exclamation.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToastStaticExample extends StatelessWidget {
  const ToastStaticExample({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    children: [
      NdsToast(message: 'Your address has been updated.', onClose: () {}),
      const SizedBox(height: NdsSpacing.s100),
      NdsToast(status: .success, title: 'Payment received', message: 'We have emailed your receipt.', onClose: () {}),
      const SizedBox(height: NdsSpacing.s100),
      NdsToast(status: .warning, message: 'You have one day left to submit.', onClose: () {}),
      const SizedBox(height: NdsSpacing.s100),
      NdsToast(status: .error, title: 'Something went wrong', message: 'Try again in a few minutes.', onClose: () {}),
    ],
  );
}
```
