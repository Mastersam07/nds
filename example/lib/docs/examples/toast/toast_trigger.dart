import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToastTriggerExample extends StatelessWidget {
  const ToastTriggerExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      alignment: WrapAlignment.center,
      children: [
        NdsButton(
          label: 'Save changes',
          onPressed: () => NdsToast.show(context, status: NdsStatus.success, message: 'Your changes have been saved.'),
        ),
        NdsButton(
          label: 'Trigger an error',
          variant: NdsButtonVariant.tertiary,
          onPressed: () => NdsToast.show(
            context,
            status: NdsStatus.error,
            title: 'Upload failed',
            message: 'The file is larger than 2 MB. Choose a smaller file.',
          ),
        ),
      ],
    );
  }
}
