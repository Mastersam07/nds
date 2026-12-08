import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BadgeTypesExample extends StatefulWidget {
  const BadgeTypesExample({super.key});

  @override
  State<BadgeTypesExample> createState() => _BadgeTypesExampleState();
}

class _BadgeTypesExampleState extends State<BadgeTypesExample> {
  final Set<String> _filters = {'Lagos', 'Abuja'};

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NdsSpacing.s100,
      runSpacing: NdsSpacing.s100,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: [
        NdsBadge(label: 'Verified', variant: NdsBadgeVariant.success, icon: NdsIcons.success),
        const NdsBadge.numeric(count: 12, countLabel: 'unread messages', variant: NdsBadgeVariant.info),
        for (final f in _filters)
          NdsBadge.dismissible(
            label: f,
            removeLabel: 'Remove $f filter',
            onRemove: () => setState(() => _filters.remove(f)),
          ),
      ],
    );
  }
}
