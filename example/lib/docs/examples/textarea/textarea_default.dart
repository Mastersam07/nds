import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TextareaDefaultExample extends StatelessWidget {
  const TextareaDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480),
      child: NdsTextarea(
        label: 'Describe what happened',
        hint: 'Include the date, the office you visited and who you spoke to.',
      ),
    );
  }
}
