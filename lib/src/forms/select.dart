import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'editable.dart';
import 'field.dart';

class NdsOption<T> {
  const NdsOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// The NDS option list: opens in place under the control, 40px rows, a check
/// and medium weight on the chosen option, scrolls after six and a half rows.
class NdsOptionMenu<T> extends StatefulWidget {
  const NdsOptionMenu({
    super.key,
    required this.options,
    required this.selected,
    required this.highlighted,
    required this.onSelect,
    this.header,
    this.emptyText,
  });

  final List<NdsOption<T>> options;
  final T? selected;
  final int highlighted;
  final ValueChanged<NdsOption<T>> onSelect;
  final String? header;
  final String? emptyText;

  @override
  State<NdsOptionMenu<T>> createState() => _NdsOptionMenuState<T>();
}

class _NdsOptionMenuState<T> extends State<NdsOptionMenu<T>> {
  final ScrollController _scroll = ScrollController();
  static const double _row = NdsSpacing.s500;

  @override
  void didUpdateWidget(NdsOptionMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted != oldWidget.highlighted && widget.highlighted >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(widget.highlighted));
    }
  }

  void _reveal(int index) {
    if (!_scroll.hasClients) return;
    final top = index * _row;
    final viewport = _scroll.position.viewportDimension;
    final offset = _scroll.offset;
    if (top < offset) {
      _scroll.jumpTo(top);
    } else if (top + _row > offset + viewport) {
      _scroll.jumpTo(top + _row - viewport);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final options = widget.options;
    final listHeight = math.min(options.length * _row, 6 * _row + _row / 2);

    return Container(
      margin: const EdgeInsets.only(top: NdsSpacing.s100),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
        border: Border.all(color: c.borderStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.header != null)
            Container(
              height: _row,
              color: c.surfaceMuted,
              padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
              alignment: AlignmentDirectional.centerStart,
              child: Text(widget.header!, style: t.bodyMedium.copyWith(color: c.textPrimary)),
            ),
          if (options.isEmpty && widget.emptyText != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s150),
              child: Semantics(
                liveRegion: true,
                child: Text(widget.emptyText!, style: t.bodyMedium.copyWith(color: c.textSecondary)),
              ),
            ),
          if (options.isNotEmpty)
            SizedBox(
              height: listHeight,
              child: ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.zero,
                itemExtent: _row,
                itemCount: options.length,
                itemBuilder: (context, i) {
                  final o = options[i];
                  final chosen = o.value == widget.selected;
                  final focused = i == widget.highlighted && !chosen;
                  return NdsPressable(
                    onPressed: () => widget.onSelect(o),
                    selected: chosen,
                    semanticLabel: o.label,
                    excludeChildSemantics: true,
                    builder: (context, s) => Container(
                      color: focused || (s.hovered && !chosen) ? c.surfaceContainer : null,
                      padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              o.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (chosen ? t.bodyMediumEmphasized : t.bodyMedium).copyWith(color: c.textPrimary),
                            ),
                          ),
                          const SizedBox(width: NdsSpacing.s150),
                          if (chosen) NdsIcon(NdsIcons.check, color: c.primary.base) else const SizedBox(width: NdsIconSize.md),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Single-choice dropdown for lists such as state, LGA or service category.
///
/// Design guidance: https://www.design.gov.ng/components/select/
class NdsSelect<T> extends StatefulWidget {
  const NdsSelect({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select an option',
    this.hint,
    this.errorText,
    this.required = false,
    this.optional = false,
    this.focusNode,
  });

  final String label;
  final List<NdsOption<T>> options;
  final T? value;

  /// Null disables the select.
  final ValueChanged<T>? onChanged;
  final String placeholder;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool optional;
  final FocusNode? focusNode;

  @override
  State<NdsSelect<T>> createState() => _NdsSelectState<T>();
}

class _NdsSelectState<T> extends State<NdsSelect<T>> {
  bool _open = false;
  int _highlight = -1;
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _enabled => widget.onChanged != null;

  int get _selectedIndex => widget.options.indexWhere((o) => o.value == widget.value);

  void _setOpen(bool open) {
    if (!_enabled && open) return;
    setState(() {
      _open = open;
      _highlight = open ? math.max(_selectedIndex, 0) : -1;
    });
  }

  void _choose(NdsOption<T> option) {
    widget.onChanged?.call(option.value);
    _setOpen(false);
    _focus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final count = widget.options.length;
    if (!_open) {
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.space) {
        _setOpen(true);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.tab) {
      _setOpen(false);
      return key == LogicalKeyboardKey.tab ? KeyEventResult.ignored : KeyEventResult.handled;
    }
    if (count == 0) return KeyEventResult.handled;
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() => _highlight = (_highlight + 1).clamp(0, count - 1).toInt());
    } else if (key == LogicalKeyboardKey.arrowUp) {
      setState(() => _highlight = (_highlight - 1).clamp(0, count - 1).toInt());
    } else if (key == LogicalKeyboardKey.home) {
      setState(() => _highlight = 0);
    } else if (key == LogicalKeyboardKey.end) {
      setState(() => _highlight = count - 1);
    } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (_highlight >= 0) _choose(widget.options[_highlight]);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final selected = _selectedIndex >= 0 ? widget.options[_selectedIndex] : null;
    final hasError = widget.errorText != null;

    final trigger = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      onFocusChange: (f) {
        if (!f && _open) _setOpen(false);
        setState(() {});
      },
      child: NdsPressable(
        onPressed: _enabled ? () => _setOpen(!_open) : null,
        focusNode: _focus,
        expanded: _open,
        semanticLabel: '${widget.label}, ${selected?.label ?? widget.placeholder}',
        excludeChildSemantics: true,
        builder: (context, s) {
          final state = ndsResolveFieldState(
            enabled: _enabled,
            hasError: hasError,
            active: _open || s.focused,
            hovered: s.hovered,
          );
          return Container(
            height: NdsSpacing.s500,
            decoration: ndsFieldDecoration(theme, state),
            padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected?.label ?? widget.placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.bodyMedium.copyWith(
                      color: !_enabled
                          ? c.textDisabled
                          : selected == null
                              ? c.textSecondary
                              : c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: NdsSpacing.s100),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: ndsDuration(context, const Duration(milliseconds: 150)),
                  child: NdsIcon(NdsIcons.caret, color: _enabled ? c.textPrimary : c.textDisabled),
                ),
              ],
            ),
          );
        },
      ),
    );

    return NdsFieldLayout(
      label: widget.label,
      required: widget.required,
      optional: widget.optional,
      enabled: _enabled,
      hint: _open ? null : widget.hint,
      error: widget.errorText,
      control: TapRegion(
        onTapOutside: (_) {
          if (_open) _setOpen(false);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            trigger,
            AnimatedSize(
              duration: ndsDuration(context, NdsMotion.fast),
              alignment: Alignment.topCenter,
              child: _open
                  ? NdsOptionMenu<T>(
                      options: widget.options,
                      selected: widget.value,
                      highlighted: _highlight,
                      header: widget.placeholder,
                      onSelect: _choose,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text field with a filterable list, for long catalogues such as LGAs,
/// countries or ministries. Only listed values are accepted.
///
/// Design guidance: https://www.design.gov.ng/components/combo-box/
class NdsComboBox<T> extends StatefulWidget {
  const NdsComboBox({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.hint,
    this.errorText,
    this.required = false,
    this.emptyText = 'No results found',
    this.filter,
  });

  final String label;
  final List<NdsOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? placeholder;
  final String? hint;
  final String? errorText;
  final bool required;
  final String emptyText;
  final bool Function(NdsOption<T> option, String query)? filter;

  @override
  State<NdsComboBox<T>> createState() => _NdsComboBoxState<T>();
}

class _NdsComboBoxState<T> extends State<NdsComboBox<T>> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _open = false;
  int _highlight = -1;
  String _query = '';

  bool get _enabled => widget.onChanged != null;

  NdsOption<T>? get _selected {
    for (final o in widget.options) {
      if (o.value == widget.value) return o;
    }
    return null;
  }

  List<NdsOption<T>> get _filtered {
    if (_query.isEmpty) return widget.options;
    final q = _query.toLowerCase();
    final f = widget.filter;
    return [
      for (final o in widget.options)
        if (f != null ? f(o, _query) : o.label.toLowerCase().contains(q)) o,
    ];
  }

  @override
  void initState() {
    super.initState();
    _controller.text = _selected?.label ?? '';
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(NdsComboBox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      _controller.text = _selected?.label ?? '';
    }
  }

  void _onFocus() {
    if (!_focus.hasFocus) {
      _controller.text = _selected?.label ?? '';
      setState(() {
        _open = false;
        _query = '';
      });
    } else {
      setState(() {});
    }
  }

  void _choose(NdsOption<T> o) {
    widget.onChanged?.call(o.value);
    _controller.text = o.label;
    _controller.selection = TextSelection.collapsed(offset: o.label.length);
    setState(() {
      _open = false;
      _query = '';
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final items = _filtered;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _open = true;
        _highlight = items.isEmpty ? -1 : (_highlight + 1).clamp(0, items.length - 1).toInt();
      });
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp && _open) {
      setState(() => _highlight = items.isEmpty ? -1 : (_highlight - 1).clamp(0, items.length - 1).toInt());
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter && _open && _highlight >= 0 && _highlight < items.length) {
      _choose(items[_highlight]);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _open) {
      setState(() => _open = false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final hasError = widget.errorText != null;

    final control = NdsHoverRegion(
      builder: (context, hovered) {
        final state = ndsResolveFieldState(
          enabled: _enabled,
          hasError: hasError,
          active: _focus.hasFocus || _open,
          hovered: hovered,
        );
        return Container(
          height: NdsSpacing.s500,
          decoration: ndsFieldDecoration(theme, state),
          padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
          child: Row(
            children: [
              Expanded(
                child: Focus(
                  onKeyEvent: _onKey,
                  skipTraversal: true,
                  canRequestFocus: false,
                  child: NdsEditable(
                    controller: _controller,
                    focusNode: _focus,
                    enabled: _enabled,
                    placeholder: widget.placeholder,
                    semanticLabel: widget.label,
                    onTap: () => setState(() => _open = true),
                    onChanged: (q) => setState(() {
                      _query = q;
                      _open = true;
                      _highlight = -1;
                      if (q.isEmpty) widget.onChanged?.call(null);
                    }),
                  ),
                ),
              ),
              const SizedBox(width: NdsSpacing.s100),
              GestureDetector(
                onTap: _enabled
                    ? () {
                        setState(() => _open = !_open);
                        _focus.requestFocus();
                      }
                    : null,
                child: AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: ndsDuration(context, const Duration(milliseconds: 150)),
                  child: NdsIcon(NdsIcons.caret, color: _enabled ? c.textPrimary : c.textDisabled),
                ),
              ),
            ],
          ),
        );
      },
    );

    return TapRegion(
      onTapOutside: (_) {
        if (_open) setState(() => _open = false);
      },
      child: NdsFieldLayout(
        label: widget.label,
        required: widget.required,
        enabled: _enabled,
        hint: _open ? null : widget.hint,
        error: widget.errorText,
        control: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            control,
            if (_open)
              NdsOptionMenu<T>(
                options: _filtered,
                selected: widget.value,
                highlighted: _highlight,
                emptyText: widget.emptyText,
                onSelect: _choose,
              ),
          ],
        ),
      ),
    );
  }
}
