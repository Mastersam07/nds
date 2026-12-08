import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class AccordionGroupExample extends StatelessWidget {
  const AccordionGroupExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 560),
      child: NdsAccordionGroup(
        children: [
          NdsAccordion(
            title: 'Who can apply?',
            initiallyOpen: true,
            content: 'Any Nigerian citizen aged 18 or over with a National Identification Number.',
          ),
          NdsAccordion(
            title: 'How long does it take?',
            content: 'Most applications are processed within six weeks of your capture appointment.',
          ),
          NdsAccordion(
            title: 'Can someone collect it for me?',
            content: 'No. You must collect your passport in person so we can confirm your identity.',
          ),
        ],
      ),
    );
  }
}
