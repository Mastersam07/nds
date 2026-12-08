import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LinkSizesExample extends StatelessWidget {
  const LinkSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NdsLink(label: 'Small link', size: NdsLinkSize.sm, standalone: true, onPressed: () {}),
        NdsLink(label: 'Medium link', standalone: true, onPressed: () {}),
        NdsLink(label: 'Large link', size: NdsLinkSize.lg, standalone: true, onPressed: () {}),
        NdsLink(label: 'Visited link', size: NdsLinkSize.lg, visited: true, standalone: true, onPressed: () {}),
        NdsLink(
          label: 'Open the NIPOST site',
          size: NdsLinkSize.lg,
          trailingIcon: NdsIcons.externalLink,
          standalone: true,
          onPressed: () {},
        ),
      ],
    );
  }
}
