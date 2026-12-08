import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CardDefaultExample extends StatelessWidget {
  const CardDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          NdsCard(
            caption: '3 December 2026',
            title: 'New passport offices open in Kano and Enugu',
            body: 'Two new offices cut the wait for capture appointments in the north and east.',
            onPressed: () {},
          ),
          NdsCard(
            title: 'Renew your passport',
            body: 'Apply online if your passport expires within a year.',
            actions: [NdsButton(label: 'Start now', size: NdsButtonSize.sm, onPressed: () {})],
          ),
          NdsCard(
            size: NdsCardSize.large,
            title: 'Annual report 2025',
            body: 'How we spent our budget and what we delivered.',
            onPressed: () {},
          ),
        ];
        final columns = constraints.maxWidth >= 720 ? 3 : 1;
        return Wrap(
          spacing: NdsSpacing.s200,
          runSpacing: NdsSpacing.s200,
          children: [
            for (final card in cards)
              SizedBox(width: (constraints.maxWidth - NdsSpacing.s200 * (columns - 1)) / columns, child: card),
          ],
        );
      },
    );
  }
}
