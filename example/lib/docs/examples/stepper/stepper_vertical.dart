import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class StepperVerticalExample extends StatelessWidget {
  const StepperVerticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsStepper(
      layout: NdsStepperLayout.vertical,
      semanticLabel: 'How it works',
      steps: [
        NdsStep(label: 'Apply online', description: 'Fill in the form and pay the fee.'),
        NdsStep(label: 'Book an appointment', description: 'Choose an office and a time.'),
        NdsStep(label: 'Capture', description: 'We take your photo and fingerprints.'),
        NdsStep(label: 'Collect', description: 'Pick up your passport when we text you.'),
      ],
    );
  }
}
