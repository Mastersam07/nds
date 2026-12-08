import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkSizesExample extends StatelessWidget {
  const LinkSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        NdsLink(label: 'Small link', size: .sm, standalone: true, onPressed: () {}),
        NdsLink(label: 'Medium link', standalone: true, onPressed: () {}),
        NdsLink(label: 'Large link', size: .lg, standalone: true, onPressed: () {}),
        NdsLink(label: 'Visited link', size: .lg, visited: true, standalone: true, onPressed: () {}),
        NdsLink(
          label: 'Open the NIPOST site',
          size: .lg,
          trailingIcon: NdsIcons.externalLink,
          standalone: true,
          onPressed: () {},
        ),
      ],
    );
  }
}
