import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class KeyFiguresDefaultExample extends StatelessWidget {
  const KeyFiguresDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const NdsKeyFigures(
      figures: [
        NdsKeyFigure(value: '1,284,301', label: 'Passports issued'),
        NdsKeyFigure(value: '37', label: 'Offices nationwide'),
        NdsKeyFigure(value: '96%', label: 'Processed within six weeks'),
      ],
      source: 'Source: Nigeria Immigration Service, January to November 2026.',
    );
  }
}
