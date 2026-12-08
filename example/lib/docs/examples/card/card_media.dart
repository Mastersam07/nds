import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CardMediaExample extends StatelessWidget {
  const CardMediaExample({super.key});

  @override
  Widget build(BuildContext context) {
    final photo = Container(
      width: 400,
      height: 300,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [NdsPalette.brand700, NdsPalette.brand300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NdsCard(
          media: photo,
          caption: 'Guide',
          title: 'Prepare for your capture appointment',
          body: 'What to bring, what to wear and how long it takes.',
          horizontal: true,
          onPressed: () {},
        ),
        const SizedBox(height: NdsSpacing.s300),
        SizedBox(
          width: 320,
          child: NdsCard(
            media: photo,
            mediaAspectRatio: 16 / 9,
            padding: NdsCardPadding.fullBleed,
            title: 'Watch: applying online',
            body: 'A two-minute walkthrough of the form.',
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}
