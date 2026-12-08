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
    this.variant = NdsButtonVariant.primary,
    this.size = NdsButtonSize.md,
    this.fullWidth = false,
    this.leadingIcon,
    this.trailingIcon,
    this.focusNode,
    this.autofocus = false,
  })  : icon = null,
        semanticLabel = null;

  /// Icon-only button. [semanticLabel] names it for screen readers.
  const NdsButton.icon({
    super.key,
    required NdsIconData this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.variant = NdsButtonVariant.primary,
    this.size = NdsButtonSize.md,
    this.focusNode,
    this.autofocus = false,
  })  : label = null,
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
    switch (variant) {
      case NdsButtonVariant.primary:
        final fill = s.pressed ? c.primary.pressed : (s.hovered ? c.primary.hover : c.primary.base);
        return (fill: fill, border: s.pressed || s.hovered ? fill : c.primary.border, text: c.primary.text);
      case NdsButtonVariant.secondary:
        final fill = s.pressed ? c.secondary.pressed : (s.hovered ? c.secondary.hover : c.secondary.base);
        return (fill: fill, border: c.secondary.border, text: c.secondary.text);
      case NdsButtonVariant.tertiary:
      case NdsButtonVariant.outline:
        final fill = s.pressed ? c.tertiary.pressed : (s.hovered ? c.tertiary.hover : c.tertiary.base);
        return (fill: fill, border: c.tertiary.border, text: c.tertiary.text);
      case NdsButtonVariant.special:
        final base = c.staticNaijaRed;
        final factor = s.pressed ? 0.85 : (s.hovered ? 0.92 : 1.0);
        final fill = _brightness(base, factor);
        return (fill: fill, border: fill, text: c.textWhite);
    }
  }

  static Color _brightness(Color c, double f) {
    if (f == 1.0) return c;
    return Color.from(alpha: c.a, red: c.r * f, green: c.g * f, blue: c.b * f);
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final height = size == NdsButtonSize.sm ? NdsSpacing.s400 : NdsSpacing.s500;
    final iconOnly = icon != null;
    final padding = iconOnly
        ? EdgeInsets.zero
        : size == NdsButtonSize.sm
            ? const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s050)
            : const EdgeInsets.symmetric(horizontal: NdsSpacing.s200, vertical: NdsSpacing.s100);
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r050));

    final button = NdsPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (context, states) {
        final colors = _colors(theme, states);
        final textStyle = theme.typography.labelMedium.copyWith(color: colors.text);
        Widget content;
        if (iconOnly) {
          content = NdsIcon(icon!, size: NdsIconSize.sm, color: colors.text);
        } else {
          content = Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                NdsIcon(leadingIcon!, size: NdsIconSize.sm, color: colors.text),
                const SizedBox(width: NdsSpacing.s100),
              ],
              Flexible(
                child: Text(label!, style: textStyle, textAlign: TextAlign.center),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: NdsSpacing.s100),
                NdsIcon(trailingIcon!, size: NdsIconSize.sm, color: colors.text),
              ],
            ],
          );
        }
        return NdsFocusRing(
          visible: states.focusVisible,
          borderRadius: radius,
          child: NdsAnimatedBox(
            padding: padding,
            constraints: iconOnly
                ? BoxConstraints.tightFor(width: height, height: height)
                : BoxConstraints(minHeight: height, minWidth: fullWidth ? double.infinity : 0),
            alignment: iconOnly ? Alignment.center : null,
            decoration: BoxDecoration(
              color: colors.fill,
              borderRadius: radius,
              border: Border.all(color: colors.border, width: NdsBorderWidth.thin),
            ),
            child: DefaultTextStyle.merge(style: textStyle, child: content),
          ),
        );
      },
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
