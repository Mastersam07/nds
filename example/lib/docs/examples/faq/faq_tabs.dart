import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FaqTabsExample extends StatelessWidget {
  const FaqTabsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsFaq(
      body: 'Answers to the questions people ask us most. Can\'t find yours? Contact us.',
      topics: [
        NdsFaqTopic(
          label: 'General',
          items: [
            NdsFaqItem(
              question: 'How long does an application take?',
              answer: 'Most applications are decided within 10 working days. We email you when there is a decision.',
            ),
            NdsFaqItem(
              question: 'Can I apply on behalf of someone else?',
              answer: 'Yes, if you have their written permission. Upload it with the application.',
            ),
          ],
        ),
        NdsFaqTopic(
          label: 'Payments',
          items: [
            NdsFaqItem(
              question: 'How do I pay?',
              answer:
                  'Pay online by card or bank transfer at the end of the application. Fees are in naira, such as ₦5,000.',
            ),
            NdsFaqItem(
              question: 'Can I get a refund?',
              answer: 'Fees are refunded only if we cancel your appointment.',
            ),
          ],
        ),
        NdsFaqTopic(
          label: 'Appointments',
          items: [
            NdsFaqItem(
              question: 'What should I bring?',
              answer: 'Your appointment letter, a photo ID and the receipt for your payment.',
            ),
          ],
        ),
      ],
    );
  }
}
