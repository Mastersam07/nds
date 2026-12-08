import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

Widget host(Widget child) => NdsApp(
  home: SingleChildScrollView(
    child: Padding(padding: const .all(16), child: child),
  ),
);

void main() {
  group('tokens', () {
    test('colour roles match the NDS token values', () {
      const c = NdsColors.naijaGreen;
      expect(c.primary.base, const Color(0xFF007345));
      expect(c.textPrimary, const Color(0xFF171717));
      expect(c.borderFocus, const Color(0xFF008751));
      expect(c.error.surface, const Color(0xFFD32F2F));
    });

    test('type and layout follow the device', () {
      expect(NdsTypography.forDevice(.mobile).displayLarge.fontSize, 36);
      expect(NdsTypography.forDevice(.tablet).displayLarge.fontSize, 60);
      expect(NdsTypography.forDevice(.desktop).displayLarge.fontSize, 72);
      expect(NdsTypography.forDevice(.desktop).bodyMedium.fontSize, 16);
      expect(NdsLayout.forDevice(.desktop).gridColumns, 12);
      expect(NdsDevice.fromWidth(767), NdsDevice.mobile);
      expect(NdsDevice.fromWidth(768), NdsDevice.tablet);
      expect(NdsDevice.fromWidth(1280), NdsDevice.desktop);
    });

    test('pagination window', () {
      expect(NdsPagination.pageWindow(7, 20), [1, null, 6, 7, 8, null, 20]);
      expect(NdsPagination.pageWindow(1, 4), [1, 2, 3, 4]);
    });

    test('date parts reject impossible dates', () {
      expect(const NdsDateParts(day: '31', month: '2', year: '2000').date, isNull);
      expect(const NdsDateParts(day: '29', month: '2', year: '2000').date, DateTime(2000, 2, 29));
    });

    test('every icon has geometry', () {
      expect(NdsIcons.all, hasLength(37));
      for (final icon in NdsIcons.all) {
        expect(icon.shapes, isNotEmpty, reason: icon.name);
      }
    });
  });

  group('components', () {
    testWidgets('button calls onPressed and exposes a button', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(NdsButton(label: 'Continue', onPressed: () => taps++)));
      await tester.tap(find.text('Continue'));
      expect(taps, 1);
      expect(tester.getSemantics(find.text('Continue')), isNotNull);
    });

    testWidgets('disabled button ignores taps', (tester) async {
      await tester.pumpWidget(host(const NdsButton(label: 'Unavailable', onPressed: null)));
      await tester.tap(find.text('Unavailable'), warnIfMissed: false);
    });

    testWidgets('text input shows label, hint and error', (tester) async {
      await tester.pumpWidget(
        host(
          const NdsTextInput(
            label: 'Full name',
            hint: 'As on your NIN slip',
            errorText: 'Enter your full name',
            required: true,
          ),
        ),
      );
      expect(find.textContaining('Full name', findRichText: true), findsOneWidget);
      // The error replaces the hint, as in the NDS template.
      expect(find.text('As on your NIN slip'), findsNothing);
      expect(find.text('Enter your full name'), findsOneWidget);
    });

    testWidgets('text input accepts typing', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(host(NdsTextInput(label: 'Name', controller: controller)));
      await tester.enterText(find.byType(EditableText), 'Ada');
      expect(controller.text, 'Ada');
    });

    testWidgets('phone input shows +234 and keeps digits only', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(host(NdsTextInput(label: 'Phone', type: .phone, controller: controller)));
      expect(find.text('+234'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '80a312');
      expect(controller.text, '80312');
    });

    testWidgets('checkbox toggles', (tester) async {
      var value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) =>
                NdsCheckbox(label: 'I agree', value: value, onChanged: (v) => setState(() => value = v)),
          ),
        ),
      );
      await tester.tap(find.text('I agree'));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets('select opens and chooses', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => NdsSelect<String>(
              label: 'State',
              options: const [
                NdsOption(value: 'la', label: 'Lagos'),
                NdsOption(value: 'on', label: 'Ondo'),
              ],
              value: chosen,
              onChanged: (v) => setState(() => chosen = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Select an option'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ondo'));
      await tester.pumpAndSettle();
      expect(chosen, 'on');
      expect(find.text('Ondo'), findsOneWidget);
    });

    testWidgets('accordion opens', (tester) async {
      await tester.pumpWidget(host(const NdsAccordion(title: 'Who can apply?', content: 'Any citizen.')));
      expect(find.text('Any citizen.'), findsNothing);
      await tester.tap(find.text('Who can apply?'));
      await tester.pumpAndSettle();
      expect(find.text('Any citizen.'), findsOneWidget);
    });

    testWidgets('tabs switch panels', (tester) async {
      await tester.pumpWidget(
        host(
          const NdsTabs(
            tabs: [
              NdsTab(label: 'One', content: Text('First panel')),
              NdsTab(label: 'Two', content: Text('Second panel')),
            ],
          ),
        ),
      );
      expect(find.text('First panel'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(find.text('Second panel'), findsOneWidget);
    });

    testWidgets('toast shows and closes', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => NdsButton(
              label: 'Save',
              onPressed: () => NdsToast.show(context, message: 'Saved'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('modal returns the chosen action', (tester) async {
      bool? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => NdsButton(
              label: 'Open',
              onPressed: () async {
                result = await showNdsModal<bool>(
                  context: context,
                  builder: (context) => NdsModal(
                    title: 'Withdraw?',
                    confirmLabel: 'Withdraw',
                    cancelLabel: 'Keep',
                    onConfirm: () => Navigator.of(context).pop(true),
                    onCancel: () => Navigator.of(context).pop(false),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('every component renders at phone and desktop widths', (tester) async {
      for (final size in const [Size(375, 2400), Size(1440, 2400)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          NdsApp(
            home: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  const NdsBanner.official(),
                  NdsBanner.siteWide(
                    message: 'New fees from 1 January.',
                    linkText: 'See fees',
                    onLink: () {},
                    onDismiss: () {},
                  ),
                  const NdsAlert(status: .warning, title: 'Heads up', message: 'Save your answers.'),
                  const Wrap(
                    children: [
                      NdsBadge(label: 'Draft'),
                      NdsBadge.numeric(count: 3, countLabel: 'items'),
                    ],
                  ),
                  NdsBreadcrumb(
                    items: [NdsCrumb(label: 'Home', onPressed: () {})],
                    current: 'Passports',
                  ),
                  NdsPagination(currentPage: 3, totalPages: 9, onPageChanged: (_) {}),
                  const NdsStepper(
                    steps: [
                      NdsStep(label: 'A'),
                      NdsStep(label: 'B'),
                      NdsStep(label: 'C'),
                    ],
                    currentStep: 1,
                  ),
                  const NdsStepper(
                    steps: [
                      NdsStep(label: 'A'),
                      NdsStep(label: 'B'),
                      NdsStep(label: 'C'),
                    ],
                    layout: .vertical,
                  ),
                  NdsCard(title: 'Renew your passport', body: 'Apply online.', onPressed: () {}),
                  const NdsKeyFigures(
                    countUp: false,
                    figures: [NdsKeyFigure(value: '37', label: 'Offices')],
                  ),
                  NdsDataTable<int>(
                    caption: 'Numbers',
                    columns: [NdsTableColumn(label: 'N', cell: (n) => '$n', sortKey: (n) => n, numeric: true)],
                    rows: const [3, 1, 2],
                  ),
                  const NdsTextarea(label: 'Message', maxLength: 50),
                  NdsSearchField(onSubmitted: (_) {}),
                  const NdsDateInput(legend: 'Date of birth'),
                  NdsFileUpload(label: 'Photo', files: const [], onChoose: () {}),
                  NdsErrorSummary(
                    errors: [NdsErrorItem(text: 'Enter your name', onTap: () {})],
                  ),
                  NdsToggle(label: 'Email updates', value: true, onChanged: (_) {}),
                  NdsRadioGroup<int>(
                    legend: 'Pick one',
                    options: const [NdsRadioOption(value: 1, label: 'One')],
                    value: 1,
                    onChanged: (_) {},
                  ),
                  NdsComboBox<String>(
                    label: 'LGA',
                    options: const [NdsOption(value: 'a', label: 'Agege')],
                    value: null,
                    onChanged: (_) {},
                  ),
                  const NdsSpinner(),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      }
      tester.view.reset();
    });
  });
}
