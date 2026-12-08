import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class BannerTypesExample extends StatefulWidget {
  const BannerTypesExample({super.key});

  @override
  State<BannerTypesExample> createState() => _BannerTypesExampleState();
}

class _BannerTypesExampleState extends State<BannerTypesExample> {
  bool _showAnnouncement = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NdsBanner.official(onKnow: () {}),
        const SizedBox(height: NdsSpacing.s200),
        if (_showAnnouncement)
          NdsBanner.siteWide(
            message: 'New passport fees apply from 1 January 2027.',
            linkText: 'See the new fees',
            onLink: () {},
            onDismiss: () => setState(() => _showAnnouncement = false),
          )
        else
          NdsButton(
            label: 'Show announcement again',
            variant: NdsButtonVariant.tertiary,
            onPressed: () => setState(() => _showAnnouncement = true),
          ),
      ],
    );
  }
}
