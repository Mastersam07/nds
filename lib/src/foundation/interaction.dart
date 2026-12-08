import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'tokens.dart';

/// Interaction state of a control, resolved from pointer, keyboard and focus.
@immutable
class NdsStates {
  const NdsStates({
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
    this.focusVisible = false,
    this.disabled = false,
  });

  final bool hovered;
  final bool pressed;

  /// Has primary focus by any means.
  final bool focused;

  /// Focused by keyboard: the NDS focus ring should show.
  final bool focusVisible;
  final bool disabled;
}

/// The NDS focus ring: a 1px canvas gap then a 2px stroke outside the box.
///
/// It is painted outside the child, like CSS `box-shadow` rings, so it never
/// covers content and never shifts layout.
class NdsFocusRing extends StatelessWidget {
  const NdsFocusRing({
    super.key,
    required this.visible,
    this.borderRadius = const BorderRadius.all(Radius.circular(NdsRadius.r050)),
    this.color,
    this.gapColor,
    this.inset = false,
    required this.child,
  });

  final bool visible;
  final BorderRadius borderRadius;

  /// Ring colour. Defaults to `border/focus`.
  final Color? color;

  /// Gap colour. Defaults to `surface/canvas`.
  final Color? gapColor;

  /// Draw inside the box instead, for items in scroll lists and menus.
  final bool inset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!visible) return child;
    final colors = NdsTheme.of(context).colors;
    return CustomPaint(
      foregroundPainter: _FocusRingPainter(
        color: color ?? colors.borderFocus,
        gapColor: gapColor ?? colors.surfaceCanvas,
        radius: borderRadius,
        inset: inset,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({
    required this.color,
    required this.gapColor,
    required this.radius,
    required this.inset,
    required this.textDirection,
  });

  final Color color;
  final Color gapColor;
  final BorderRadius radius;
  final bool inset;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = NdsBorderWidth.thin;
    const ring = NdsBorderWidth.thick;
    final base = radius.resolve(textDirection).toRRect(Offset.zero & size);
    final sign = inset ? -1.0 : 1.0;
    final gapPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = gap
      ..color = gapColor;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ring
      ..color = color;
    canvas.drawRRect(base.inflate(sign * gap / 2), gapPaint);
    canvas.drawRRect(base.inflate(sign * (gap + ring / 2)), ringPaint);
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.color != color || old.gapColor != gapColor || old.radius != radius || old.inset != inset;
}

/// Gesture, keyboard, focus and semantics plumbing shared by every NDS control.
///
/// Builds its visual from [NdsStates]; Enter and Space activate, like a
/// native button.
class NdsPressable extends StatefulWidget {
  const NdsPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.isButton = true,
    this.isLink = false,
    this.selected,
    this.checked,
    this.toggled,
    this.expanded,
    this.mutuallyExclusive = false,
    this.excludeChildSemantics = false,
    this.mouseCursor,
    this.behavior = HitTestBehavior.opaque,
    this.onFocusChange,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget Function(BuildContext context, NdsStates states) builder;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final bool isButton;
  final bool isLink;
  final bool? selected;
  final bool? checked;
  final bool? toggled;
  final bool? expanded;
  final bool mutuallyExclusive;
  final bool excludeChildSemantics;
  final MouseCursor? mouseCursor;
  final HitTestBehavior behavior;
  final ValueChanged<bool>? onFocusChange;

  @override
  State<NdsPressable> createState() => _NdsPressableState();
}

class _NdsPressableState extends State<NdsPressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  bool _focusVisible = false;

  bool get _enabled => widget.onPressed != null;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate()),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _activate()),
  };

  void _activate() {
    if (!_enabled) return;
    widget.onPressed!();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(NdsPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && (_pressed || _hovered)) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final states = NdsStates(
      hovered: _hovered && _enabled,
      pressed: _pressed && _enabled,
      focused: _focused,
      focusVisible: _focusVisible && _enabled,
      disabled: !_enabled,
    );
    Widget result = GestureDetector(
      behavior: widget.behavior,
      onTapDown: _enabled ? (_) => _setPressed(true) : null,
      onTapUp: _enabled ? (_) => _setPressed(false) : null,
      onTapCancel: _enabled ? () => _setPressed(false) : null,
      onTap: _enabled ? _activate : null,
      onLongPress: _enabled ? widget.onLongPress : null,
      excludeFromSemantics: true,
      child: widget.builder(context, states),
    );
    result = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: widget.mouseCursor ??
          (_enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focusVisible = v),
      onFocusChange: (v) {
        setState(() => _focused = v);
        widget.onFocusChange?.call(v);
      },
      child: result,
    );
    return Semantics(
      container: true,
      button: widget.isButton && !widget.isLink,
      link: widget.isLink,
      enabled: _enabled,
      label: widget.semanticLabel,
      selected: widget.selected,
      checked: widget.checked,
      toggled: widget.toggled,
      expanded: widget.expanded,
      inMutuallyExclusiveGroup: widget.mutuallyExclusive ? true : null,
      onTap: _enabled ? _activate : null,
      excludeSemantics: widget.excludeChildSemantics,
      child: result,
    );
  }
}

/// Animates decoration changes; instant under reduced motion.
class NdsAnimatedBox extends StatelessWidget {
  const NdsAnimatedBox({
    super.key,
    required this.decoration,
    this.duration = NdsMotion.normal,
    this.padding,
    this.constraints,
    this.alignment,
    required this.child,
  });

  final BoxDecoration decoration;
  final Duration duration;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final AlignmentGeometry? alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedContainer(
      duration: reduce ? Duration.zero : duration,
      curve: Curves.easeOut,
      decoration: decoration,
      padding: padding,
      constraints: constraints,
      alignment: alignment,
      child: child,
    );
  }
}

Duration ndsDuration(BuildContext context, Duration duration) {
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return reduce ? Duration.zero : duration;
}
