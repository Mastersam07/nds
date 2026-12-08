import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ContactBlockFullExample extends StatelessWidget {
  const ContactBlockFullExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsContactBlock(
      items: [
        NdsContactItem.email('info@example.gov.ng', onPressed: () {}),
        NdsContactItem.phone([
          NdsContactLink(label: '0800 000 0000', onPressed: () {}),
          NdsContactLink(label: '0800 000 0001', onPressed: () {}),
        ]),
        NdsContactItem.address(const [
          NdsContactEntry(
            region: 'Federal Capital Territory',
            text: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
          ),
          NdsContactEntry(region: 'Lagos', text: 'Alausa Secretariat, Block 5\nIkeja'),
          NdsContactEntry(region: 'Kano', text: 'Audu Bako Secretariat\nKano'),
        ], label: 'Offices'),
        NdsContactItem.hours('Monday to Friday, 8am to 4pm\nClosed on public holidays'),
      ],
    );
  }
}
