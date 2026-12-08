import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BadgeVariantsExample extends StatelessWidget {
  const BadgeVariantsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: NdsSpacing.s100,
      runSpacing: NdsSpacing.s100,
      alignment: WrapAlignment.center,
      children: [
        NdsBadge(label: 'Draft'),
        NdsBadge(label: 'In review', variant: NdsBadgeVariant.info),
        NdsBadge(label: 'Approved', variant: NdsBadgeVariant.success),
        NdsBadge(label: 'Action needed', variant: NdsBadgeVariant.warning),
        NdsBadge(label: 'Rejected', variant: NdsBadgeVariant.error),
      ],
    );
  }
}
