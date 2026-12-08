import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class InputGroupNameExample extends StatelessWidget {
  const InputGroupNameExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480),
      child: NdsInputGroup(
        legend: 'What is your name?',
        hint: 'As it appears on your NIN slip.',
        fields: [
          NdsTextInput(label: 'First name', required: true, autofillHints: [AutofillHints.givenName]),
          NdsTextInput(label: 'Middle name', optional: true, autofillHints: [AutofillHints.middleName]),
          NdsTextInput(label: 'Last name', required: true, autofillHints: [AutofillHints.familyName]),
        ],
      ),
    );
  }
}
