import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class StepperLayoutsExample extends StatelessWidget {
  const StepperLayoutsExample({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      NdsStep(label: 'Your details', description: 'Name, date of birth and NIN.'),
      NdsStep(label: 'Documents', description: 'Upload a photo and your NIN slip.'),
      NdsStep(label: 'Payment', description: 'Pay the fee by card or transfer.'),
      NdsStep(label: 'Review', description: 'Check your answers and submit.'),
    ];
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NdsStepper(steps: steps, currentStep: 2),
        SizedBox(height: NdsSpacing.s600),
        NdsStepper(steps: steps, currentStep: 1, layout: NdsStepperLayout.stacked),
        SizedBox(height: NdsSpacing.s600),
        NdsStepper(steps: steps, currentStep: 2, layout: NdsStepperLayout.compact),
      ],
    );
  }
}
