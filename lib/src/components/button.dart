import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

enum NdsButtonVariant {
  /// The main action on a screen. One per view.
  primary,

  /// Alternative actions.
  secondary,

  /// Low-emphasis and utility actions.
  tertiary,

  /// Same treatment as tertiary; kept for parity with the NDS spec.
  outline,

  /// Naija Red. Reserved for the ReportGov action.
  special,
}

enum NdsButtonSize {
  /// 32px tall.
  sm,

  /// 40px tall.
  md,
}

/// Disabled when [onPressed] is null.
///
/// Design guidance: https://www.design.gov.ng/components/button/
class NdsButton extends StatelessWidget {
  const NdsButton({
    super.key,
    required String this.label,
    required this.onPressed,
    this.variant = .primary,
    this.size = .md,
    this.fullWidth = false,
    this.leadingIcon,
    this.trailingIcon,
    this.focusNode,
    this.autofocus = false,
  }) : icon = null,
       semanticLabel = null;

  /// Icon-only button. [semanticLabel] names it for screen readers.
  const NdsButton.icon({
    super.key,
    required NdsIconData this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.variant = .primary,
    this.size = .md,
    this.focusNode,
    this.autofocus = false,
  }) : label = null,
       fullWidth = false,
       leadingIcon = null,
       trailingIcon = null;

  final String? label;
  final VoidCallback? onPressed;
  final NdsButtonVariant variant;
  final NdsButtonSize size;
  final bool fullWidth;
  final NdsIconData? leadingIcon;
  final NdsIconData? trailingIcon;
  final NdsIconData? icon;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  ({Color fill, Color border, Color text}) _colors(NdsThemeData theme, NdsStates s) {
    final c = theme.colors;
    if (s.disabled) {
      return (fill: c.primary.disabled, border: c.primary.disabled, text: c.textDisabled);
    }
    final action = switch (variant) {
      .primary => c.primary,
      .secondary => c.secondary,
      .tertiary || .outline => c.tertiary,
      // ReportGov: static Naija Red, darkened on hover and press.
      .special => null,
    };
    if (action == null) {
      final fill = _brightness(c.staticNaijaRed, switch (s) {
        NdsStates(pressed: true) => 0.85,
        NdsStates(hovered: true) => 0.92,
        _ => 1.0,
      });
      return (fill: fill, border: fill, text: c.textWhite);
    }
    final fill = switch (s) {
      NdsStates(pressed: true) => action.pressed,
      NdsStates(hovered: true) => action.hover,
      _ => action.base,
    };
    // Only the primary button's border follows its fill on hover and press.
    final border = variant == .primary && (s.pressed || s.hovered) ? fill : action.border;
    return (fill: fill, border: border, text: action.text);
  }

  static Color _brightness(Color c, double f) {
    if (f == 1.0) return c;
    return .from(alpha: c.a, red: c.r * f, green: c.g * f, blue: c.b * f);
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final height = size == .sm ? NdsSpacing.s400 : NdsSpacing.s500;
    final iconOnly = icon != null;
    final EdgeInsets padding = switch ((iconOnly, size)) {
      (true, _) => .zero,
      (false, .sm) => const .symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s050),
      (false, .md) => const .symmetric(horizontal: NdsSpacing.s200, vertical: NdsSpacing.s100),
    };
    const radius = BorderRadius.all(.circular(NdsRadius.r050));

    final button = NdsPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (context, states) {
        final colors = _colors(theme, states);
        final textStyle = theme.typography.labelMedium.copyWith(color: colors.text);
        final Widget content = switch ((icon, label)) {
          (final icon?, _) => NdsIcon(icon, size: NdsIconSize.sm, color: colors.text),
          (_, final label?) => Row(
            mainAxisSize: fullWidth ? .max : .min,
            mainAxisAlignment: .center,
            children: [
              if (leadingIcon case final leadingIcon?) ...[
                NdsIcon(leadingIcon, size: NdsIconSize.sm, color: colors.text),
                const SizedBox(width: NdsSpacing.s100),
              ],
              Flexible(
                child: Text(label, style: textStyle, textAlign: .center),
              ),
              if (trailingIcon case final trailingIcon?) ...[
                const SizedBox(width: NdsSpacing.s100),
                NdsIcon(trailingIcon, size: NdsIconSize.sm, color: colors.text),
              ],
            ],
          ),
          (null, null) => throw StateError('NdsButton needs a label or an icon.'),
        };
        return NdsFocusRing(
          visible: states.focusVisible,
          borderRadius: radius,
          child: NdsAnimatedBox(
            padding: padding,
            constraints: switch ((iconOnly, fullWidth)) {
              (true, _) => .tightFor(width: height, height: height),
              (false, true) => BoxConstraints(minHeight: height, minWidth: .infinity),
              (false, false) => BoxConstraints(minHeight: height),
            },
            alignment: iconOnly ? .center : null,
            decoration: BoxDecoration(
              color: colors.fill,
              borderRadius: radius,
              border: .all(color: colors.border, width: NdsBorderWidth.thin),
            ),
            child: DefaultTextStyle.merge(style: textStyle, child: content),
          ),
        );
      },
    );
    return fullWidth ? SizedBox(width: .infinity, child: button) : button;
  }
}
