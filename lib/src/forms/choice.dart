import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/interaction.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'field.dart';

/// Focus ring used by checkbox, radio and toggle: 2px `border/dark`.
Widget _controlRing(BuildContext context, bool visible, BorderRadius radius, Widget child) =>
    NdsFocusRing(visible: visible, borderRadius: radius, color: NdsTheme.of(context).colors.borderDark, child: child);

Widget _choiceRow({
  required NdsThemeData theme,
  required Widget control,
  required String label,
  required bool enabled,
  TextStyle? labelStyle,
}) {
  final c = theme.colors;
  return Row(
    mainAxisSize: .min,
    crossAxisAlignment: .center,
    children: [
      control,
      const SizedBox(width: NdsSpacing.s100),
      Flexible(
        child: Text(
          label,
          style: (labelStyle ?? theme.typography.bodyMedium).copyWith(color: enabled ? c.textPrimary : c.textDisabled),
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
    const radius = BorderRadius.all(.circular(NdsRadius.r050));
    return NdsPressable(
      onPressed: switch (onChanged) {
        final onChanged? => () => onChanged(!value),
        null => null,
      },
      isButton: false,
      checked: value,
      semanticLabel: label,
      excludeChildSemantics: true,
      behavior: .opaque,
      builder: (context, s) {
        final (border, fill, tick) = switch ((enabled, value)) {
          (false, true) => (c.borderSubtle, c.borderSubtle, c.textDisabled),
          (false, false) => (c.borderSubtle, c.surfaceMuted, c.textDisabled),
          (true, true) => (c.controlSelected, c.controlSelected, c.onControlSelected),
          (true, false) => (hasError ? c.error.surface : c.borderStrong, c.surfaceCanvas, c.textWhite),
        };
        final box = _controlRing(
          context,
          s.focusVisible,
          radius,
          NdsAnimatedBox(
            duration: NdsMotion.fast,
            constraints: const .tightFor(width: NdsIconSize.md, height: NdsIconSize.md),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: .all(color: border),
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
        ..style = .stroke
        ..strokeWidth = NdsBorderWidth.thick
        ..strokeJoin = .miter,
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
    this.focusNode,
  });

  final String label;
  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool hasError;

  /// [NdsRadioGroup] uses this to make the group a single Tab stop.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final selected = value == groupValue;
    const radius = BorderRadius.all(.circular(NdsRadius.r200));
    return NdsPressable(
      onPressed: switch (onChanged) {
        final onChanged? => () => onChanged(value),
        null => null,
      },
      isButton: false,
      focusNode: focusNode,
      checked: selected,
      mutuallyExclusive: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final (border, dot) = switch ((enabled, selected)) {
          (false, _) => (c.borderSubtle, c.textDisabled),
          (true, true) => (c.controlSelected, c.controlSelected),
          (true, false) => (hasError ? c.error.surface : c.borderStrong, c.controlSelected),
        };
        final circle = _controlRing(
          context,
          s.focusVisible,
          radius,
          NdsAnimatedBox(
            duration: NdsMotion.fast,
            constraints: const .tightFor(width: NdsIconSize.md, height: NdsIconSize.md),
            alignment: .center,
            decoration: BoxDecoration(
              color: enabled ? c.surfaceCanvas : c.surfaceMuted,
              shape: .circle,
              border: .all(color: border),
            ),
            child: selected
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: dot, shape: .circle),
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
    this.direction = .vertical,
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
      // The fieldset's aria-describedby: hint, or the error that replaces it.
      hint: switch ((errorText, hint)) {
        (final error?, _) => 'Error: $error',
        (null, final hint) => hint,
      },
      validationResult: errorText == null ? .none : .invalid,
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          if (legend case final legend?)
            Text(legend, style: theme.typography.titleSmall.copyWith(color: theme.colors.textPrimary)),
          if (hint case final hint?) ...[const SizedBox(height: NdsSpacing.s100), NdsFieldHint(hint)],
          if (errorText case final errorText?) ...[
            const SizedBox(height: NdsSpacing.s100),
            NdsFieldError(errorText, showIcon: true),
          ],
          const SizedBox(height: NdsSpacing.s100),
          if (direction == .vertical)
            for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: NdsSpacing.s150), child]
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
/// The group is one Tab stop: Tab lands on the chosen radio, or the first,
/// and arrow keys move to the next or previous radio and choose it.
///
/// Design guidance: https://www.design.gov.ng/components/radio/
class NdsRadioGroup<T> extends StatefulWidget {
  const NdsRadioGroup({
    super.key,
    required this.legend,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    this.errorText,
    this.direction = .vertical,
  });

  final String legend;
  final List<NdsRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? hint;
  final String? errorText;
  final Axis direction;

  @override
  State<NdsRadioGroup<T>> createState() => _NdsRadioGroupState<T>();
}

class _NdsRadioGroupState<T> extends State<NdsRadioGroup<T>> {
  final List<FocusNode> _nodes = [];

  bool _usable(int i) => widget.onChanged != null && widget.options[i].enabled;

  void _syncNodes() {
    final count = widget.options.length;
    while (_nodes.length < count) {
      _nodes.add(FocusNode());
    }
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    final chosen = widget.options.indexWhere((o) => o.value == widget.value);
    final stop = switch (chosen) {
      final i when i >= 0 && _usable(i) => i,
      _ => [
        for (var i = 0; i < count; i++)
          if (_usable(i)) i,
      ].firstOrNull,
    };
    for (final (i, node) in _nodes.indexed) {
      node.skipTraversal = i != stop;
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return .ignored;
    final rtl = Directionality.maybeOf(context) == .rtl;
    final int? step = switch (event.logicalKey) {
      .arrowDown => 1,
      .arrowUp => -1,
      .arrowRight => rtl ? -1 : 1,
      .arrowLeft => rtl ? 1 : -1,
      _ => null,
    };
    final current = _nodes.indexWhere((n) => n.hasFocus);
    if (step == null || current < 0) return .ignored;
    final count = _nodes.length;
    for (var i = 1; i < count; i++) {
      final next = (current + step * i) % count;
      if (!_usable(next)) continue;
      _nodes[next].requestFocus();
      widget.onChanged?.call(widget.options[next].value);
      break;
    }
    return .handled;
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncNodes();
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: NdsChoiceGroup(
        legend: widget.legend,
        hint: widget.hint,
        errorText: widget.errorText,
        direction: widget.direction,
        children: [
          for (final (i, o) in widget.options.indexed)
            NdsRadio<T>(
              label: o.label,
              value: o.value,
              groupValue: widget.value,
              hasError: widget.errorText != null,
              focusNode: _nodes[i],
              onChanged: o.enabled ? widget.onChanged : null,
            ),
        ],
      ),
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
  Widget build(BuildContext context) => NdsChoiceGroup(
    legend: legend,
    hint: hint,
    errorText: errorText,
    children: [
      for (final o in options)
        NdsCheckbox(
          label: o.label,
          value: values.contains(o.value),
          hasError: errorText != null,
          onChanged: switch (onChanged) {
            final onChanged? when o.enabled => (checked) {
              final next = {...values};
              checked ? next.add(o.value) : next.remove(o.value);
              onChanged(next);
            },
            _ => null,
          },
        ),
    ],
  );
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
    const radius = BorderRadius.all(.circular(NdsRadius.r200));
    final duration = ndsDuration(context, const Duration(milliseconds: 150));

    final row = NdsPressable(
      onPressed: switch (onChanged) {
        final onChanged? => () => onChanged(!value),
        null => null,
      },
      isButton: false,
      toggled: value,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final track = switch ((enabled, value)) {
          (false, _) => c.surfaceContainer,
          (_, true) => c.controlSelected,
          _ => c.textMuted,
        };
        return Row(
          children: [
            Expanded(
              // Long labels wrap rather than being cut off.
              child: Text(label, style: t.bodyMedium.copyWith(color: textColor)),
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
                padding: const .all(NdsSpacing.s025),
                decoration: BoxDecoration(color: track, borderRadius: radius),
                child: AnimatedAlign(
                  duration: duration,
                  curve: Curves.easeOut,
                  alignment: value ? .centerEnd : .centerStart,
                  child: Container(
                    width: NdsIconSize.md,
                    height: NdsIconSize.md,
                    decoration: BoxDecoration(color: c.surfaceCanvas, shape: .circle),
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
    return switch (hint) {
      final hint? => Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          row,
          const SizedBox(height: NdsSpacing.s100),
          NdsFieldHint(hint),
        ],
      ),
      null => row,
    };
  }
}
