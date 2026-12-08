import 'package:flutter/material.dart';
import 'package:nds_flutter/material.dart';
import 'package:nds_flutter/nds_flutter.dart';

class MaterialInteropExample extends StatefulWidget {
  const MaterialInteropExample({super.key});

  @override
  State<MaterialInteropExample> createState() => _MaterialInteropExampleState();
}

class _MaterialInteropExampleState extends State<MaterialInteropExample> {
  bool _updates = true;
  double _pages = 32;

  @override
  Widget build(BuildContext context) {
    return NdsMaterial(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TextField(
              decoration: InputDecoration(labelText: 'Material TextField', hintText: 'Themed from NDS'),
            ),
            const SizedBox(height: NdsSpacing.s200),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Material Switch'),
              value: _updates,
              onChanged: (v) => setState(() => _updates = v),
            ),
            Slider(
              value: _pages,
              min: 32,
              max: 64,
              divisions: 1,
              label: '${_pages.round()} pages',
              onChanged: (v) => setState(() => _pages = v),
            ),
            const SizedBox(height: NdsSpacing.s200),
            Wrap(
              spacing: NdsSpacing.s200,
              runSpacing: NdsSpacing.s200,
              children: [
                FilledButton(onPressed: () {}, child: const Text('Material FilledButton')),
                NdsButton(label: 'NdsButton', onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
