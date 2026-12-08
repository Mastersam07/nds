import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonSizesExample extends StatelessWidget {
  const ButtonSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        NdsButton(label: 'Small', size: NdsButtonSize.sm, onPressed: () {}),
        NdsButton(label: 'Medium', onPressed: () {}),
      ],
    );
  }
}
