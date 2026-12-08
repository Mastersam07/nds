import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CookieBannerDefaultExample extends StatefulWidget {
  const CookieBannerDefaultExample({super.key});

  @override
  State<CookieBannerDefaultExample> createState() => _CookieBannerDefaultExampleState();
}

class _CookieBannerDefaultExampleState extends State<CookieBannerDefaultExample> {
  String? _choice;

  @override
  Widget build(BuildContext context) {
    // In an app, wrap the screen in NdsCookieBannerLayer to pin the banner
    // to the bottom corner. Here it sits in the preview so you can see it.
    if (_choice != null) {
      return NdsButton(
        label: 'You chose “$_choice”. Show the banner again',
        variant: NdsButtonVariant.tertiary,
        onPressed: () => setState(() => _choice = null),
      );
    }
    return SizedBox(
      width: 360,
      child: NdsCookieBanner(
        onAccept: () => setState(() => _choice = 'Accept'),
        onReject: () => setState(() => _choice = 'Reject'),
        onPrivacy: () {},
      ),
    );
  }
}
