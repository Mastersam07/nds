import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FaqListExample extends StatelessWidget {
  const FaqListExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsFaq(
      title: 'Questions about appointments',
      items: [
        NdsFaqItem(
          question: 'Can I change my appointment?',
          answer: 'Yes, up to 24 hours before it. Use the link in your confirmation email.',
        ),
        NdsFaqItem(question: 'What if I am late?', answer: 'Arrive within 15 minutes of your time, or book again.'),
      ],
    );
  }
}
