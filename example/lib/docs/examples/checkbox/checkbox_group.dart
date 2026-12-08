import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CheckboxGroupExample extends StatefulWidget {
  const CheckboxGroupExample({super.key});

  @override
  State<CheckboxGroupExample> createState() => _CheckboxGroupExampleState();
}

class _CheckboxGroupExampleState extends State<CheckboxGroupExample> {
  Set<String> _docs = {'nin'};

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: NdsCheckboxGroup<String>(
        legend: 'Which documents do you have?',
        hint: 'Select all that apply.',
        options: const [
          NdsCheckboxOption(value: 'nin', label: 'National Identity Number slip'),
          NdsCheckboxOption(value: 'passport', label: 'International passport'),
          NdsCheckboxOption(value: 'licence', label: "Driver's licence"),
          NdsCheckboxOption(value: 'pvc', label: "Voter's card (PVC)", enabled: false),
        ],
        values: _docs,
        onChanged: (v) => setState(() => _docs = v),
      ),
    );
  }
}
