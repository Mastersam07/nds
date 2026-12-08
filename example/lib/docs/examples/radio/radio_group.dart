import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class RadioGroupExample extends StatefulWidget {
  const RadioGroupExample({super.key});

  @override
  State<RadioGroupExample> createState() => _RadioGroupExampleState();
}

class _RadioGroupExampleState extends State<RadioGroupExample> {
  String? _contact;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: NdsRadioGroup<String>(
        legend: 'How should we contact you?',
        options: const [
          NdsRadioOption(value: 'email', label: 'Email'),
          NdsRadioOption(value: 'sms', label: 'Text message'),
          NdsRadioOption(value: 'post', label: 'Post', enabled: false),
        ],
        value: _contact,
        errorText: _contact == null ? 'Select how we should contact you' : null,
        onChanged: (v) => setState(() => _contact = v),
      ),
    );
  }
}
