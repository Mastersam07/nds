import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaLimitExample extends StatelessWidget {
  const TextareaLimitExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480),
      child: NdsTextarea(label: 'Your complaint', required: true, maxLength: 200),
    );
  }
}
