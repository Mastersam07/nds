# FAQ

Common questions and short answers, optionally grouped by topic tabs.

NDS spec: `faq`. Category: Patterns.

Design guidance: https://www.design.gov.ng/patterns/faq/

## Guidance

- Use it for questions people really ask, near the end of a service page, after the main content.
- Don't put what people need before they start in an FAQ. Put it on the page.
- Write questions the way people ask them, not in internal jargon.
- Answer in the first sentence, then add detail or a link to the full guidance.
- Keep to about 4 to 8 questions. Use topic tabs for longer lists.
- Don't open every answer by default.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `String` | Frequently asked questions | The section heading. |
| `body` | `String?` | – | A short intro under the heading. |
| `topics` | `List<NdsFaqTopic>` | – | Topic tabs, each with its questions. |
| `items` | `List<NdsFaqItem>` | – | Questions without tabs. Each has a `question` and an `answer` or `child`. |
| `NdsFaqItem.initiallyOpen` | `bool` | false | Starts that answer open. |

## With topic tabs

Each topic is a tab; each question is an accordion.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FaqTabsExample extends StatelessWidget {
  const FaqTabsExample({super.key});

  @override
  Widget build(BuildContext context) => const NdsFaq(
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
          NdsFaqItem(question: 'Can I get a refund?', answer: 'Fees are refunded only if we cancel your appointment.'),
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
```

## Without tabs

For a short list on one topic.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class FaqListExample extends StatelessWidget {
  const FaqListExample({super.key});

  @override
  Widget build(BuildContext context) => const NdsFaq(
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
```
