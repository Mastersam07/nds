import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

Widget host(Widget child) => NdsApp(
  home: SingleChildScrollView(
    child: Padding(padding: const .all(16), child: child),
  ),
);

SemanticsData semanticsOf(WidgetTester tester, Finder finder) => tester.getSemantics(finder).getSemanticsData();

/// The box decoration of each date part, in order: day, month, year.
List<Color?> partBorders(WidgetTester tester) => [
  for (final box in tester.widgetList<Container>(
    find.descendant(of: find.byType(NdsDateInput), matching: find.byType(Container)),
  ))
    if (box.decoration case BoxDecoration(border: Border(:final top)) when box.constraints?.maxHeight == 40) top.color,
];

void main() {
  group('field semantics', () {
    testWidgets('text input describes itself with the error, which replaces the hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const NdsTextInput(label: 'Full name', hint: 'As on your NIN slip', errorText: 'Enter your full name')),
      );
      final data = semanticsOf(tester, find.byType(EditableText));
      expect(data.label, 'Full name');
      expect(data.hint, 'Error: Enter your full name');
      expect(data.validationResult, SemanticsValidationResult.invalid);
      expect(find.text('Enter your full name'), findsOneWidget);
      expect(find.text('As on your NIN slip'), findsNothing);
      handle.dispose();
    });

    testWidgets('text input without an error is described by its hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(const NdsTextInput(label: 'Full name', hint: 'As on your NIN slip')));
      final data = semanticsOf(tester, find.byType(EditableText));
      expect(data.hint, 'As on your NIN slip');
      expect(data.validationResult, SemanticsValidationResult.none);
      handle.dispose();
    });

    testWidgets('select carries its hint and error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          NdsSelect<int>(
            label: 'State',
            options: const [NdsOption(value: 1, label: 'Lagos')],
            value: null,
            onChanged: (_) {},
            hint: 'Where you live',
            errorText: 'Select a state',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Select an option')),
        matchesSemantics(
          label: 'State, Select an option',
          hint: 'Error: Select a state',
          validationResult: .invalid,
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasExpandedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('radio group fieldset carries hint and error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          NdsRadioGroup<int>(
            legend: 'Contact',
            hint: 'Pick one',
            errorText: 'Choose how to contact you',
            options: const [NdsRadioOption(value: 1, label: 'Email')],
            value: null,
            onChanged: (_) {},
          ),
        ),
      );
      final group = tester.getSemantics(find.byType(NdsChoiceGroup)).getSemanticsData();
      expect(group.label, startsWith('Contact'));
      expect(group.hint, 'Error: Choose how to contact you');
      expect(group.validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });
  });

  group('radio keyboard', () {
    Widget radios(ValueNotifier<int?> value) => host(
      Column(
        children: [
          const NdsTextInput(label: 'Before'),
          ValueListenableBuilder<int?>(
            valueListenable: value,
            builder: (context, v, _) => NdsRadioGroup<int>(
              legend: 'Colour',
              options: const [
                NdsRadioOption(value: 1, label: 'Red'),
                NdsRadioOption(value: 2, label: 'Green'),
                NdsRadioOption(value: 3, label: 'Blue'),
              ],
              value: v,
              onChanged: (next) => value.value = next,
            ),
          ),
          const NdsTextInput(label: 'After'),
        ],
      ),
    );

    FocusNode? focused() => FocusManager.instance.primaryFocus;
    bool radioFocused(WidgetTester tester, String label) =>
        Focus.of(tester.element(find.text(label))).hasPrimaryFocus ||
        (focused()?.context?.findAncestorWidgetOfExactType<NdsRadio<int>>()?.label == label);

    testWidgets('arrow keys move and select; the group is one Tab stop', (tester) async {
      final value = ValueNotifier<int?>(null);
      await tester.pumpWidget(radios(value));

      await tester.tap(find.byType(EditableText).first);
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(radioFocused(tester, 'Red'), isTrue, reason: 'Tab enters on the first radio when none is chosen');

      await tester.sendKeyEvent(.arrowDown);
      await tester.pump();
      expect(value.value, 2);
      expect(radioFocused(tester, 'Green'), isTrue);

      await tester.sendKeyEvent(.arrowRight);
      await tester.pump();
      expect(value.value, 3);

      await tester.sendKeyEvent(.arrowDown);
      await tester.pump();
      expect(value.value, 1, reason: 'wraps to the first');

      await tester.sendKeyEvent(.arrowUp);
      await tester.pump();
      expect(value.value, 3);

      await tester.sendKeyEvent(.tab);
      await tester.pump();
      expect(focused()?.context?.findAncestorWidgetOfExactType<NdsTextInput>()?.label, 'After');

      await tester.sendKeyDownEvent(.shift);
      await tester.sendKeyEvent(.tab);
      await tester.sendKeyUpEvent(.shift);
      await tester.pump();
      expect(radioFocused(tester, 'Blue'), isTrue, reason: 'Shift+Tab returns to the chosen radio');
    });
  });

  group('date input', () {
    testWidgets('errorParts marks only those boxes', (tester) async {
      await tester.pumpWidget(
        host(const NdsDateInput(legend: 'Date of birth', errorText: 'Year must be 4 numbers', errorParts: {.year})),
      );
      const red = Color(0xFFD32F2F);
      final borders = partBorders(tester);
      expect(borders, hasLength(3));
      expect(borders[0], isNot(red));
      expect(borders[1], isNot(red));
      expect(borders[2], red);
    });

    testWidgets('without errorParts every box is red', (tester) async {
      await tester.pumpWidget(host(const NdsDateInput(legend: 'Date of birth', errorText: 'Enter a real date')));
      expect(partBorders(tester), everyElement(const Color(0xFFD32F2F)));
    });

    testWidgets('only the faulty box is described by the error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const NdsDateInput(
            legend: 'Date of birth',
            hint: 'For example, 27 3 2007',
            errorText: 'Year must be 4 numbers',
            errorParts: {.year},
          ),
        ),
      );
      final boxes = find.byType(EditableText);
      expect(semanticsOf(tester, boxes.at(0)).hint, 'For example, 27 3 2007');
      expect(semanticsOf(tester, boxes.at(0)).validationResult, SemanticsValidationResult.none);
      expect(semanticsOf(tester, boxes.at(2)).hint, 'Error: Year must be 4 numbers');
      expect(semanticsOf(tester, boxes.at(2)).validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });

    testWidgets('birthday autofill and month names', (tester) async {
      NdsDateParts? parts;
      await tester.pumpWidget(host(NdsDateInput(legend: 'Date of birth', onChanged: (p) => parts = p)));
      final boxes = tester.widgetList<EditableText>(find.byType(EditableText)).toList();
      expect(boxes.map((b) => b.autofillHints?.single), [
        AutofillHints.birthdayDay,
        AutofillHints.birthdayMonth,
        AutofillHints.birthdayYear,
      ]);
      await tester.enterText(find.byType(EditableText).at(0), '27');
      await tester.enterText(find.byType(EditableText).at(1), 'March');
      await tester.enterText(find.byType(EditableText).at(2), '2007');
      expect(parts?.date, DateTime(2007, 3, 27));
      expect(const NdsDateParts(day: '1', month: 'feb', year: '2000').date, DateTime(2000, 2));
      expect(const NdsDateParts(day: '1', month: 'Jan', year: '2000').date, DateTime(2000));
      expect(const NdsDateParts(month: 'ju').monthNumber, isNull);
    });
  });

  group('textarea', () {
    testWidgets('counts down, keeps text past the limit and shows it as an error', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(host(NdsTextarea(label: 'Message', maxLength: 5, controller: controller)));
      expect(find.text('You have 5 characters remaining'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'abcd');
      await tester.pump();
      expect(find.text('You have 1 character remaining'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'abcdefgh');
      await tester.pump();
      expect(controller.text, 'abcdefgh', reason: 'no hard truncation');
      expect(find.text('You have 3 characters too many'), findsOneWidget);
      final error = tester.widget<NdsFieldError>(find.byType(NdsFieldError));
      expect(error.liveRegion, isFalse);

      tester.takeAnnouncements();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeAnnouncements().map((a) => a.message), ['You have 3 characters too many']);
    });
  });

  group('combo box', () {
    const lgas = [
      NdsOption(value: 'ikeja', label: 'Ikeja'),
      NdsOption(value: 'ikorodu', label: 'Ikorodu'),
      NdsOption(value: 'epe', label: 'Epe'),
    ];

    testWidgets('announces the match count once typing pauses', (tester) async {
      await tester.pumpWidget(host(NdsComboBox<String>(label: 'LGA', options: lgas, value: null, onChanged: (_) {})));
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'Ik');
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeAnnouncements(), isEmpty);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeAnnouncements().map((a) => (a.message, a.assertiveness)), [
        ('2 matches', Assertiveness.polite),
      ]);

      await tester.enterText(find.byType(EditableText), 'Epe');
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeAnnouncements().single.message, '1 match');

      await tester.enterText(find.byType(EditableText), 'Ikx');
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeAnnouncements().single.message, 'No matches');
    });

    testWidgets('typed text stays on blur; emptyTextBuilder; expanded state', (tester) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      String? value = 'epe';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                NdsComboBox<String>(
                  label: 'LGA',
                  options: lgas,
                  value: value,
                  focusNode: focus,
                  optional: true,
                  emptyTextBuilder: (q) => 'No matches for $q',
                  onChanged: (v) => setState(() => value = v),
                ),
                const NdsTextInput(label: 'Other'),
              ],
            ),
          ),
        ),
      );
      expect(find.textContaining('(optional)', findRichText: true), findsOneWidget);
      await tester.tap(find.byType(EditableText).first);
      await tester.enterText(find.byType(EditableText).first, 'Ikx');
      await tester.pump();
      expect(find.text('No matches for Ikx'), findsOneWidget);
      expect(semanticsOf(tester, find.byType(EditableText).first).flagsCollection.isExpanded, Tristate.isTrue);

      focus.unfocus();
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, 'Ikx');
      expect(value, isNull);

      await tester.tap(find.byType(EditableText).first);
      await tester.enterText(find.byType(EditableText).first, 'ikeja');
      focus.unfocus();
      await tester.pumpAndSettle();
      expect(value, 'ikeja', reason: 'an exact match is chosen');
      expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, 'Ikeja');
      handle.dispose();
    });
  });

  group('select', () {
    testWidgets('typing a letter jumps to the first matching option', (tester) async {
      int? value;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => NdsSelect<int>(
              label: 'State',
              options: const [
                NdsOption(value: 1, label: 'Abia'),
                NdsOption(value: 2, label: 'Lagos'),
                NdsOption(value: 3, label: 'Kano'),
                NdsOption(value: 4, label: 'Kwara'),
              ],
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(.tab);
      await tester.pump();
      await tester.sendKeyEvent(.keyL);
      await tester.pump();
      expect(value, 2, reason: 'closed: chooses, like a native select');

      await tester.pump(const Duration(seconds: 1));
      await tester.sendKeyEvent(.keyK);
      await tester.pump();
      expect(value, 3);
      await tester.sendKeyEvent(.keyK);
      await tester.pump();
      expect(value, 4, reason: 'the same letter again moves to the next match');

      await tester.pump(const Duration(seconds: 1));
      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(.keyA);
      await tester.pump();
      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      expect(value, 1, reason: 'open: highlights, then Enter chooses');
    });
  });

  group('toggle, file upload and search', () {
    testWidgets('toggle label wraps', (tester) async {
      await tester.pumpWidget(
        host(NdsToggle(label: 'Send me email updates about my application ' * 4, value: false, onChanged: (_) {})),
      );
      final text = tester.widget<Text>(find.textContaining('Send me email'));
      expect(text.maxLines, isNull);
      expect(text.overflow, isNull);
    });

    testWidgets('file upload announces the file and refocuses Choose file after Remove', (tester) async {
      var files = <NdsUploadedFile>[];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => NdsFileUpload(
              label: 'Photo',
              files: files,
              onChoose: () => setState(() => files = [const NdsUploadedFile(name: 'passport.jpg')]),
              onRemove: (f) => setState(() => files = []),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose file'));
      await tester.pump();
      expect(tester.takeAnnouncements().map((a) => a.message), ['passport.jpg selected']);
      expect(find.text('Change file'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Remove passport.jpg'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Choose file'), findsOneWidget);
      expect(Focus.of(tester.element(find.text('Choose file'))).hasFocus, isTrue);
    });

    testWidgets('Escape clears the search field', (tester) async {
      final controller = TextEditingController();
      String? changed;
      await tester.pumpWidget(
        host(NdsSearchField(controller: controller, onSubmitted: (_) {}, onChanged: (v) => changed = v)),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'passport');
      await tester.sendKeyEvent(.escape);
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changed, '');
    });
  });
}
