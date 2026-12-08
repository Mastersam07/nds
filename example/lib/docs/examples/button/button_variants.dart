import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonVariantsExample extends StatelessWidget {
  const ButtonVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      alignment: .center,
      children: [
        NdsButton(label: 'Continue', onPressed: () {}),
        NdsButton(label: 'Learn more', variant: .secondary, onPressed: () {}),
        NdsButton(label: 'Save draft', variant: .tertiary, onPressed: () {}),
        NdsButton(label: 'Cancel', variant: .outline, onPressed: () {}),
        NdsButton(label: 'Report to ReportGov', variant: .special, onPressed: () {}),
      ],
    );
  }
}
