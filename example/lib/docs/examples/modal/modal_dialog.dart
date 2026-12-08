import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ModalDialogExample extends StatelessWidget {
  const ModalDialogExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsButton(
      label: 'Withdraw application',
      variant: NdsButtonVariant.secondary,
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
