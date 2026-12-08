import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FormFieldCustomExample extends StatelessWidget {
  const FormFieldCustomExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // NdsFieldLayout puts the parts around a control of your own.
          NdsFieldLayout(
            label: 'Your photo',
            hint: 'A recent photo on a plain, light background',
            control: Container(
              height: 120,
              decoration: BoxDecoration(
                color: theme.colors.surfaceSubtle,
                border: Border.all(color: theme.colors.borderStrong),
                borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
              ),
              alignment: Alignment.center,
              child: Text('Your control', style: theme.typography.bodySmall),
            ),
          ),
          const SizedBox(height: NdsSpacing.s400),
          // For a group, the legend asks the question.
          NdsRadioGroup<String>(
            legend: 'How would you like to be contacted?',
            hint: 'We only use this to tell you about your application.',
            options: const [
              NdsRadioOption(value: 'email', label: 'Email'),
              NdsRadioOption(value: 'sms', label: 'Text message'),
            ],
            value: 'email',
            onChanged: (_) {},
          ),
        ],
      ),
    );
  }
}
