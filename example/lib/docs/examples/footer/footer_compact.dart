import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterCompactExample extends StatelessWidget {
  const FooterCompactExample({super.key});

  @override
  Widget build(BuildContext context) => NdsFooter(
    layout: .compact,
    prefix: 'Federal Ministry of',
    name: 'Example Affairs',
    copyright: '© 2026 Federal Ministry of Example Affairs',
    logo: const ArmsStandIn(),
    onHome: () {},
    social: [
      NdsSocialLink(platform: .facebook, onPressed: () {}),
      NdsSocialLink(platform: .x, onPressed: () {}),
      NdsSocialLink(platform: .instagram, onPressed: () {}),
      NdsSocialLink(platform: .linkedin, onPressed: () {}),
      NdsSocialLink(platform: .youtube, onPressed: () {}),
    ],
    legal: [
      NdsFooterLink(label: 'Privacy policy', onPressed: () {}),
      // Cookie settings reopens the banner, so it is a button.
      NdsFooterLink(label: 'Cookie settings', isButton: true, onPressed: () {}),
      NdsFooterLink(label: 'Accessibility statement', onPressed: () {}),
      NdsFooterLink(label: 'Terms of use', onPressed: () {}),
    ],
  );
}
