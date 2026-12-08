import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputDefaultExample extends StatelessWidget {
  const TextInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        NdsTextInput(label: 'First name', required: true, autofillHints: [AutofillHints.givenName]),
        SizedBox(height: NdsSpacing.s300),
        NdsTextInput(label: 'Email address', type: .email, hint: 'We will only use this to send your receipt.'),
        SizedBox(height: NdsSpacing.s300),
        NdsTextInput(label: 'Middle name', optional: true),
      ],
    ),
  );
}
