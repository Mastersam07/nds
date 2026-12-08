import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'field.dart';
import 'text_input.dart';

/// Related fields under one question, such as first, middle and last name.
///
/// Design guidance: https://www.design.gov.ng/components/input-group/
class NdsInputGroup extends StatelessWidget {
  const NdsInputGroup({super.key, required this.legend, required this.fields, this.hint, this.direction = .vertical});

  final String legend;
  final String? hint;

  /// Each field carries its own label and error. No asterisk on the legend.
  final List<Widget> fields;

  /// Row puts the fields side by side; names stay stacked on every screen.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Semantics(
      container: true,
      label: legend,
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          Text(legend, style: theme.typography.titleSmall.copyWith(color: theme.colors.textPrimary)),
          if (hint case final hint?) ...[const SizedBox(height: NdsSpacing.s100), NdsFieldHint(hint)],
          const SizedBox(height: NdsSpacing.s200),
          if (direction == .vertical)
            for (final (i, field) in fields.indexed) ...[if (i > 0) const SizedBox(height: NdsSpacing.s300), field]
          else
            Row(
              crossAxisAlignment: .start,
              children: [
                for (final (i, field) in fields.indexed) ...[
                  if (i > 0) const SizedBox(width: NdsSpacing.s200),
                  Expanded(child: field),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

/// One box of an [NdsDateInput].
enum NdsDatePart { day, month, year }

/// A typed date as three boxes: Day, Month, Year.
@immutable
class NdsDateParts {
  const NdsDateParts({this.day = '', this.month = '', this.year = ''});

  final String day;

  /// A number, or a month name or its first three letters, such as "Feb".
  final String month;
  final String year;

  static const List<String> _months = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  /// The month as 1 to 12: "3", "mar" and "March" all give 3.
  int? get monthNumber {
    final text = month.trim().toLowerCase();
    if (int.tryParse(text) case final number?) return number;
    if (text.length < 3) return null;
    final index = _months.indexWhere((name) => name.startsWith(text));
    return index < 0 ? null : index + 1;
  }

  /// Null unless all three parts make a real calendar date.
  DateTime? get date {
    if ((int.tryParse(day), monthNumber, int.tryParse(year)) case (
      final d?,
      final m?,
      final y?,
    ) when year.length == 4) {
      final value = DateTime(y, m, d);
      if (value.year == y && value.month == m && value.day == d) return value;
    }
    return null;
  }

  NdsDateParts copyWith({String? day, String? month, String? year}) =>
      NdsDateParts(day: day ?? this.day, month: month ?? this.month, year: year ?? this.year);
}

/// Memorable date, typed as day, month and year. The legend asks the question
/// and the hint gives an example, such as "For example, 27 3 1990".
///
/// Design guidance: https://www.design.gov.ng/components/date-input/
class NdsDateInput extends StatefulWidget {
  const NdsDateInput({
    super.key,
    required this.legend,
    this.hint,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.initialValue,
    this.onChanged,
    this.errorParts,
    this.autofill = true,
  });

  final String legend;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool enabled;
  final DateTime? initialValue;
  final ValueChanged<NdsDateParts>? onChanged;

  /// The boxes [errorText] is about, such as only the year. Null or empty
  /// marks all three.
  final Set<NdsDatePart>? errorParts;

  /// Offers birthday autofill (bday-day, bday-month, bday-year). Turn off for
  /// dates that are not a date of birth.
  final bool autofill;

  @override
  State<NdsDateInput> createState() => _NdsDateInputState();
}

class _NdsDateInputState extends State<NdsDateInput> {
  late final TextEditingController _day;
  late final TextEditingController _month;
  late final TextEditingController _year;

  @override
  void initState() {
    super.initState();
    final (day, month, year) = switch (widget.initialValue) {
      final v? => ('${v.day}', '${v.month}', '${v.year}'),
      null => ('', '', ''),
    };
    _day = TextEditingController(text: day);
    _month = TextEditingController(text: month);
    _year = TextEditingController(text: year);
  }

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged?.call(NdsDateParts(day: _day.text, month: _month.text, year: _year.text));
  }

  bool _inError(NdsDatePart part) => switch ((widget.errorText, widget.errorParts)) {
    (null, _) => false,
    (_, final parts?) when parts.isNotEmpty => parts.contains(part),
    _ => true,
  };

  Widget _part(NdsDatePart part, String label, TextEditingController controller, double width) {
    final error = _inError(part);
    final (type, length, autofill) = switch (part) {
      .day => (NdsTextInputType.number, 2, AutofillHints.birthdayDay),
      // Letters too, so "Feb" or "February" work.
      .month => (NdsTextInputType.text, 9, AutofillHints.birthdayMonth),
      .year => (NdsTextInputType.number, 4, AutofillHints.birthdayYear),
    };
    return SizedBox(
      width: width,
      // Each box is described by the hint, and by the error when it is wrong.
      child: NdsFieldDescription(
        hint: widget.hint,
        error: error ? widget.errorText : null,
        child: NdsTextInput(
          label: label,
          controller: controller,
          type: type,
          maxLength: length,
          enabled: widget.enabled,
          hasError: error,
          textInputAction: .next,
          autofillHints: widget.autofill ? [autofill] : const [],
          onChanged: (_) => _emit(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      label: widget.legend,
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: widget.legend,
                  style: theme.typography.titleSmall.copyWith(color: c.textPrimary),
                ),
                if (widget.required)
                  TextSpan(
                    text: ' *',
                    semanticsLabel: ', required',
                    style: theme.typography.titleSmall.copyWith(color: c.error.surface),
                  ),
              ],
            ),
          ),
          if (widget.hint case final hint?) ...[const SizedBox(height: NdsSpacing.s100), NdsFieldHint(hint)],
          if (widget.errorText case final errorText?) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldError(errorText),
          ],
          const SizedBox(height: NdsSpacing.s100),
          Row(
            crossAxisAlignment: .start,
            children: [
              // Widths from _date-input.scss: 64, 64 and 72.
              _part(.day, 'Day', _day, NdsSpacing.s500 + NdsSpacing.s300),
              const SizedBox(width: NdsSpacing.s100),
              _part(.month, 'Month', _month, NdsSpacing.s500 + NdsSpacing.s300),
              const SizedBox(width: NdsSpacing.s100),
              _part(.year, 'Year', _year, NdsSpacing.s500 + NdsSpacing.s400),
            ],
          ),
        ],
      ),
    );
  }
}

class NdsUploadedFile {
  const NdsUploadedFile({required this.name, this.details});

  final String name;

  /// Type and size, such as "PDF, 1.2 MB".
  final String? details;
}

/// File picker shell. Picking is up to the app (file_selector, image_picker
/// and so on): wire [onChoose] to it and pass the result back in [files].
///
/// Design guidance: https://www.design.gov.ng/components/file-upload/
///
/// After Remove, focus moves to the Choose file button. A newly chosen file
/// is announced politely, such as "passport.jpg selected".
class NdsFileUpload extends StatefulWidget {
  const NdsFileUpload({
    super.key,
    required this.label,
    required this.files,
    required this.onChoose,
    this.onRemove,
    this.hint,
    this.errorText,
    this.required = false,
    this.multiple = false,
    this.chooseLabel = 'Choose file',
    this.changeLabel = 'Change file',
    this.removeLabel = 'Remove',
    this.emptyText = 'No file chosen',
    this.selectedAnnouncement = defaultSelectedAnnouncement,
  });

  final String label;
  final List<NdsUploadedFile> files;
  final VoidCallback? onChoose;
  final ValueChanged<NdsUploadedFile>? onRemove;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool multiple;
  final String chooseLabel;
  final String changeLabel;
  final String removeLabel;
  final String emptyText;

  /// The polite announcement when a file is chosen.
  final String Function(NdsUploadedFile file) selectedAnnouncement;

  static String defaultSelectedAnnouncement(NdsUploadedFile file) => '${file.name} selected';

  @override
  State<NdsFileUpload> createState() => _NdsFileUploadState();
}

class _NdsFileUploadState extends State<NdsFileUpload> {
  /// The Choose file or Change file button; only one shows at a time.
  final FocusNode _chooseFocus = FocusNode();

  @override
  void didUpdateWidget(NdsFileUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = {for (final f in oldWidget.files) f.name};
    for (final f in widget.files) {
      if (!before.contains(f.name)) ndsAnnounce(context, widget.selectedAnnouncement(f));
    }
  }

  void _remove(ValueChanged<NdsUploadedFile> onRemove, NdsUploadedFile file) {
    onRemove(file);
    // The row and its Remove button are gone; keep focus in the field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _chooseFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _chooseFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NdsFileUpload(
      :label,
      :files,
      :onChoose,
      :onRemove,
      :hint,
      :errorText,
      :required,
      :multiple,
      :chooseLabel,
      :changeLabel,
      :removeLabel,
      :emptyText,
    ) = widget;
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final enabled = onChoose != null;
    final NdsFieldState state = switch ((enabled, errorText)) {
      (false, _) => .disabled,
      (_, _?) => .error,
      _ => .idle,
    };

    Widget smallButton(String text, VoidCallback? onPressed) => NdsPressable(
      onPressed: onPressed,
      focusNode: _chooseFocus,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: Container(
          height: NdsSpacing.s400,
          padding: const .symmetric(horizontal: NdsSpacing.s150),
          decoration: BoxDecoration(
            color: switch ((enabled, s)) {
              (false, _) => c.tertiary.disabled,
              (_, NdsStates(pressed: true)) => c.tertiary.pressed,
              (_, NdsStates(hovered: true)) => c.tertiary.hover,
              _ => c.tertiary.base,
            },
            borderRadius: const .all(.circular(NdsRadius.r050)),
            border: .all(color: c.borderStrong),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(text, style: t.labelMedium.copyWith(color: enabled ? c.tertiary.text : c.textDisabled)),
          ),
        ),
      ),
    );

    Widget fileRow(NdsUploadedFile f, {required bool showChange}) => Row(
      children: [
        if (showChange) ...[smallButton(changeLabel, onChoose), const SizedBox(width: NdsSpacing.s150)],
        NdsIcon(NdsIcons.file, color: c.textSecondary),
        const SizedBox(width: NdsSpacing.s100),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(f.name, style: t.bodyMediumEmphasized.copyWith(color: c.textPrimary)),
              if (f.details case final details?) Text(details, style: t.bodySmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        if (onRemove case final onRemove?) ...[
          const SizedBox(width: NdsSpacing.s150),
          NdsPressable(
            onPressed: enabled ? () => _remove(onRemove, f) : null,
            semanticLabel: '$removeLabel ${f.name}',
            excludeChildSemantics: true,
            builder: (context, s) => NdsFocusRing(
              visible: s.focusVisible,
              child: SizedBox.square(
                dimension: NdsSpacing.s400,
                child: Center(
                  child: NdsIcon(NdsIcons.close, size: NdsIconSize.sm, color: c.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ],
    );

    final Widget body = switch ((files, multiple)) {
      ([], _) => Wrap(
        spacing: NdsSpacing.s150,
        runSpacing: NdsSpacing.s100,
        crossAxisAlignment: .center,
        children: [
          smallButton(chooseLabel, onChoose),
          Text(emptyText, style: t.bodyMedium.copyWith(color: c.textSecondary)),
        ],
      ),
      ([final first, ...], false) => fileRow(first, showChange: true),
      _ => Column(
        crossAxisAlignment: .stretch,
        children: [
          for (final f in files) ...[fileRow(f, showChange: false), const SizedBox(height: NdsSpacing.s100)],
          Align(alignment: .centerStart, child: smallButton(chooseLabel, onChoose)),
        ],
      ),
    };

    return NdsFieldLayout(
      label: label,
      required: required,
      enabled: enabled,
      hint: hint,
      error: errorText,
      control: Container(
        padding: const .all(NdsSpacing.s150),
        decoration: ndsFieldDecoration(theme, state, radius: NdsRadius.r100),
        child: body,
      ),
    );
  }
}

class NdsErrorItem {
  const NdsErrorItem({required this.text, this.onTap});

  final String text;

  /// Moves focus to the field with the problem.
  final VoidCallback? onTap;
}

/// Lists every error after a failed submit, each linking to its field.
///
/// Give it a [focusNode] and request focus after submit so screen readers
/// announce it, as NDS requires.
///
/// Design guidance: https://www.design.gov.ng/components/error-summary/
class NdsErrorSummary extends StatelessWidget {
  const NdsErrorSummary({super.key, this.title = 'There is a problem', required this.errors, this.focusNode});

  final String title;
  final List<NdsErrorItem> errors;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return Focus(
      focusNode: focusNode,
      skipTraversal: true,
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasPrimaryFocus;
          return NdsFocusRing(
            visible: focused,
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                width: .infinity,
                padding: const .all(NdsSpacing.s300),
                decoration: BoxDecoration(
                  color: c.surfaceCanvas,
                  borderRadius: const .all(.circular(NdsRadius.r050)),
                  border: .all(color: c.error.surface, width: NdsBorderWidth.thick),
                ),
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Row(
                      children: [
                        NdsErrorDisc(size: NdsIconSize.md),
                        const SizedBox(width: NdsSpacing.s100),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(title, style: t.titleMedium.copyWith(color: c.textPrimary)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: NdsSpacing.s200),
                    for (final (i, error) in errors.indexed) ...[
                      if (i > 0) const SizedBox(height: NdsSpacing.s050),
                      NdsPressable(
                        onPressed: error.onTap,
                        isLink: true,
                        behavior: .translucent,
                        builder: (context, s) => NdsFocusRing(
                          visible: s.focusVisible,
                          borderRadius: const .all(.circular(NdsRadius.r025)),
                          child: Text(
                            error.text,
                            style: t.bodySmallEmphasized.copyWith(
                              color: c.error.surface,
                              decoration: .underline,
                              decorationColor: c.error.surface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Red disc with a white exclamation, used for errors in place of the
/// filled error icon.
class NdsErrorDisc extends StatelessWidget {
  const NdsErrorDisc({super.key, this.size = NdsIconSize.sm});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.error.surface, shape: .circle),
      alignment: .center,
      child: NdsIcon(NdsIcons.exclamation, size: NdsSpacing.s150, color: c.textWhite),
    );
  }
}
