import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkInlineExample extends StatefulWidget {
  const LinkInlineExample({super.key});

  @override
  State<LinkInlineExample> createState() => _LinkInlineExampleState();
}

class _LinkInlineExampleState extends State<LinkInlineExample> {
  late final TapGestureRecognizer _recognizer = TapGestureRecognizer()
    ..onTap = () => NdsToast.show(context, message: 'You opened the eligibility rules.');

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Before you apply, read the '),
            ndsLinkSpan(context, text: 'eligibility rules', recognizer: _recognizer),
            const TextSpan(text: ' so you have the right documents ready.'),
          ],
        ),
      ),
    );
  }
}
