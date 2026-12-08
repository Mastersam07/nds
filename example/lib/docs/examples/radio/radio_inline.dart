import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class RadioInlineExample extends StatefulWidget {
  const RadioInlineExample({super.key});

  @override
  State<RadioInlineExample> createState() => _RadioInlineExampleState();
}

class _RadioInlineExampleState extends State<RadioInlineExample> {
  bool? _yes;

  @override
  Widget build(BuildContext context) {
    return NdsRadioGroup<bool>(
      legend: 'Have you applied before?',
      direction: Axis.horizontal,
      options: const [
        NdsRadioOption(value: true, label: 'Yes'),
        NdsRadioOption(value: false, label: 'No'),
      ],
      value: _yes,
      onChanged: (v) => setState(() => _yes = v),
    );
  }
}
