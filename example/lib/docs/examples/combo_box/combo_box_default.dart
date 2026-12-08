import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class ComboBoxDefaultExample extends StatefulWidget {
  const ComboBoxDefaultExample({super.key});

  @override
  State<ComboBoxDefaultExample> createState() => _ComboBoxDefaultExampleState();
}

class _ComboBoxDefaultExampleState extends State<ComboBoxDefaultExample> {
  String? _lga;

  static const _lgas = [
    'Agege',
    'Ajeromi-Ifelodun',
    'Alimosho',
    'Amuwo-Odofin',
    'Apapa',
    'Badagry',
    'Epe',
    'Eti-Osa',
    'Ibeju-Lekki',
    'Ifako-Ijaiye',
    'Ikeja',
    'Ikorodu',
    'Kosofe',
    'Lagos Island',
    'Lagos Mainland',
    'Mushin',
    'Ojo',
    'Oshodi-Isolo',
    'Shomolu',
    'Surulere',
  ];

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: NdsComboBox<String>(
        label: 'Local government area',
        hint: 'Start typing, then choose from the list.',
        options: [for (final l in _lgas) NdsOption(value: l, label: l)],
        value: _lga,
        onChanged: (v) => setState(() => _lga = v),
      ),
    );
  }
}
