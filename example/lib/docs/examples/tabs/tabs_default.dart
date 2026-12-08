import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class TabsDefaultExample extends StatelessWidget {
  const TabsDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsTabs(
      semanticLabel: 'Passport services',
      tabs: [
        NdsTab(label: 'Eligibility', content: Text('You can apply if you are a Nigerian citizen with a valid NIN.')),
        NdsTab(
          label: 'Documents',
          content: Text('Bring your NIN slip, birth certificate and two passport photographs.'),
        ),
        NdsTab(
          label: 'Fees',
          content: Text('The fee depends on the number of pages and how long the passport is valid.'),
        ),
      ],
    );
  }
}
