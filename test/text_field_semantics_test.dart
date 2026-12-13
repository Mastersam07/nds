import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart' show SemanticsData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

SemanticsData fieldData(WidgetTester tester) => tester.getSemantics(find.byType(EditableText)).getSemanticsData();

Future<void> pumpField(WidgetTester tester, Widget field) => tester.pumpWidget(
  NdsApp(
    home: Column(
      children: [
        const Text('BRAND'),
        field,
        Row(
          children: [
            for (final stop in ['50', '100', '200']) Text(stop),
          ],
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets('a text field is its own node, named only by its label (#3)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpField(tester, NdsTextInput(label: 'Hex colour', controller: TextEditingController(), prefixText: '#'));
    final data = fieldData(tester);
    expect(data.label, 'Hex colour');
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    // The prefix, the section heading and the swatch labels stay out of it.
    expect(data.label, isNot(contains('#')));
    expect(data.label, isNot(contains('BRAND')));
    // The visible label is not read a second time beside the field.
    expect(find.bySemanticsLabel('Hex colour'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a disabled field says so', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpField(tester, NdsTextInput(label: 'NIN', controller: TextEditingController(), enabled: false));
    expect(fieldData(tester).flagsCollection.isEnabled, Tristate.isFalse);
    handle.dispose();
  });

  testWidgets('required and optional reach the field', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpField(tester, NdsTextInput(label: 'Email', controller: TextEditingController(), required: true));
    expect(fieldData(tester).flagsCollection.isRequired, Tristate.isTrue);
    await pumpField(tester, NdsTextInput(label: 'Middle name', controller: TextEditingController(), optional: true));
    expect(fieldData(tester).label, 'Middle name (optional)');
    handle.dispose();
  });

  testWidgets('a textarea is its own node too', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpField(tester, NdsTextarea(label: 'What happened?', controller: TextEditingController()));
    final data = fieldData(tester);
    expect(data.label, 'What happened?');
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    handle.dispose();
  });
}
