import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderDesktopExample extends StatelessWidget {
  const HeaderDesktopExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsHeader(
      device: NdsDevice.desktop,
      lockup: NdsLockup(
        type: NdsLockupType.ministry,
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
          subMenuType: NdsSubMenuType.rich,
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
}
