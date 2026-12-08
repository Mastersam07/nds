import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LockupTypesExample extends StatelessWidget {
  const LockupTypesExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Pass the approved coat of arms and logos, for example Image.asset(...).
    const arms = ArmsStandIn();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        NdsLockup(type: NdsLockupType.ministry, name: 'Example Affairs', coatOfArms: arms, onPressed: () {}),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(type: NdsLockupType.agency, name: 'Example Records Agency', coatOfArms: arms, onPressed: () {}),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: NdsLockupType.logoWithName,
          name: 'Example Records Agency',
          coatOfArms: arms,
          logo: const LogoStandIn(label: 'Agency logo'),
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: NdsLockupType.sealName,
          name: 'Example Standards Commission',
          seal: const LogoStandIn(label: 'Seal', width: 72, height: 72, round: true),
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s400),
        NdsLockup(
          type: NdsLockupType.governmentService,
          name: 'Example Postal Service',
          logo: const LogoStandIn(label: 'Service logo', width: 90, height: 56),
          onPressed: () {},
        ),
      ],
    );
  }
}
