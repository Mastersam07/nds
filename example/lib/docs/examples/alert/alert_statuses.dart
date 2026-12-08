import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AlertStatusesExample extends StatelessWidget {
  const AlertStatusesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 560),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsAlert(
            title: 'Offices close early on Friday',
            message: 'All passport offices close at 1pm on Friday 12 December for the public holiday.',
          ),
          SizedBox(height: NdsSpacing.s200),
          NdsAlert(status: NdsStatus.success, title: 'Payment received', message: 'We have emailed your receipt.'),
          SizedBox(height: NdsSpacing.s200),
          NdsAlert(
            status: NdsStatus.warning,
            title: 'Your session will end in 5 minutes',
            message: 'Save your answers now or they will be lost.',
          ),
          SizedBox(height: NdsSpacing.s200),
          NdsAlert(
            status: NdsStatus.error,
            layout: NdsAlertLayout.compact,
            message: 'We could not verify your NIN. Check it and try again.',
          ),
        ],
      ),
    );
  }
}
