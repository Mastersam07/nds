import 'package:flutter/semantics.dart';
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
  const NdsFieldError(this.text, {super.key, this.showIcon = false, this.liveRegion = true});

  final String text;
  final bool showIcon;

  /// False for messages that change as people type, such as a character
  /// count, so a screen reader does not read every keystroke.
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final color = theme.colors.error.surface;
    final message = Text(text, style: theme.typography.bodySmallEmphasized.copyWith(color: color));
    return Semantics(
      liveRegion: liveRegion,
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
    this.invalid = false,
    this.announceError = true,
    this.labelInControl = false,
    required this.control,
  });

  final String? label;
  final bool required;
  final bool optional;
  final bool enabled;
  final String? hint;

  /// Shown in place of [hint], as the NDS templates do.
  final String? error;

  /// Marks the control invalid without a message of its own, for parts of a
  /// group that shares one error message.
  final bool invalid;

  /// False when [error] changes as people type, so it is not a live region.
  final bool announceError;

  /// The control already announces the label (and whether it is required or
  /// optional), like an HTML `<label for>`. The visible label is then hidden
  /// from screen readers so it is not read twice.
  final bool labelInControl;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final outer = NdsFieldDescription.maybeOf(context);
    final children = <Widget?>[
      if (label case final label?)
        ExcludeSemantics(
          excluding: labelInControl,
          child: NdsFieldLabel(label: label, required: required, optional: optional, enabled: enabled),
        ),
      NdsFieldDescription(
        hint: hint ?? outer?.hint,
        error: error ?? outer?.error,
        invalid: invalid || (outer?.invalid ?? false),
        child: control,
      ),
      switch ((hint, error)) {
        (_, final error?) => NdsFieldError(error, liveRegion: announceError),
        (final hint?, null) => NdsFieldHint(hint),
        _ => null,
      },
    ].nonNulls.toList();
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: NdsSpacing.s100), child],
      ],
    );
  }
}

/// The hint and error that describe the control below it, like
/// `aria-describedby` and `aria-invalid`. [NdsFieldLayout] provides it and
/// [NdsEditable] and the select controls read it into their semantics.
class NdsFieldDescription extends InheritedWidget {
  const NdsFieldDescription({super.key, this.hint, this.error, this.invalid = false, required super.child});

  final String? hint;
  final String? error;

  /// Invalid without a message, when the message belongs to the group.
  final bool invalid;

  bool get hasError => invalid || error != null;

  /// The error, prefixed so screen readers that ignore [validationResult]
  /// still say it is an error, or else the hint.
  String? get semanticHint => switch ((error, hint)) {
    (final error?, _) => 'Error: $error',
    (null, final hint?) => hint,
    _ => null,
  };

  SemanticsValidationResult get validationResult => hasError ? .invalid : .none;

  static NdsFieldDescription? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NdsFieldDescription>();

  @override
  bool updateShouldNotify(NdsFieldDescription old) => old.hint != hint || old.error != error || old.invalid != invalid;
}

/// Gives the [NdsPressable] below it the hint and error of the enclosing
/// [NdsFieldDescription], merged into its own semantics node.
class NdsDescribedControl extends StatelessWidget {
  const NdsDescribedControl({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => switch (NdsFieldDescription.maybeOf(context)) {
    final d? when d.hasError || d.hint != null => MergeSemantics(
      child: Semantics(hint: d.semanticHint, validationResult: d.validationResult, child: child),
    ),
    _ => child,
  };
}

/// Says [message] politely through the platform screen reader.
void ndsAnnounce(BuildContext context, String message) {
  SemanticsService.sendAnnouncement(View.of(context), message, Directionality.maybeOf(context) ?? .ltr);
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
