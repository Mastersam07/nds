import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'field.dart';

/// The text-editing core under every NDS field: [EditableText] plus selection
/// gestures, handles and a context menu, with no Material or Cupertino.
class NdsEditable extends StatefulWidget {
  const NdsEditable({
    super.key,
    required this.controller,
    required this.focusNode,
    this.style,
    this.placeholder,
    this.placeholderColor,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = .none,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textAlign = .start,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.semanticLabel,
    this.semanticsExpanded,
    this.semanticsRequired,
    this.scrollPadding = const .all(20),
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle? style;
  final String? placeholder;
  final Color? placeholderColor;
  final bool enabled;
  final bool readOnly;

  /// Marks the field required for screen readers, like `aria-required`.
  final bool? semanticsRequired;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextAlign textAlign;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Whether a list this field controls is open, as a combo box sets it.
  final bool? semanticsExpanded;
  final EdgeInsets scrollPadding;

  @override
  State<NdsEditable> createState() => _NdsEditableState();
}

class _NdsEditableState extends State<NdsEditable> implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey<EditableTextState>();

  late final _GestureBuilder _gestures = _GestureBuilder(this);

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled && !widget.obscureText;

  void _requestKeyboard() {
    if (!widget.enabled) return;
    editableTextKey.currentState?.requestKeyboard();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final style = (widget.style ?? theme.typography.bodyMedium).copyWith(
      color: widget.enabled ? c.textPrimary : c.textDisabled,
    );
    final formatters = [
      ...?widget.inputFormatters,
      if (widget.maxLength case final maxLength?) LengthLimitingTextInputFormatter(maxLength),
    ];

    final editable = EditableText(
      key: editableTextKey,
      controller: widget.controller,
      focusNode: widget.focusNode,
      style: style,
      strutStyle: .fromTextStyle(style, forceStrutHeight: true),
      cursorColor: c.textPrimary,
      backgroundCursorColor: c.textDisabled,
      cursorWidth: 1.5,
      cursorOpacityAnimates: true,
      selectionColor: c.primary.base.withValues(alpha: 0.24),
      selectionControls: widget.enabled ? ndsTextSelectionControls : null,
      contextMenuBuilder: (context, state) => NdsTextContextMenu(editableTextState: state),
      rendererIgnoresPointer: true,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText,
      obscuringCharacter: '•',
      keyboardType: widget.keyboardType ?? (widget.maxLines == 1 ? TextInputType.text : TextInputType.multiline),
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.enabled ? widget.autofillHints : null,
      inputFormatters: formatters,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      textAlign: widget.textAlign,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enableInteractiveSelection: widget.enabled,
      scrollPadding: widget.scrollPadding,
      mouseCursor: .defer,
    );

    Widget field = editable;
    final placeholder = widget.placeholder;
    if (placeholder != null) {
      field = Stack(
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) => value.text.isEmpty
                ? Positioned.fill(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Text(
                          placeholder,
                          maxLines: widget.maxLines,
                          overflow: .ellipsis,
                          textAlign: widget.textAlign,
                          style: style.copyWith(color: widget.placeholderColor ?? c.textSecondary),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          editable,
        ],
      );
    }

    // The hint or error under the field describes it, like aria-describedby.
    final description = NdsFieldDescription.maybeOf(context);
    final hint = [?description?.semanticHint, ?placeholder].join(', ');
    // Its own node, so nearby text (a section heading, a prefix, a swatch)
    // never merges into the field's name, and an explicit enabled state, so
    // the web never reports an editable field as disabled.
    return Semantics(
      container: true,
      enabled: widget.enabled,
      readOnly: widget.readOnly || !widget.enabled ? true : null,
      isRequired: widget.semanticsRequired,
      label: widget.semanticLabel,
      hint: hint.isEmpty ? null : hint,
      validationResult: description?.validationResult ?? .none,
      expanded: widget.semanticsExpanded,
      child: MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.text : SystemMouseCursors.forbidden,
        child: _gestures.buildGestureDetector(
          behavior: .translucent,
          child: IgnorePointer(ignoring: !widget.enabled, child: field),
        ),
      ),
    );
  }
}

class _GestureBuilder extends TextSelectionGestureDetectorBuilder {
  _GestureBuilder(this._state) : super(delegate: _state);

  final _NdsEditableState _state;

  @override
  void onUserTap() => _state._requestKeyboard();
}

const double _handleSize = 20;

/// Teardrop selection handles in the action colour.
class NdsTextSelectionControls extends TextSelectionControls with TextSelectionHandleControls {
  @override
  Size getHandleSize(double textLineHeight) => const Size(_handleSize, _handleSize);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) => switch (type) {
    .left => const Offset(_handleSize, 0),
    .right => .zero,
    .collapsed => const Offset(_handleSize / 2, -4),
  };

  @override
  Widget buildHandle(BuildContext context, TextSelectionHandleType type, double textLineHeight, [VoidCallback? onTap]) {
    final color = NdsTheme.of(context).colors.primary.base;
    final handle = SizedBox.square(
      dimension: _handleSize,
      child: CustomPaint(painter: _HandlePainter(color)),
    );
    final rotated = switch (type) {
      .left => Transform.rotate(angle: math.pi / 2, child: handle),
      .right => handle,
      .collapsed => Transform.rotate(angle: math.pi / 4, child: handle),
    };
    return GestureDetector(onTap: onTap, behavior: .translucent, child: rotated);
  }
}

final NdsTextSelectionControls ndsTextSelectionControls = NdsTextSelectionControls();

class _HandlePainter extends CustomPainter {
  _HandlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(
        .fromRectAndCorners(rect, topRight: .circular(r), bottomLeft: .circular(r), bottomRight: .circular(r)),
      );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HandlePainter old) => old.color != color;
}

/// Compact toolbar for cut, copy, paste and select all.
class NdsTextContextMenu extends StatelessWidget {
  const NdsTextContextMenu({super.key, required this.editableTextState});

  final EditableTextState editableTextState;

  static const Map<ContextMenuButtonType, String> _labels = {
    ContextMenuButtonType.cut: 'Cut',
    ContextMenuButtonType.copy: 'Copy',
    ContextMenuButtonType.paste: 'Paste',
    ContextMenuButtonType.selectAll: 'Select all',
    ContextMenuButtonType.delete: 'Delete',
    ContextMenuButtonType.lookUp: 'Look up',
    ContextMenuButtonType.searchWeb: 'Search web',
    ContextMenuButtonType.share: 'Share',
    ContextMenuButtonType.liveTextInput: 'Scan text',
  };

  @override
  Widget build(BuildContext context) {
    final items = editableTextState.contextMenuButtonItems;
    if (items.isEmpty) return const SizedBox.shrink();
    final anchors = editableTextState.contextMenuAnchors;
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    const gap = NdsSpacing.s100;
    const height = NdsSpacing.s500;
    final top = MediaQuery.paddingOf(context).top;
    final above = anchors.primaryAnchor - const Offset(0, gap);
    final below = (anchors.secondaryAnchor ?? anchors.primaryAnchor) + const Offset(0, gap);

    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: c.secondary.base,
        borderRadius: const .all(.circular(NdsRadius.r100)),
        boxShadow: [
          BoxShadow(color: c.staticBlack.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          for (final item in items)
            GestureDetector(
              behavior: .opaque,
              onTap: item.onPressed,
              child: Container(
                height: height,
                padding: const .symmetric(horizontal: NdsSpacing.s150),
                alignment: .center,
                child: Text(
                  item.label ?? _labels[item.type] ?? '',
                  style: theme.typography.labelMedium.copyWith(color: c.secondary.text),
                ),
              ),
            ),
        ],
      ),
    );

    return Padding(
      padding: .fromLTRB(gap, top + gap, gap, gap),
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: above - Offset(gap, top + gap),
          anchorBelow: below - Offset(gap, top + gap),
          fitsAbove: above.dy - top - gap >= height,
        ),
        child: bar,
      ),
    );
  }
}
