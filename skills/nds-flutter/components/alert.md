# Alert

A message about the screen or form people are on.

NDS spec: `alert`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/alert/

## Guidance

- Use an alert for a message about the screen people are on: a failed submit, a warning or a confirmation.
- Use a toast for brief feedback like "Saved", and a banner for site-wide notices.
- Say what happened and what to do next, in one or two plain sentences.
- Keep reference numbers in a success alert on the page, so people can note them down.
- Put one alert above the content it describes. Combine messages rather than stacking alerts.
- Use the same status for the same meaning across a service. The title and message carry the meaning, not colour.
- Error and warning alerts are announced as live regions.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `status` | `NdsStatus` | info | info, success, warning or error. |
| `layout` | `NdsAlertLayout` | standard | standard or compact (8px padding). |
| `title / message` | `String?` | – | A short summary, then one or two sentences on what to do next. |
| `reference` | `String?` | – | A reference number, shown large. |
| `links` | `List<NdsAlertLink>` | – | Links listed under the message. |
| `action` | `Widget?` | – | A button or link at the end. |
| `focusNode` | `FocusNode?` | – | Lets the app move focus to the alert, for example after a failed submit. |
| `statusLabel` | `String?` | – | The hidden status word read before the message, like "Error:". Defaults by status. |

## Statuses

Info, success, warning and error, each with an 8px strip.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AlertStatusesExample extends StatelessWidget {
  const AlertStatusesExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 560),
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        NdsAlert(
          title: 'Offices close early on Friday',
          message: 'All passport offices close at 1pm on Friday 12 December for the public holiday.',
        ),
        SizedBox(height: NdsSpacing.s200),
        NdsAlert(status: .success, title: 'Payment received', message: 'We have emailed your receipt.'),
        SizedBox(height: NdsSpacing.s200),
        NdsAlert(
          status: .warning,
          title: 'Your session will end in 5 minutes',
          message: 'Save your answers now or they will be lost.',
        ),
        SizedBox(height: NdsSpacing.s200),
        NdsAlert(status: .error, layout: .compact, message: 'We could not verify your NIN. Check it and try again.'),
      ],
    ),
  );
}
```

## With a reference

For the confirmation at the end of a service.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AlertReferenceExample extends StatelessWidget {
  const AlertReferenceExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: NdsAlert(
      status: .success,
      title: 'Application complete',
      message: 'Your reference number is below. Keep it to track your application.',
      reference: 'NDS-2026-0042',
      links: [NdsAlertLink(label: 'Track your application', onPressed: () {})],
      action: NdsButton(label: 'Download receipt', size: .sm, variant: .tertiary, onPressed: () {}),
    ),
  );
}
```
