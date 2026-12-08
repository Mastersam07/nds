import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

enum NdsLinkSize {
  /// 12/16.
  sm,

  /// 14/20.
  md,

  /// 16/20.
  lg,
}

/// NDS text link: medium weight, underlined, Naija Green.
///
/// [standalone] adds vertical padding for links that sit on their own line.
/// Set [visited] to show the visited colour.
///
/// Design guidance: https://www.design.gov.ng/components/link/
class NdsLink extends StatelessWidget {
  const NdsLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = NdsLinkSize.md,
    this.standalone = false,
    this.visited = false,
    this.trailingIcon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final NdsLinkSize size;
  final bool standalone;
  final bool visited;
  final NdsIconData? trailingIcon;

  /// Overrides every state colour, for links on coloured fills.
  final Color? color;

  static TextStyle styleFor(NdsThemeData theme, NdsLinkSize size) {
    final t = theme.typography;
    final base = switch (size) {
      NdsLinkSize.sm => t.utilityCaption,
      NdsLinkSize.md => t.bodySmall,
      NdsLinkSize.lg => t.bodyMedium,
    };
    return theme.font(base.copyWith(fontWeight: FontWeight.w500)).copyWith(
      decoration: TextDecoration.underline,
      decorationThickness: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final padding = !standalone
        ? EdgeInsets.zero
        : EdgeInsets.symmetric(vertical: size == NdsLinkSize.sm ? NdsSpacing.s100 : NdsSpacing.s050);
    return NdsPressable(
      onPressed: onPressed,
      isLink: true,
      behavior: HitTestBehavior.translucent,
      builder: (context, s) {
        final fg = color ??
            (s.pressed
                ? c.primary.pressed
                : s.hovered
                    ? c.primary.hover
                    : visited
                        ? c.textMuted
                        : c.textLink);
        final style = styleFor(theme, size).copyWith(color: fg, decorationColor: fg);
        return Padding(
          padding: padding,
          child: NdsFocusRing(
            visible: s.focusVisible,
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, style: style)),
                if (trailingIcon != null) ...[
                  const SizedBox(width: NdsSpacing.s050),
                  NdsIcon(trailingIcon!, size: NdsIconSize.sm, color: fg),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// An inline link inside running text, for use in [Text.rich].
///
/// The caller owns [recognizer] and must dispose it.
TextSpan ndsLinkSpan(
  BuildContext context, {
  required String text,
  required TapGestureRecognizer recognizer,
  NdsLinkSize size = NdsLinkSize.lg,
  Color? color,
}) {
  final theme = NdsTheme.of(context);
  final fg = color ?? theme.colors.textLink;
  return TextSpan(
    text: text,
    recognizer: recognizer,
    mouseCursor: SystemMouseCursors.click,
    style: NdsLink.styleFor(theme, size).copyWith(color: fg, decorationColor: fg),
  );
}
