import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderLoadingExample extends StatelessWidget {
  const HeaderLoadingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsHeader(
      device: NdsDevice.desktop,
      loading: true,
      lockup: const SizedBox.shrink(),
      onSearch: (query) {},
      onReportGov: () {},
      navigation: const [
        NdsNavItem(label: 'Home'),
        NdsNavItem(label: 'Services'),
        NdsNavItem(label: 'About us'),
        NdsNavItem(label: 'News'),
        NdsNavItem(label: 'Contact'),
      ],
    );
  }
}
