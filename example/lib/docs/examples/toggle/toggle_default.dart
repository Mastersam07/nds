import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ToggleDefaultExample extends StatefulWidget {
  const ToggleDefaultExample({super.key});

  @override
  State<ToggleDefaultExample> createState() => _ToggleDefaultExampleState();
}

class _ToggleDefaultExampleState extends State<ToggleDefaultExample> {
  bool _email = true;
  bool _sms = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NdsToggle(
            label: 'Email updates',
            value: _email,
            hint: 'We will email you when your application status changes.',
            onChanged: (v) => setState(() => _email = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsToggle(label: 'Text message updates', value: _sms, onChanged: (v) => setState(() => _sms = v)),
          const SizedBox(height: NdsSpacing.s300),
          const NdsToggle(label: 'Paper letters', value: false, onChanged: null),
        ],
      ),
    );
  }
}
