import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class DateInputDefaultExample extends StatefulWidget {
  const DateInputDefaultExample({super.key});

  @override
  State<DateInputDefaultExample> createState() => _DateInputDefaultExampleState();
}

class _DateInputDefaultExampleState extends State<DateInputDefaultExample> {
  NdsDateParts _parts = const NdsDateParts();
  bool _touched = false;

  @override
  Widget build(BuildContext context) {
    final invalid = _touched && _parts.date == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NdsDateInput(
          legend: 'What is your date of birth?',
          hint: 'For example, 27 3 1990',
          required: true,
          errorText: invalid ? 'Date of birth must be a real date' : null,
          onChanged: (p) => setState(() => _parts = p),
        ),
        const SizedBox(height: NdsSpacing.s300),
        NdsButton(label: 'Continue', onPressed: () => setState(() => _touched = true)),
      ],
    );
  }
}
