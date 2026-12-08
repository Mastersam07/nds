import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'disclosure.dart';

/// One question and its short answer.
class NdsFaqItem {
  const NdsFaqItem({required this.question, this.answer, this.child, this.initiallyOpen = false})
    : assert(answer != null || child != null, 'Give an answer or a child.');

  final String question;
  final String? answer;

  /// A richer answer, such as text with a link.
  final Widget? child;

  /// Starts with the answer showing.
  final bool initiallyOpen;
}

/// A topic tab and its questions.
class NdsFaqTopic {
  const NdsFaqTopic({required this.label, required this.items});

  final String label;
  final List<NdsFaqItem> items;
}

/// The FAQ pattern: a heading, a short intro and common questions as
/// accordions, optionally grouped by topic tabs.
///
/// Give [topics] for tabs, or [items] for one short list on one topic.
///
/// Design guidance: https://www.design.gov.ng/patterns/faq/
class NdsFaq extends StatelessWidget {
  const NdsFaq({
    super.key,
    this.title = 'Frequently asked questions',
    this.body,
    this.topics = const [],
    this.items = const [],
    this.topicsLabel = 'Topics',
  });

  final String title;

  /// A short intro under the heading.
  final String? body;

  /// Two to five topics, shown as tabs.
  final List<NdsFaqTopic> topics;

  /// Questions without tabs.
  final List<NdsFaqItem> items;

  /// The accessible name of the tab list.
  final String topicsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;

    Widget questions(List<NdsFaqItem> list) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 800),
      child: NdsAccordionGroup(
        children: [
          for (final item in list)
            NdsAccordion(
              title: item.question,
              content: item.answer,
              emphasized: true,
              initiallyOpen: item.initiallyOpen,
              child: item.child,
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.font(t.headlineLarge.copyWith(fontWeight: .w700)).copyWith(color: c.textPrimary),
          ),
        ),
        if (body case final body?) ...[
          const SizedBox(height: NdsSpacing.s100),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(body, style: t.bodyMedium.copyWith(color: c.textSecondary)),
          ),
        ],
        const SizedBox(height: NdsSpacing.s400),
        if (topics.isNotEmpty)
          NdsTabs(
            semanticLabel: topicsLabel,
            tabs: [
              for (final topic in topics)
                NdsTab(
                  label: topic.label,
                  showHeading: false,
                  content: Padding(
                    padding: const .only(top: NdsSpacing.s200),
                    child: questions(topic.items),
                  ),
                ),
            ],
          )
        else
          questions(items),
      ],
    );
  }
}
