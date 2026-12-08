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
    final message = Text(text, style: theme.typography.bodySmallEmphasized.copyWith(color: color));
    return Semantics(
      liveRegion: true,
      child: showIcon
          ? Row(
              crossAxisAlignment: .start,
              children: [
                Padding(
                  padding: const .only(top: NdsSpacing.s025),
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
BoxDecoration ndsFieldDecoration(NdsThemeData theme, NdsFieldState state, {double radius = NdsRadius.r050}) {
  final c = theme.colors;
  final (Color stroke, double width) = switch (state) {
    .idle => (c.borderStrong, NdsBorderWidth.thin),
    .hover => (c.borderDark, NdsBorderWidth.thin),
    .active => (c.borderDark, NdsBorderWidth.thick),
    .error => (c.error.surface, NdsBorderWidth.thin),
    .errorActive => (c.error.surface, NdsBorderWidth.thick),
    .disabled => (c.borderSubtle, NdsBorderWidth.thin),
  };
  return BoxDecoration(
    color: state == .disabled ? c.surfaceMuted : c.surfaceCanvas,
    borderRadius: .all(.circular(radius)),
    border: .all(color: stroke, width: width),
  );
}

NdsFieldState ndsResolveFieldState({
  required bool enabled,
  required bool hasError,
  required bool active,
  required bool hovered,
}) => switch ((enabled, hasError, active, hovered)) {
  (false, _, _, _) => .disabled,
  (_, true, true, _) => .errorActive,
  (_, true, false, _) => .error,
  (_, _, true, _) => .active,
  (_, _, _, true) => .hover,
  _ => .idle,
};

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
      if (label case final label?)
        NdsFieldLabel(label: label, required: required, optional: optional, enabled: enabled),
      control,
      if (hint case final hint?) error == null ? NdsFieldHint(hint) : ExcludeSemantics(child: NdsFieldHint(hint)),
      if (error case final error?) NdsFieldError(error),
    ];
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: NdsSpacing.s100), child],
      ],
    );
  }
}

/// Tracks hover for a field box without making it a button.
class NdsHoverRegion extends StatefulWidget {
  const NdsHoverRegion({super.key, required this.builder, this.cursor = .defer});

  final Widget Function(BuildContext context, bool hovered) builder;
  final MouseCursor cursor;

  @override
  State<NdsHoverRegion> createState() => _NdsHoverRegionState();
}

class _NdsHoverRegionState extends State<NdsHoverRegion> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.cursor,
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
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
