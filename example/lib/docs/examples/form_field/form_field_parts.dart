import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FormFieldPartsExample extends StatelessWidget {
  const FormFieldPartsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label, then hint, then the control. Every field component builds these for you.
          NdsTextInput(label: 'First name', hint: 'As it appears on your ID', initialValue: 'Ada'),
          SizedBox(height: NdsSpacing.s300),
          // After a failed submit the error takes the hint's place, below the control.
          NdsTextInput(label: 'National Identification Number', errorText: 'Enter your NIN as 11 digits'),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Middle name', optional: true),
        ],
      ),
    );
  }
}
