import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CheckboxSingleExample extends StatefulWidget {
  const CheckboxSingleExample({super.key});

  @override
  State<CheckboxSingleExample> createState() => _CheckboxSingleExampleState();
}

class _CheckboxSingleExampleState extends State<CheckboxSingleExample> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: NdsChoiceGroup(
        errorText: _agreed ? null : 'Confirm the information is correct to continue',
        children: [
          NdsCheckbox(
            label: 'I confirm the information I have given is correct',
            value: _agreed,
            hasError: !_agreed,
            onChanged: (v) => setState(() => _agreed = v),
          ),
        ],
      ),
    );
  }
}
