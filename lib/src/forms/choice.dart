import 'package:flutter/widgets.dart';

import '../foundation/interaction.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'field.dart';

/// Focus ring used by checkbox, radio and toggle: 2px `border/dark`.
Widget _controlRing(BuildContext context, bool visible, BorderRadius radius, Widget child) {
  return NdsFocusRing(
    visible: visible,
    borderRadius: radius,
    color: NdsTheme.of(context).colors.borderDark,
    child: child,
  );
}

Widget _choiceRow({
  required NdsThemeData theme,
  required Widget control,
  required String label,
  required bool enabled,
  TextStyle? labelStyle,
}) {
  final c = theme.colors;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      control,
      const SizedBox(width: NdsSpacing.s100),
      Flexible(
        child: Text(
          label,
          style: (labelStyle ?? theme.typography.bodyMedium)
              .copyWith(color: enabled ? c.textPrimary : c.textDisabled),
        ),
      ),
    ],
  );
}

/// NDS checkbox. The whole label is the tap target.
///
/// Design guidance: https://www.design.gov.ng/components/checkbox/
class NdsCheckbox extends StatelessWidget {
  const NdsCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hasError = false,
    this.labelStyle,
  });

  final String label;
  final bool value;

  /// Null disables the checkbox.
  final ValueChanged<bool>? onChanged;
  final bool hasError;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r050));
    return NdsPressable(
      onPressed: enabled ? () => onChanged!(!value) : null,
      isButton: false,
      checked: value,
      semanticLabel: label,
      excludeChildSemantics: true,
      behavior: HitTestBehavior.opaque,
      builder: (context, s) {
        final Color border;
        final Color fill;
        final Color tick;
        if (!enabled) {
          border = c.borderSubtle;
          fill = value ? c.borderSubtle : c.surfaceMuted;
          tick = c.textDisabled;
        } else if (value) {
          border = c.primary.base;
          fill = c.primary.base;
          tick = c.primary.text;
        } else {
          border = hasError ? c.error.surface : c.borderStrong;
          fill = c.surfaceCanvas;
          tick = c.textWhite;
        }
        final box = _controlRing(
          context,
          s.focusVisible,
          radius,
          NdsAnimatedBox(
            duration: NdsMotion.fast,
            constraints: const BoxConstraints.tightFor(width: NdsIconSize.md, height: NdsIconSize.md),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: Border.all(color: border),
            ),
            child: value ? CustomPaint(painter: _TickPainter(tick)) : const SizedBox.expand(),
          ),
        );
        return _choiceRow(theme: theme, control: box, label: label, enabled: enabled, labelStyle: labelStyle);
      },
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // NDS draws the tick as a 10×5 L with a 2px stroke, rotated −45°.
    final cx = size.width / 2;
    final cy = size.height / 2;
    final path = Path()
      ..moveTo(cx - 4, cy - 0.5)
      ..lineTo(cx - 1.2, cy + 2.3)
      ..lineTo(cx + 4.2, cy - 3.1);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = NdsBorderWidth.thick
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}

/// NDS radio. Use inside [NdsRadioGroup] or manage [groupValue] yourself.
///
/// Design guidance: https://www.design.gov.ng/components/radio/
class NdsRadio<T> extends StatelessWidget {
  const NdsRadio({
    super.key,
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.hasError = false,
  });

  final String label;
  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final selected = value == groupValue;
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r200));
    return NdsPressable(
      onPressed: enabled ? () => onChanged!(value) : null,
      isButton: false,
      checked: selected,
      mutuallyExclusive: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final Color border;
        final Color dot;
        if (!enabled) {
          border = c.borderSubtle;
          dot = c.textDisabled;
        } else if (selected) {
          border = c.primary.base;
          dot = c.primary.base;
        } else {
          border = hasError ? c.error.surface : c.borderStrong;
          dot = c.primary.base;
        }
        final circle = _controlRing(
          context,
          s.focusVisible,
          radius,
          NdsAnimatedBox(
            duration: NdsMotion.fast,
            constraints: const BoxConstraints.tightFor(width: NdsIconSize.md, height: NdsIconSize.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled ? c.surfaceCanvas : c.surfaceMuted,
              shape: BoxShape.circle,
              border: Border.all(color: border),
            ),
            child: selected
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  )
                : const SizedBox.shrink(),
          ),
        );
        return _choiceRow(theme: theme, control: circle, label: label, enabled: enabled);
      },
    );
  }
}

/// A fieldset of choices: legend, hint, error and 12px-spaced options.
class NdsChoiceGroup extends StatelessWidget {
  const NdsChoiceGroup({
    super.key,
    this.legend,
    this.hint,
    this.errorText,
    required this.children,
    this.direction = Axis.vertical,
  });

  final String? legend;
  final String? hint;
  final String? errorText;
  final List<Widget> children;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Semantics(
      container: true,
      label: legend,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (legend != null)
            Text(legend!, style: theme.typography.titleSmall.copyWith(color: theme.colors.textPrimary)),
          if (hint != null) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldHint(hint!),
          ],
          if (errorText != null) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldError(errorText!, showIcon: true),
          ],
          const SizedBox(height: NdsSpacing.s100),
          if (direction == Axis.vertical)
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: NdsSpacing.s150),
              children[i],
            ]
          else
            Wrap(spacing: NdsSpacing.s300, runSpacing: NdsSpacing.s150, children: children),
        ],
      ),
    );
  }
}

class NdsRadioOption<T> {
  const NdsRadioOption({required this.value, required this.label, this.enabled = true});

  final T value;
  final String label;
  final bool enabled;
}

/// Radios that choose exactly one answer from a short list.
///
/// Design guidance: https://www.design.gov.ng/components/radio/
class NdsRadioGroup<T> extends StatelessWidget {
  const NdsRadioGroup({
    super.key,
    required this.legend,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    this.errorText,
    this.direction = Axis.vertical,
  });

  final String legend;
  final List<NdsRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? hint;
  final String? errorText;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    return NdsChoiceGroup(
      legend: legend,
      hint: hint,
      errorText: errorText,
      direction: direction,
      children: [
        for (final o in options)
          NdsRadio<T>(
            label: o.label,
            value: o.value,
            groupValue: value,
            hasError: errorText != null,
            onChanged: o.enabled ? onChanged : null,
          ),
      ],
    );
  }
}

class NdsCheckboxOption<T> {
  const NdsCheckboxOption({required this.value, required this.label, this.enabled = true});

  final T value;
  final String label;
  final bool enabled;
}

/// Checkboxes that pick one or more answers.
///
/// Design guidance: https://www.design.gov.ng/components/checkbox/
class NdsCheckboxGroup<T> extends StatelessWidget {
  const NdsCheckboxGroup({
    super.key,
    required this.legend,
    required this.options,
    required this.values,
    required this.onChanged,
    this.hint,
    this.errorText,
  });

  final String legend;
  final List<NdsCheckboxOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final String? hint;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return NdsChoiceGroup(
      legend: legend,
      hint: hint,
      errorText: errorText,
      children: [
        for (final o in options)
          NdsCheckbox(
            label: o.label,
            value: values.contains(o.value),
            hasError: errorText != null,
            onChanged: onChanged == null || !o.enabled
                ? null
                : (checked) {
                    final next = {...values};
                    checked ? next.add(o.value) : next.remove(o.value);
                    onChanged!(next);
                  },
          ),
      ],
    );
  }
}

/// A setting that applies immediately. Shows "On" or "Off" beside the switch.
///
/// Design guidance: https://www.design.gov.ng/components/toggle/
class NdsToggle extends StatelessWidget {
  const NdsToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.onText = 'On',
    this.offText = 'Off',
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? hint;
  final String onText;
  final String offText;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final enabled = onChanged != null;
    final textColor = enabled ? c.textPrimary : c.textDisabled;
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r200));
    final duration = ndsDuration(context, const Duration(milliseconds: 150));

    final row = NdsPressable(
      onPressed: enabled ? () => onChanged!(!value) : null,
      isButton: false,
      toggled: value,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final track = !enabled
            ? c.surfaceContainer
            : value
                ? c.primary.base
                : c.textMuted;
        return Row(
          children: [
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodyMedium.copyWith(color: textColor)),
            ),
            const SizedBox(width: NdsSpacing.s150),
            _controlRing(
              context,
              s.focusVisible,
              radius,
              AnimatedContainer(
                duration: duration,
                width: NdsSpacing.s500,
                height: NdsSpacing.s300,
                padding: const EdgeInsets.all(NdsSpacing.s025),
                decoration: BoxDecoration(color: track, borderRadius: radius),
                child: AnimatedAlign(
                  duration: duration,
                  curve: Curves.easeOut,
                  alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  child: Container(
                    width: NdsIconSize.md,
                    height: NdsIconSize.md,
                    decoration: BoxDecoration(color: c.surfaceCanvas, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
            const SizedBox(width: NdsSpacing.s100),
            SizedBox(
              width: NdsSpacing.s400,
              child: Text(value ? onText : offText, style: t.bodyMedium.copyWith(color: textColor)),
            ),
          ],
        );
      },
    );
    if (hint == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [row, const SizedBox(height: NdsSpacing.s100), NdsFieldHint(hint!)],
    );
  }
}
