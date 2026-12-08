import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ButtonFullWidthExample extends StatelessWidget {
  const ButtonFullWidthExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 375),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NdsButton(label: 'Submit application', fullWidth: true, onPressed: () {}),
          const SizedBox(height: NdsSpacing.s200),
          const NdsButton(label: 'Unavailable', fullWidth: true, onPressed: null),
        ],
      ),
    );
  }
}
