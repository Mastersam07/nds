import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FooterCompactExample extends StatelessWidget {
  const FooterCompactExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsFooter(
      layout: NdsFooterLayout.compact,
      prefix: 'Federal Ministry of',
      name: 'Example Affairs',
      copyright: '© 2026 Federal Ministry of Example Affairs',
      logo: const ArmsStandIn(),
      onHome: () {},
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
