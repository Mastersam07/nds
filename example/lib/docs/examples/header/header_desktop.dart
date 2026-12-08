import 'dart:math' as math;

import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderDesktopExample extends StatelessWidget {
  const HeaderDesktopExample({super.key});

  @override
  // The desktop layout needs room. On a phone the preview scrolls sideways
  // instead of squeezing the lockup.
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      scrollDirection: .horizontal,
      child: SizedBox(width: math.max(box.maxWidth, 720), child: _header()),
    ),
  );

  Widget _header() => NdsHeader(
    device: .desktop,
    lockup: NdsLockup(
      type: .ministry,
      name: 'Example Affairs',
      coatOfArms: const ArmsStandIn(),
      mobile: false,
      onPressed: () {},
    ),
    onSearch: (query) {},
    onReportGov: () {},
    navigation: [
      NdsNavItem(label: 'Home', onPressed: () {}),
      NdsNavItem(
        label: 'Services',
        current: true,
        links: [
          NdsNavLink(label: 'Passports', onPressed: () {}),
          NdsNavLink(label: 'Births and deaths', onPressed: () {}),
          NdsNavLink(label: 'Fees and payments', onPressed: () {}),
        ],
      ),
      NdsNavItem(
        label: 'About us',
        subMenuType: .rich,
        subMenuHeading: 'Who we are',
        links: [
          NdsNavLink(label: 'Our mandate', description: 'What the law asks us to do.', onPressed: () {}),
          NdsNavLink(label: 'Leadership', description: 'The people who run the ministry.', onPressed: () {}),
        ],
      ),
      NdsNavItem(label: 'News', onPressed: () {}),
      NdsNavItem(label: 'Contact', onPressed: () {}),
    ],
  );
}
