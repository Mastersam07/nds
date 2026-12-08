import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AlertReferenceExample extends StatelessWidget {
  const AlertReferenceExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: NdsAlert(
        status: NdsStatus.success,
        title: 'Application complete',
        message: 'Your reference number is below. Keep it to track your application.',
        reference: 'NDS-2026-0042',
        links: [NdsAlertLink(label: 'Track your application', onPressed: () {})],
        action: NdsButton(
          label: 'Download receipt',
          size: NdsButtonSize.sm,
          variant: NdsButtonVariant.tertiary,
          onPressed: () {},
        ),
      ),
    );
  }
}
