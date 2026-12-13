import 'package:example/common/editor/editor_config.dart';
import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text whose right edge runs past the screen, outside sideways-scrolling areas.
List<String> pastTheEdge(WidgetTester tester, double width) => [
  for (final e in find.byType(RichText).evaluate())
    if (e.renderObject case final RenderBox box when box.hasSize && box.attached)
      if (e.findAncestorWidgetOfExactType<SingleChildScrollView>()?.scrollDirection != Axis.horizontal)
        if (box.localToGlobal(Offset(box.size.width, 0)).dx > width + 0.5) (e.widget as RichText).text.toPlainText(),
];

Future<void> openPlayground(WidgetTester tester, Size size, {double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final editor = EditorController()..update(const EditorConfig().copyWith(textScale: textScale));
  await tester.pumpWidget(DocsApp(editor: editor));
  await tester.pumpAndSettle();
  tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/playground');
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [320.0, 360.0, 420.0]) {
    testWidgets('the playground fits at $width wide (#5)', (tester) async {
      await openPlayground(tester, Size(width, 900));
      expect(tester.takeException(), isNull);
      expect(pastTheEdge(tester, width), isEmpty);
    });
  }

  testWidgets('the top bar fits at 200% text', (tester) async {
    await openPlayground(tester, const Size(480, 900), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(pastTheEdge(tester, 480), isEmpty);
  });

  testWidgets('resizing a loaded page relays out everything', (tester) async {
    await openPlayground(tester, const Size(1440, 900));
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(pastTheEdge(tester, 420), isEmpty);
  });

  testWidgets('Customise is in the menu when the top bar has no room for it', (tester) async {
    await openPlayground(tester, const Size(360, 900));
    expect(find.text('Customise'), findsNothing);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Customise the theme'), findsOneWidget);
    await tester.tap(find.text('Customise the theme'));
    await tester.pumpAndSettle();
    expect(find.text('Brand colour'), findsOneWidget);
  });
}
