import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

const _figures = NdsKeyFigures(
  alignStart: true,
  countUp: false,
  figures: [
    NdsKeyFigure(value: '1,284,301', label: 'Passports issued'),
    NdsKeyFigure(value: '96%', label: 'Within six weeks'),
  ],
);

Future<void> pumpAt(WidgetTester tester, double width, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NdsApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: Align(
        alignment: .topLeft,
        child: SizedBox(width: width, child: _figures),
      ),
    ),
  );
}

/// The number is drawn on a single line.
void expectOneLine(WidgetTester tester, String value) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(value));
  final oneLine = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));
  expect(paragraph.size.height, lessThanOrEqualTo(oneLine + 0.5), reason: '"$value" broke across lines');
}

bool sideBySide(WidgetTester tester) =>
    tester.getTopLeft(find.text('1,284,301')).dy == tester.getTopLeft(find.text('96%')).dy;

void main() {
  testWidgets('a wide row keeps the figures side by side', (tester) async {
    await pumpAt(tester, 1100);
    expect(sideBySide(tester), isTrue);
    expectOneLine(tester, '1,284,301');
  });

  testWidgets('a narrow column stacks the figures instead of breaking the number (#4)', (tester) async {
    await pumpAt(tester, 420);
    expect(sideBySide(tester), isFalse);
    expectOneLine(tester, '1,284,301');
  });

  testWidgets('large text stacks the figures too', (tester) async {
    await pumpAt(tester, 1100, textScale: 2);
    expect(sideBySide(tester), isFalse);
    expectOneLine(tester, '1,284,301');
  });

  testWidgets('a column narrower than the number shrinks it rather than breaking it', (tester) async {
    await pumpAt(tester, 140);
    expectOneLine(tester, '1,284,301');
    expect(tester.takeException(), isNull);
  });
}
