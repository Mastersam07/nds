import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderMobileExample extends StatelessWidget {
  const HeaderMobileExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 375,
      child: NdsHeader(
        device: NdsDevice.mobile,
        mobileMenu: NdsHeaderMobileMenu.drillDown,
        lockup: NdsLockup(
          type: NdsLockupType.agency,
          name: 'Example Records Agency',
          coatOfArms: const ArmsStandIn(),
          mobile: true,
          onPressed: () {},
        ),
        onSearch: (query) {},
        onReportGov: () {},
        navigation: [
          NdsNavItem(label: 'Home', current: true, onPressed: () {}),
          NdsNavItem(
            label: 'Services',
            links: [
              NdsNavLink(label: 'Register a business', onPressed: () {}),
              NdsNavLink(label: 'File annual returns', onPressed: () {}),
            ],
          ),
          NdsNavItem(label: 'Contact', onPressed: () {}),
        ],
      ),
    );
  }
}
