import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputStatesExample extends StatelessWidget {
  const TextInputStatesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsTextInput(
            label: 'National Identification Number (NIN)',
            initialValue: '1234',
            type: NdsTextInputType.number,
            errorText: 'Enter your NIN as 11 digits',
          ),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Reference number', initialValue: 'NDS-2026-0042', enabled: false),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Postcode', width: 120, hint: 'For example, 100001'),
        ],
      ),
    );
  }
}
