import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonIconsExample extends StatelessWidget {
  const ButtonIconsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        NdsButton(label: 'Continue', trailingIcon: NdsIcons.arrowRight, onPressed: () {}),
        NdsButton(
          label: 'Download form',
          leadingIcon: NdsIcons.download,
          variant: NdsButtonVariant.tertiary,
          onPressed: () {},
        ),
        NdsButton.icon(icon: NdsIcons.arrowRight, semanticLabel: 'Continue', onPressed: () {}),
      ],
    );
  }
}
