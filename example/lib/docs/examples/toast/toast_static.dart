import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToastStaticExample extends StatelessWidget {
  const ToastStaticExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NdsToast(message: 'Your address has been updated.', onClose: () {}),
        const SizedBox(height: NdsSpacing.s100),
        NdsToast(
          status: NdsStatus.success,
          title: 'Payment received',
          message: 'We have emailed your receipt.',
          onClose: () {},
        ),
        const SizedBox(height: NdsSpacing.s100),
        NdsToast(status: NdsStatus.warning, message: 'You have one day left to submit.', onClose: () {}),
        const SizedBox(height: NdsSpacing.s100),
        NdsToast(
          status: NdsStatus.error,
          title: 'Something went wrong',
          message: 'Try again in a few minutes.',
          onClose: () {},
        ),
      ],
    );
  }
}
