# Stepper

Shows how many steps a task has, where someone is, and what is left.

NDS spec: `stepper`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/stepper/

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `steps` | `List<NdsStep>` | – | Three to five steps; `description` shows in stacked and vertical. |
| `currentStep` | `int?` | – | Zero-based. Earlier steps show as done. |
| `layout` | `NdsStepperLayout` | inline | inline, stacked, vertical or compact. |
| `semanticLabel` | `String` | Progress | Like "Progress" or "How it works". |

## Inline, stacked and compact

Use compact for progress on phones.

```dart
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
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        NdsStepper(steps: steps, currentStep: 2),
        SizedBox(height: NdsSpacing.s600),
        NdsStepper(steps: steps, currentStep: 1, layout: .stacked),
        SizedBox(height: NdsSpacing.s600),
        NdsStepper(steps: steps, currentStep: 2, layout: .compact),
      ],
    );
  }
}
```

## Explainer

Leave `currentStep` null to explain a process ("How it works").

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class StepperVerticalExample extends StatelessWidget {
  const StepperVerticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsStepper(
      layout: .vertical,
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
```
