import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputDefaultExample extends StatelessWidget {
  const TextInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsTextInput(label: 'Full name', required: true, autofillHints: [AutofillHints.name]),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(
            label: 'Email address',
            type: NdsTextInputType.email,
            hint: 'We will only use this to send your receipt.',
          ),
          SizedBox(height: NdsSpacing.s300),
          NdsTextInput(label: 'Middle name', optional: true),
        ],
      ),
    );
  }
}
