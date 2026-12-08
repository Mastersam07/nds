import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterTwoToneExample extends StatelessWidget {
  const FooterTwoToneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsFooter(
      layout: NdsFooterLayout.twoTone,
      prefix: 'Federal Ministry of',
      name: 'Example Affairs',
      copyright: '© 2026 Federal Ministry of Example Affairs',
      logo: const ArmsStandIn(),
      onHome: () {},
      groups: [
        NdsFooterGroup(
          heading: 'Services',
          links: [
            NdsFooterLink(label: 'Passports', onPressed: () {}),
            NdsFooterLink(label: 'Births and deaths', onPressed: () {}),
            NdsFooterLink(label: 'Fees and payments', onPressed: () {}),
          ],
        ),
        NdsFooterGroup(
          heading: 'About us',
          links: [
            NdsFooterLink(label: 'Who we are', onPressed: () {}),
            NdsFooterLink(label: 'Leadership', onPressed: () {}),
            NdsFooterLink(label: 'Careers', onPressed: () {}),
          ],
        ),
        NdsFooterGroup(
          heading: 'News and media',
          links: [
            NdsFooterLink(label: 'Press releases', onPressed: () {}),
            NdsFooterLink(label: 'Publications', onPressed: () {}),
          ],
        ),
      ],
      contact: NdsFooterContact(
        email: 'info@example.gov.ng',
        onEmail: () {},
        phone: '0800 000 0000',
        onPhone: () {},
        region: 'Federal Capital Territory',
        address: 'Federal Secretariat, Phase 1\nShehu Shagari Way, Abuja',
      ),
      social: [
        NdsSocialLink(platform: NdsSocialPlatform.facebook, onPressed: () {}),
        NdsSocialLink(platform: NdsSocialPlatform.x, onPressed: () {}),
        NdsSocialLink(platform: NdsSocialPlatform.instagram, onPressed: () {}),
        NdsSocialLink(platform: NdsSocialPlatform.linkedin, onPressed: () {}),
        NdsSocialLink(platform: NdsSocialPlatform.youtube, onPressed: () {}),
      ],
      legal: [
        NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
        NdsFooterLink(label: 'Cookie settings', onPressed: () {}),
        NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
        NdsFooterLink(label: 'Terms of use', onPressed: () {}),
      ],
    );
  }
}
