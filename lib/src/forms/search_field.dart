import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'editable.dart';
import 'field.dart';

/// Search with a clear button and a submit button joined to the field.
///
/// The submit button turns Naija Green while the field is focused. Search has
/// no error state: an empty search shows a message, not an error.
///
/// Design guidance: https://www.design.gov.ng/components/search-field/
class NdsSearchField extends StatefulWidget {
  const NdsSearchField({
    super.key,
    this.label = 'Search',
    this.showLabel = false,
    this.placeholder = 'Search website',
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    required this.onSubmitted,
    this.submitLabel = 'Search',
    this.clearLabel = 'Clear search',
  });

  final String label;
  final bool showLabel;
  final String placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String> onSubmitted;
  final String submitLabel;
  final String clearLabel;

  @override
  State<NdsSearchField> createState() => _NdsSearchFieldState();
}

class _NdsSearchFieldState extends State<NdsSearchField> with NdsTextFieldOwner<NdsSearchField> {
  @override
  TextEditingController? get externalController => widget.controller;
  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  void didUpdateWidget(NdsSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    ownerDidUpdate(oldWidget.focusNode);
  }

  void _submit() => widget.onSubmitted(controller.text);

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  /// Escape clears the field, as a browser search box does.
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != .escape || controller.text.isEmpty) return .ignored;
    _clear();
    return .handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;

    final control = NdsHoverRegion(
      builder: (context, hovered) {
        final state = ndsResolveFieldState(
          enabled: widget.enabled,
          hasError: false,
          active: hasFocus,
          hovered: hovered,
        );
        final active = hasFocus && widget.enabled;
        final borderWidth = state == .active ? NdsBorderWidth.thick : NdsBorderWidth.thin;
        return Container(
          height: NdsSpacing.s500,
          decoration: ndsFieldDecoration(theme, state),
          clipBehavior: .antiAlias,
          child: Row(
            crossAxisAlignment: .stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const .only(left: NdsSpacing.s150, right: NdsSpacing.s100),
                  child: Align(
                    alignment: .centerStart,
                    child: Focus(
                      canRequestFocus: false,
                      skipTraversal: true,
                      onKeyEvent: _onKey,
                      child: NdsEditable(
                        controller: controller,
                        focusNode: focusNode,
                        enabled: widget.enabled,
                        placeholder: widget.placeholder,
                        placeholderColor: c.textMuted,
                        keyboardType: .text,
                        textInputAction: .search,
                        onChanged: widget.onChanged,
                        onSubmitted: (_) => _submit(),
                        semanticLabel: widget.label,
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.isEmpty || !widget.enabled) return const SizedBox.shrink();
                  return Center(
                    child: Padding(
                      padding: const .only(right: NdsSpacing.s050),
                      child: NdsPressable(
                        onPressed: _clear,
                        semanticLabel: widget.clearLabel,
                        excludeChildSemantics: true,
                        builder: (context, s) => NdsFocusRing(
                          visible: s.focusVisible,
                          child: SizedBox.square(
                            dimension: NdsSpacing.s400,
                            child: Center(
                              child: NdsIcon(
                                NdsIcons.close,
                                size: NdsIconSize.sm,
                                color: s.hovered ? c.textPrimary : c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              NdsPressable(
                onPressed: widget.enabled ? _submit : null,
                semanticLabel: widget.submitLabel,
                excludeChildSemantics: true,
                builder: (context, s) {
                  final (fill, fg, divider) = switch ((widget.enabled, active)) {
                    (false, _) => (c.surfaceMuted, c.textDisabled, c.borderSubtle),
                    (_, true) => (c.primary.base, c.primary.text, c.primary.base),
                    _ => (c.surfaceMuted, c.textPrimary, c.borderStrong),
                  };
                  return NdsFocusRing(
                    visible: s.focusVisible,
                    inset: true,
                    child: Container(
                      width: NdsSpacing.s500 - borderWidth,
                      decoration: BoxDecoration(
                        color: fill,
                        border: Border(
                          left: BorderSide(color: divider, width: NdsBorderWidth.thin),
                        ),
                      ),
                      alignment: .center,
                      child: NdsIcon(NdsIcons.search, size: NdsIconSize.md, color: fg),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    return NdsFieldLayout(label: widget.showLabel ? widget.label : null, enabled: widget.enabled, control: control);
  }
}
