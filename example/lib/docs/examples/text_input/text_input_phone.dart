import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextInputPhoneExample extends StatelessWidget {
  const TextInputPhoneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: NdsTextInput(
        label: 'Phone number',
        type: NdsTextInputType.phone,
        hint: 'We will text you a code. Leave out the first 0.',
        placeholder: '803 123 4567',
      ),
    );
  }
}
