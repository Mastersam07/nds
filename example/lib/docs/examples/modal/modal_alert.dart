import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ModalAlertExample extends StatelessWidget {
  const ModalAlertExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      alignment: WrapAlignment.center,
      children: [
        NdsButton(
          label: 'Show notice',
          variant: NdsButtonVariant.tertiary,
          onPressed: () => showNdsModal<void>(
            context: context,
            builder: (context) => NdsModal(
              type: NdsModalType.alert,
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
