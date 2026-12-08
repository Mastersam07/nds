import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/components.dart';
import 'package:example/docs/docs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

Future<void> _pump(WidgetTester tester, Size size, WidgetBuilder builder) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final editor = EditorController();
  await tester.pumpWidget(
    EditorScope(
      controller: editor,
      child: NdsApp(
        theme: editor.theme,
        home: Builder(builder: (context) => SingleChildScrollView(child: builder(context))),
      ),
    ),
  );
  await tester.pump();
}

ComponentExample _example(String id) =>
    componentGroups.expand((g) => g.pages).expand((d) => d.examples).firstWhere((e) => e.id == id);

void main() {
  for (final size in [const Size(375, 800), const Size(1440, 1000)]) {
    for (final doc in componentGroups.expand((g) => g.pages)) {
      for (final example in doc.examples) {
        testWidgets('${example.id} at ${size.width}', (tester) async {
          await _pump(tester, size, example.builder);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('header submenu opens and closes', (tester) async {
    await _pump(tester, const Size(1440, 1000), _example('header_desktop').builder);
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Passports'), findsOneWidget);
    await tester.tap(find.text('Passports'));
    await tester.pumpAndSettle();
    expect(find.text('Passports'), findsNothing);
    await tester.tap(find.text('About us'));
    await tester.pumpAndSettle();
    expect(find.text('The people who run the ministry.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile header drills down', (tester) async {
    await _pump(tester, const Size(375, 800), _example('header_mobile').builder);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Register a business'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Register a business'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('language switcher changes language', (tester) async {
    await _pump(tester, const Size(1440, 1000), _example('language_switcher_default').builder);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yorùbá'));
    await tester.pumpAndSettle();
    expect(find.text('Yorùbá'), findsOneWidget);
    expect(find.text('Hausa'), findsNothing);
  });

  testWidgets('leadership search shows the empty state', (tester) async {
    await _pump(tester, const Size(1440, 1000), _example('leadership_all').builder);
    await tester.enterText(find.byType(EditableText), 'Zainab');
    await tester.pumpAndSettle();
    expect(find.textContaining('No results found'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'finance');
    await tester.pumpAndSettle();
    expect(find.text('Hauwa Bello'), findsOneWidget);
    expect(find.text('Musa Ibrahim'), findsNothing);
  });

  testWidgets('cookie banner hides after a choice', (tester) async {
    await _pump(tester, const Size(1440, 1000), _example('cookie_banner_layer').builder);
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    expect(find.text('Reject'), findsNothing);
    expect(find.text('Cookie settings'), findsOneWidget);
  });
}
