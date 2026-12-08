import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LockupMobileExample extends StatelessWidget {
  const LockupMobileExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsLockup(
      type: NdsLockupType.ministry,
      name: 'Example Affairs and Long Names',
      coatOfArms: const ArmsStandIn(),
      mobile: true,
      onPressed: () {},
    );
  }
}
