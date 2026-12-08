import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

/// Label row: label, then a red asterisk when required or "(optional)".
///
/// Design guidance: https://www.design.gov.ng/components/form-field/
class NdsFieldLabel extends StatelessWidget {
  const NdsFieldLabel({
    super.key,
    required this.label,
    this.required = false,
    this.optional = false,
    this.enabled = true,
    this.optionalText = '(optional)',
  });

  final String label;
  final bool required;
  final bool optional;
  final bool enabled;
  final String optionalText;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: t.bodyMediumEmphasized.copyWith(color: enabled ? c.textSecondary : c.textDisabled),
          ),
          if (required)
            TextSpan(
              text: ' *',
              semanticsLabel: ', required',
              style: t.bodyMediumEmphasized.copyWith(color: c.error.surface),
            ),
          if (optional && !required)
            TextSpan(
              text: ' $optionalText',
              style: t.bodyMedium.copyWith(color: enabled ? c.textSecondary : c.textDisabled),
            ),
        ],
      ),
    );
  }
}

/// Help under a label that most people need: a format, where to find a
/// number, or why we ask.
///
/// Design guidance: https://www.design.gov.ng/components/form-field/
class NdsFieldHint extends StatelessWidget {
  const NdsFieldHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Text(text, style: theme.typography.bodySmall.copyWith(color: theme.colors.textSecondary));
  }
}

/// Error message under a field. Announced as a live region.
///
/// Design guidance: https://www.design.gov.ng/components/form-field/
class NdsFieldError extends StatelessWidget {
  const NdsFieldError(this.text, {super.key, this.showIcon = false});

  final String text;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final color = theme.colors.error.surface;
    final message = Text(
      text,
      style: theme.typography.bodySmallEmphasized.copyWith(color: color),
    );
    return Semantics(
      liveRegion: true,
      child: showIcon
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: NdsSpacing.s025),
                  child: NdsIcon(NdsIcons.error, size: NdsIconSize.sm, color: color),
                ),
                const SizedBox(width: NdsSpacing.s100),
                Expanded(child: message),
              ],
            )
          : message,
    );
  }
}

enum NdsFieldState { idle, hover, active, error, errorActive, disabled }

/// Border and fill for NDS form controls: 1px strong border at rest, 1px dark
/// on hover, 2px dark when active, red for errors, muted when disabled.
BoxDecoration ndsFieldDecoration(
  NdsThemeData theme,
  NdsFieldState state, {
  double radius = NdsRadius.r050,
}) {
  final c = theme.colors;
  final (Color stroke, double width) = switch (state) {
    NdsFieldState.idle => (c.borderStrong, NdsBorderWidth.thin),
    NdsFieldState.hover => (c.borderDark, NdsBorderWidth.thin),
    NdsFieldState.active => (c.borderDark, NdsBorderWidth.thick),
    NdsFieldState.error => (c.error.surface, NdsBorderWidth.thin),
    NdsFieldState.errorActive => (c.error.surface, NdsBorderWidth.thick),
    NdsFieldState.disabled => (c.borderSubtle, NdsBorderWidth.thin),
  };
  return BoxDecoration(
    color: state == NdsFieldState.disabled ? c.surfaceMuted : c.surfaceCanvas,
    borderRadius: BorderRadius.all(Radius.circular(radius)),
    border: Border.all(color: stroke, width: width),
  );
}

NdsFieldState ndsResolveFieldState({
  required bool enabled,
  required bool hasError,
  required bool active,
  required bool hovered,
}) {
  if (!enabled) return NdsFieldState.disabled;
  if (hasError) return active ? NdsFieldState.errorActive : NdsFieldState.error;
  if (active) return NdsFieldState.active;
  if (hovered) return NdsFieldState.hover;
  return NdsFieldState.idle;
}

/// Label, hint, control and error stacked with the NDS 8px rhythm.
///
/// Design guidance: https://www.design.gov.ng/components/form-field/
class NdsFieldLayout extends StatelessWidget {
  const NdsFieldLayout({
    super.key,
    this.label,
    this.required = false,
    this.optional = false,
    this.enabled = true,
    this.hint,
    this.error,
    required this.control,
  });

  final String? label;
  final bool required;
  final bool optional;
  final bool enabled;
  final String? hint;
  final String? error;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (label != null)
        NdsFieldLabel(label: label!, required: required, optional: optional, enabled: enabled),
      control,
      if (hint != null)
        error == null ? NdsFieldHint(hint!) : ExcludeSemantics(child: NdsFieldHint(hint!)),
      if (error != null) NdsFieldError(error!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: NdsSpacing.s100),
          children[i],
        ],
      ],
    );
  }
}

/// Tracks hover for a field box without making it a button.
class NdsHoverRegion extends StatefulWidget {
  const NdsHoverRegion({super.key, required this.builder, this.cursor = MouseCursor.defer});

  final Widget Function(BuildContext context, bool hovered) builder;
  final MouseCursor cursor;

  @override
  State<NdsHoverRegion> createState() => _NdsHoverRegionState();
}

class _NdsHoverRegionState extends State<NdsHoverRegion> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.builder(context, _hovered),
    );
  }
}

/// Owns a [TextEditingController] and [FocusNode] when the caller does not.
mixin NdsTextFieldOwner<T extends StatefulWidget> on State<T> {
  TextEditingController? get externalController;
  FocusNode? get externalFocusNode;
  String? get initialText => null;

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get controller =>
      externalController ?? (_ownController ??= TextEditingController(text: initialText));
  FocusNode get focusNode => externalFocusNode ?? (_ownFocusNode ??= FocusNode());

  bool _hasFocus = false;
  bool get hasFocus => _hasFocus;

  void _onFocus() {
    if (_hasFocus != focusNode.hasFocus) setState(() => _hasFocus = focusNode.hasFocus);
  }

  @override
  void initState() {
    super.initState();
    focusNode.addListener(_onFocus);
  }

  void ownerDidUpdate(FocusNode? oldExternal) {
    final old = oldExternal ?? _ownFocusNode;
    if (old != focusNode) {
      old?.removeListener(_onFocus);
      focusNode.addListener(_onFocus);
      _hasFocus = focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    focusNode.removeListener(_onFocus);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }
}
