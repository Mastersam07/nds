import 'package:flutter/services.dart';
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
  const NdsInputGroup({
    super.key,
    required this.legend,
    required this.fields,
    this.hint,
    this.direction = Axis.vertical,
  });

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(legend, style: theme.typography.titleSmall.copyWith(color: theme.colors.textPrimary)),
          if (hint != null) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldHint(hint!),
          ],
          const SizedBox(height: NdsSpacing.s200),
          if (direction == Axis.vertical)
            for (var i = 0; i < fields.length; i++) ...[
              if (i > 0) const SizedBox(height: NdsSpacing.s300),
              fields[i],
            ]
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < fields.length; i++) ...[
                  if (i > 0) const SizedBox(width: NdsSpacing.s200),
                  Expanded(child: fields[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

/// A typed date as three boxes: Day, Month, Year.
@immutable
class NdsDateParts {
  const NdsDateParts({this.day = '', this.month = '', this.year = ''});

  final String day;
  final String month;
  final String year;

  /// Null unless all three parts make a real calendar date.
  DateTime? get date {
    final d = int.tryParse(day);
    final m = int.tryParse(month);
    final y = int.tryParse(year);
    if (d == null || m == null || y == null || year.length != 4) return null;
    final value = DateTime(y, m, d);
    if (value.year != y || value.month != m || value.day != d) return null;
    return value;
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
  });

  final String legend;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool enabled;
  final DateTime? initialValue;
  final ValueChanged<NdsDateParts>? onChanged;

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
    final v = widget.initialValue;
    _day = TextEditingController(text: v == null ? '' : '${v.day}');
    _month = TextEditingController(text: v == null ? '' : '${v.month}');
    _year = TextEditingController(text: v == null ? '' : '${v.year}');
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

  Widget _part(String label, TextEditingController controller, double width, int length) {
    return SizedBox(
      width: width,
      child: NdsTextInput(
        label: label,
        controller: controller,
        type: NdsTextInputType.number,
        maxLength: length,
        enabled: widget.enabled,
        hasError: widget.errorText != null,
        textInputAction: TextInputAction.next,
        autofillHints: const [],
        onChanged: (_) => _emit(),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: widget.legend, style: theme.typography.titleSmall.copyWith(color: c.textPrimary)),
            if (widget.required)
              TextSpan(
                text: ' *',
                semanticsLabel: ', required',
                style: theme.typography.titleSmall.copyWith(color: c.error.surface),
              ),
          ])),
          if (widget.hint != null) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldHint(widget.hint!),
          ],
          if (widget.errorText != null) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldError(widget.errorText!),
          ],
          const SizedBox(height: NdsSpacing.s100),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _part('Day', _day, NdsSpacing.s500 + NdsSpacing.s300, 2),
              const SizedBox(width: NdsSpacing.s100),
              _part('Month', _month, NdsSpacing.s500 + NdsSpacing.s300, 2),
              const SizedBox(width: NdsSpacing.s100),
              _part('Year', _year, NdsSpacing.s500 + NdsSpacing.s400, 4),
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
class NdsFileUpload extends StatelessWidget {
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
    this.changeLabel = 'Change',
    this.removeLabel = 'Remove',
    this.emptyText = 'No file chosen',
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

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final enabled = onChoose != null;
    final state = !enabled
        ? NdsFieldState.disabled
        : errorText != null
            ? NdsFieldState.error
            : NdsFieldState.idle;

    Widget smallButton(String text, VoidCallback? onPressed) {
      return NdsPressable(
        onPressed: onPressed,
        builder: (context, s) => NdsFocusRing(
          visible: s.focusVisible,
          child: Container(
            height: NdsSpacing.s400,
            padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
            decoration: BoxDecoration(
              color: !enabled
                  ? c.tertiary.disabled
                  : s.pressed
                      ? c.tertiary.pressed
                      : s.hovered
                          ? c.tertiary.hover
                          : c.tertiary.base,
              borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
              border: Border.all(color: c.borderStrong),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(text, style: t.labelMedium.copyWith(color: enabled ? c.tertiary.text : c.textDisabled)),
            ),
          ),
        ),
      );
    }

    Widget fileRow(NdsUploadedFile f, {required bool showChange}) {
      return Row(
        children: [
          if (showChange) ...[smallButton(changeLabel, onChoose), const SizedBox(width: NdsSpacing.s150)],
          NdsIcon(NdsIcons.file, color: c.textSecondary),
          const SizedBox(width: NdsSpacing.s100),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: t.bodyMediumEmphasized.copyWith(color: c.textPrimary)),
                if (f.details != null) Text(f.details!, style: t.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: NdsSpacing.s150),
            NdsPressable(
              onPressed: enabled ? () => onRemove!(f) : null,
              semanticLabel: '$removeLabel ${f.name}',
              excludeChildSemantics: true,
              builder: (context, s) => NdsFocusRing(
                visible: s.focusVisible,
                child: SizedBox.square(
                  dimension: NdsSpacing.s400,
                  child: Center(child: NdsIcon(NdsIcons.close, size: NdsIconSize.sm, color: c.textPrimary)),
                ),
              ),
            ),
          ],
        ],
      );
    }

    final Widget body;
    if (files.isEmpty) {
      body = Wrap(
        spacing: NdsSpacing.s150,
        runSpacing: NdsSpacing.s100,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          smallButton(chooseLabel, onChoose),
          Text(emptyText, style: t.bodyMedium.copyWith(color: c.textSecondary)),
        ],
      );
    } else if (!multiple) {
      body = fileRow(files.first, showChange: true);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final f in files) ...[fileRow(f, showChange: false), const SizedBox(height: NdsSpacing.s100)],
          Align(alignment: AlignmentDirectional.centerStart, child: smallButton(chooseLabel, onChoose)),
        ],
      );
    }

    return NdsFieldLayout(
      label: label,
      required: required,
      enabled: enabled,
      hint: hint,
      error: errorText,
      control: Container(
        padding: const EdgeInsets.all(NdsSpacing.s150),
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
  const NdsErrorSummary({
    super.key,
    this.title = 'There is a problem',
    required this.errors,
    this.focusNode,
  });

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
                width: double.infinity,
                padding: const EdgeInsets.all(NdsSpacing.s300),
                decoration: BoxDecoration(
                  color: c.surfaceCanvas,
                  borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
                  border: Border.all(color: c.error.surface, width: NdsBorderWidth.thick),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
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
                    for (var i = 0; i < errors.length; i++) ...[
                      if (i > 0) const SizedBox(height: NdsSpacing.s050),
                      NdsPressable(
                        onPressed: errors[i].onTap,
                        isLink: true,
                        behavior: HitTestBehavior.translucent,
                        builder: (context, s) => NdsFocusRing(
                          visible: s.focusVisible,
                          borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
                          child: Text(
                            errors[i].text,
                            style: t.bodySmallEmphasized.copyWith(
                              color: c.error.surface,
                              decoration: TextDecoration.underline,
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
      decoration: BoxDecoration(color: c.error.surface, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: NdsIcon(NdsIcons.exclamation, size: NdsSpacing.s150, color: c.textWhite),
    );
  }
}
