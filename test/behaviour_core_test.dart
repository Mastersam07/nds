import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

Widget host(Widget child, {NdsDevice? device}) => NdsApp(
  device: device,
  home: SingleChildScrollView(
    child: Padding(padding: const .all(16), child: child),
  ),
);

/// Opens a modal from a button and returns once it is showing.
Future<void> openModal(WidgetTester tester, WidgetBuilder builder) async {
  await tester.pumpWidget(
    NdsApp(
      home: Builder(
        builder: (context) => Center(
          child: NdsButton(
            label: 'Open',
            onPressed: () => showNdsModal<void>(context: context, builder: builder),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  group('pagination', () {
    test('shows every page up to seven', () {
      expect(NdsPagination.pageWindow(1, 6), [1, 2, 3, 4, 5, 6]);
      expect(NdsPagination.pageWindow(4, 7), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('an ellipsis only hides two or more pages', () {
      expect(NdsPagination.pageWindow(4, 20), [1, 2, 3, 4, 5, null, 20]);
      expect(NdsPagination.pageWindow(7, 20), [1, null, 6, 7, 8, null, 20]);
      expect(NdsPagination.pageWindow(17, 20), [1, null, 16, 17, 18, 19, 20]);
      expect(NdsPagination.pageWindow(1, 8), [1, 2, null, 8]);
    });

    test('mobile shows first, current and last', () {
      expect(NdsPagination.pageWindow(7, 20, siblings: 0), [1, null, 7, null, 20]);
      expect(NdsPagination.pageWindow(1, 5, siblings: 0), [1, null, 5]);
      expect(NdsPagination.pageWindow(3, 5, siblings: 0), [1, 2, 3, 4, 5]);
    });

    testWidgets('the hidden Previous is out of focus and semantics', (tester) async {
      final handle = tester.ensureSemantics();
      final pages = <int>[];
      await tester.pumpWidget(host(NdsPagination(currentPage: 1, totalPages: 3, onPageChanged: pages.add)));
      expect(find.bySemanticsLabel('Previous page'), findsNothing);
      expect(find.bySemanticsLabel('Next page'), findsOneWidget);

      // First Tab lands on page 2: the current page and Previous are skipped.
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      await tester.sendKeyEvent(.enter);
      expect(pages, [2]);

      await tester.tap(find.text('Previous'), warnIfMissed: false);
      expect(pages, [2]);
      handle.dispose();
    });
  });

  group('modal', () {
    testWidgets('Escape calls onClose', (tester) async {
      var closed = 0;
      await openModal(
        tester,
        (context) => NdsModal(
          title: 'Delete draft?',
          onClose: () {
            closed++;
            Navigator.of(context).pop();
          },
        ),
      );
      expect(find.text('Delete draft?'), findsOneWidget);
      await tester.sendKeyEvent(.escape);
      await tester.pumpAndSettle();
      expect(closed, 1);
      expect(find.text('Delete draft?'), findsNothing);
    });

    testWidgets('Escape pops a modal without onClose', (tester) async {
      await openModal(tester, (context) => const NdsModal(type: .alert, title: 'Saved'));
      await tester.sendKeyEvent(.escape);
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('a tap on the scrim does not close it', (tester) async {
      await openModal(tester, (context) => NdsModal(title: 'Delete draft?', onClose: () {}));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Delete draft?'), findsOneWidget);
    });

    testWidgets('focus moves into the panel', (tester) async {
      await openModal(tester, (context) => NdsModal(title: 'Delete draft?', onClose: () {}));
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(find.ancestor(of: find.byWidget(focused!.widget), matching: find.byType(NdsModal)), findsOneWidget);
    });
  });

  group('toast', () {
    Future<BuildContext> app(WidgetTester tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        NdsApp(
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      return ctx;
    }

    testWidgets('errors stay; info closes after its duration', (tester) async {
      final context = await app(tester);
      NdsToast.show(context, status: .error, title: 'Upload failed', message: 'Try again.');
      await tester.pump();
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Upload failed'), findsOneWidget);

      NdsToast.show(context, message: 'Saved.', duration: const Duration(seconds: 2));
      await tester.pump();
      expect(find.text('Upload failed'), findsNothing, reason: 'one toast at a time');
      expect(find.text('Saved.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Saved.'), findsNothing);
    });

    testWidgets('starts with a status word and names its close button', (tester) async {
      final handle = tester.ensureSemantics();
      final context = await app(tester);
      NdsToast.show(context, status: .warning, message: 'One day left.');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Warning: One day left.'), findsOneWidget);
      expect(find.bySemanticsLabel('Close notification'), findsOneWidget);
      expect(const NdsToast(status: .error, title: 'Error saving', message: 'x').semanticText, 'Error saving x');
      handle.dispose();
    });

    testWidgets('sits at the top right on wide screens', (tester) async {
      final context = await app(tester);
      NdsToast.show(context, message: 'Saved.');
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byWidgetPredicate((w) => w is NdsToast));
      expect(rect.top, 16);
      expect(rect.right, tester.view.physicalSize.width / tester.view.devicePixelRatio - 16);
    });
  });

  group('disclosure', () {
    testWidgets('tabs have one tab stop and arrows still move', (tester) async {
      Widget panel(String name) => NdsButton(label: 'Act $name', onPressed: () {});
      await tester.pumpWidget(
        host(
          NdsTabs(
            initialIndex: 1,
            tabs: [
              NdsTab(label: 'One', content: panel('one')),
              NdsTab(label: 'Two', content: panel('two')),
              NdsTab(label: 'Three', content: panel('three')),
            ],
          ),
        ),
      );
      String? focused() => switch (FocusManager.instance.primaryFocus?.context) {
        final context? => [
          context.findAncestorWidgetOfExactType<NdsPressable>()?.semanticLabel,
          context.findAncestorWidgetOfExactType<NdsButton>()?.label,
        ].nonNulls.firstOrNull,
        null => null,
      };

      // The first Tab lands on the open tab, not the first one.
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(focused(), startsWith('Two'));

      // The next Tab goes to the panel, past tab Three.
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(focused(), 'Act two');

      await tester.sendKeyDownEvent(.shiftLeft);
      await tester.sendKeyEvent(.tab);
      await tester.sendKeyUpEvent(.shiftLeft);
      await tester.pump();
      expect(focused(), startsWith('Two'));

      await tester.sendKeyEvent(.arrowLeft);
      await tester.pump();
      expect(focused(), startsWith('One'));
      expect(find.text('Act one'), findsOneWidget);

      await tester.sendKeyEvent(.end);
      await tester.pump();
      expect(focused(), startsWith('Three'));

      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(focused(), 'Act three');
    });

    testWidgets('accordion trigger is a heading button with expanded state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(const NdsAccordion(title: 'Who can apply', content: 'Anyone.')));
      final node = tester.getSemantics(find.bySemanticsLabel('Who can apply'));
      final flags = node.getSemanticsData().flagsCollection;
      expect(flags.isHeader, isTrue);
      expect(flags.isButton, isTrue);
      expect(node.getSemanticsData().flagsCollection.isExpanded, isNot(Tristate.isTrue));
      await tester.tap(find.text('Who can apply'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Who can apply')).getSemanticsData().flagsCollection.isExpanded,
        Tristate.isTrue,
      );
      handle.dispose();
    });
  });

  group('feedback', () {
    testWidgets('alert starts with a status word and can take focus', (tester) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(host(NdsAlert(status: .success, message: 'Saved.', focusNode: node)));
      expect(find.bySemanticsLabel(RegExp(r'^Success:\s*Saved\.$')), findsOneWidget);
      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('official banner uses short text on phones', (tester) async {
      await tester.pumpWidget(host(const NdsBanner.official(), device: .mobile));
      expect(find.text('Official government website'), findsOneWidget);
      await tester.pumpWidget(host(const NdsBanner.official(), device: .desktop));
      expect(find.text('An official website of the Federal Government of Nigeria'), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('expanding the breadcrumb focuses the first revealed crumb', (tester) async {
      await tester.pumpWidget(
        host(
          NdsBreadcrumb(
            items: [
              for (final label in ['Home', 'Services', 'Passports', 'Renew']) NdsCrumb(label: label, onPressed: () {}),
            ],
            current: 'Apply',
          ),
        ),
      );
      await tester.tap(find.text('…'));
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(find.descendant(of: find.byWidget(focused!.widget), matching: find.text('Services')), findsOneWidget);
    });
  });

  group('data table', () {
    testWidgets('sort is stable', (tester) async {
      final rows = [('a', 1), ('b', 2), ('c', 1), ('d', 2)];
      await tester.pumpWidget(
        host(
          NdsDataTable<(String, int)>(
            caption: 'Rows',
            columns: [
              NdsTableColumn(label: 'Name', cell: (r) => r.$1),
              NdsTableColumn(label: 'Wait', cell: (r) => '${r.$2}', sortKey: (r) => r.$2, numeric: true),
            ],
            rows: rows,
            initialSortColumn: 1,
          ),
        ),
      );
      List<String> order() => [
        for (final name in ['a', 'b', 'c', 'd']) name,
      ]..sort((x, y) => tester.getTopLeft(find.text(x)).dy.compareTo(tester.getTopLeft(find.text(y)).dy));
      expect(order(), ['a', 'c', 'b', 'd']);
      await tester.tap(find.text('Wait'));
      await tester.pump();
      expect(order(), ['b', 'd', 'a', 'c']);
    });
  });
}
