import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class SelectDefaultExample extends StatefulWidget {
  const SelectDefaultExample({super.key});

  @override
  State<SelectDefaultExample> createState() => _SelectDefaultExampleState();
}

class _SelectDefaultExampleState extends State<SelectDefaultExample> {
  String? _state;
  String? _office;

  static const _states = [
    'Abia',
    'Adamawa',
    'Akwa Ibom',
    'Anambra',
    'Bauchi',
    'Benue',
    'Borno',
    'Ekiti',
    'FCT',
    'Lagos',
    'Ondo',
    'Oyo',
  ];

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsSelect<String>(
            label: 'State of residence',
            placeholder: 'Select a state',
            hint: 'The state you live in now.',
            options: [for (final s in _states) NdsOption(value: s, label: s)],
            value: _state,
            onChanged: (v) => setState(() => _state = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSelect<String>(
            label: 'Passport office',
            optional: true,
            errorText: _office == null ? 'Select the office you will visit' : null,
            options: const [
              NdsOption(value: 'ikoyi', label: 'Ikoyi, Lagos'),
              NdsOption(value: 'alausa', label: 'Alausa, Lagos'),
              NdsOption(value: 'abuja', label: 'Garki, Abuja'),
            ],
            value: _office,
            onChanged: (v) => setState(() => _office = v),
          ),
          const SizedBox(height: NdsSpacing.s300),
          const NdsSelect<String>(label: 'Local government area', options: [], value: null, onChanged: null),
        ],
      ),
    );
  }
}
