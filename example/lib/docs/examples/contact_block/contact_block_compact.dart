import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ContactBlockCompactExample extends StatelessWidget {
  const ContactBlockCompactExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsContactBlock(
      type: NdsContactBlockType.compact,
      items: [
        NdsContactItem.email('info@example.gov.ng', onPressed: () {}),
        NdsContactItem.phone([NdsContactLink(label: '0800 000 0000', onPressed: () {})]),
        NdsContactItem.address(const [
          NdsContactEntry(region: 'Federal Capital Territory', text: 'Federal Secretariat, Phase 1, Abuja'),
        ]),
      ],
    );
  }
}
