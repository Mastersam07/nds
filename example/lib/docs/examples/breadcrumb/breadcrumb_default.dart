import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BreadcrumbDefaultExample extends StatelessWidget {
  const BreadcrumbDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final trail = [
      NdsCrumb(label: 'Home', onPressed: () {}),
      NdsCrumb(label: 'Services', onPressed: () {}),
      NdsCrumb(label: 'Passports', onPressed: () {}),
      NdsCrumb(label: 'Renewals', onPressed: () {}),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NdsBreadcrumb(items: trail.take(2).toList(), current: 'Passports', mobile: NdsBreadcrumbMobile.trail),
        const SizedBox(height: NdsSpacing.s200),
        NdsBreadcrumb(items: trail, current: 'Renew an adult passport', mobile: NdsBreadcrumbMobile.trail),
        const SizedBox(height: NdsSpacing.s200),
        NdsBreadcrumb(items: trail, current: 'Renew an adult passport'),
      ],
    );
  }
}
