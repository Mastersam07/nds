import 'dart:async';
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
      margin: const .only(top: NdsSpacing.s100),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        borderRadius: const .all(.circular(NdsRadius.r050)),
        border: .all(color: c.borderStrong),
      ),
      clipBehavior: .antiAlias,
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          if (widget.header case final header?)
            Container(
              height: _row,
              color: c.surfaceMuted,
              padding: const .symmetric(horizontal: NdsSpacing.s150),
              alignment: .centerStart,
              child: Text(header, style: t.bodyMedium.copyWith(color: c.textPrimary)),
            ),
          if (widget.emptyText case final emptyText? when options.isEmpty)
            Padding(
              padding: const .symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s150),
              // The combo box announces the match count, so this is not live.
              child: Text(emptyText, style: t.bodyMedium.copyWith(color: c.textSecondary)),
            ),
          if (options.isNotEmpty)
            SizedBox(
              height: listHeight,
              child: ListView.builder(
                controller: _scroll,
                padding: .zero,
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
                      padding: const .symmetric(horizontal: NdsSpacing.s150),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              o.label,
                              maxLines: 1,
                              overflow: .ellipsis,
                              style: (chosen ? t.bodyMediumEmphasized : t.bodyMedium).copyWith(color: c.textPrimary),
                            ),
                          ),
                          const SizedBox(width: NdsSpacing.s150),
                          if (chosen)
                            NdsIcon(NdsIcons.check, color: c.primary.base)
                          else
                            const SizedBox(width: NdsIconSize.md),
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

  static final RegExp _printable = RegExp(r'^[\p{L}\p{N}]$', unicode: true);
  String _typed = '';
  Timer? _typedTimer;

  /// Type-ahead, as a native select does: letters jump to the next option
  /// that starts with them. Highlights when open, chooses when closed.
  bool _typeAhead(String? character) {
    if (character == null || !_printable.hasMatch(character)) return false;
    final options = widget.options;
    if (options.isEmpty) return true;
    _typedTimer?.cancel();
    _typedTimer = Timer(const Duration(milliseconds: 600), () => _typed = '');
    final repeat = _typed.length == 1 && _typed == character.toLowerCase();
    _typed = repeat ? _typed : _typed + character.toLowerCase();
    final current = _open ? _highlight : _selectedIndex;
    // A new or repeated single letter moves past the current option; a longer
    // prefix may match the current option itself.
    final start = _typed.length == 1 ? current + 1 : math.max(current, 0);
    for (var i = 0; i < options.length; i++) {
      final index = (start + i) % options.length;
      final option = options[index];
      if (!option.label.toLowerCase().startsWith(_typed)) continue;
      if (_open) {
        setState(() => _highlight = index);
      } else if (index != _selectedIndex) {
        widget.onChanged?.call(option.value);
      }
      break;
    }
    return true;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return .ignored;
    final key = event.logicalKey;
    final count = widget.options.length;
    if (key != .space && _enabled && _typeAhead(event.character)) return .handled;
    if (!_open) {
      if (key case .arrowDown || .arrowUp || .enter || .space) {
        _setOpen(true);
        return .handled;
      }
      return .ignored;
    }
    switch (key) {
      case .escape || .tab:
        _setOpen(false);
        return key == .tab ? .ignored : .handled;
      case _ when count == 0:
        return .handled;
      case .arrowDown:
        setState(() => _highlight = (_highlight + 1).clamp(0, count - 1).toInt());
      case .arrowUp:
        setState(() => _highlight = (_highlight - 1).clamp(0, count - 1).toInt());
      case .home:
        setState(() => _highlight = 0);
      case .end:
        setState(() => _highlight = count - 1);
      case .enter || .space:
        if (_highlight >= 0) _choose(widget.options[_highlight]);
      case _:
        return .ignored;
    }
    return .handled;
  }

  @override
  void dispose() {
    _typedTimer?.cancel();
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
      child: NdsDescribedControl(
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
              padding: const .symmetric(horizontal: NdsSpacing.s150),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected?.label ?? widget.placeholder,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: theme.typography.bodyMedium.copyWith(
                        color: switch ((_enabled, selected)) {
                          (false, _) => c.textDisabled,
                          (_, null) => c.textSecondary,
                          _ => c.textPrimary,
                        },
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
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            trigger,
            AnimatedSize(
              duration: ndsDuration(context, NdsMotion.fast),
              alignment: .topCenter,
              child: _open
                  ? NdsOptionMenu<T>(
                      options: widget.options,
                      selected: widget.value,
                      highlighted: _highlight,
                      header: widget.placeholder,
                      onSelect: _choose,
                    )
                  : const SizedBox(width: .infinity),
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
    this.optional = false,
    this.focusNode,
    this.emptyText = 'No results found',
    this.emptyTextBuilder,
    this.matchesAnnouncement = defaultMatchesAnnouncement,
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
  final bool optional;
  final FocusNode? focusNode;

  /// Shown when nothing matches. [emptyTextBuilder] wins when set.
  final String emptyText;

  /// Builds the no-match message from the query, such as
  /// `(q) => 'No matches for ‘$q’'`.
  final String Function(String query)? emptyTextBuilder;

  /// What screen readers hear, politely, once the list stops filtering.
  final String Function(int count, String query) matchesAnnouncement;
  final bool Function(NdsOption<T> option, String query)? filter;

  /// "No matches", "1 match" or "3 matches".
  static String defaultMatchesAnnouncement(int count, String query) => switch (count) {
    0 => 'No matches',
    1 => '1 match',
    _ => '$count matches',
  };

  @override
  State<NdsComboBox<T>> createState() => _NdsComboBoxState<T>();
}

class _NdsComboBoxState<T> extends State<NdsComboBox<T>> {
  final TextEditingController _controller = TextEditingController();
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  Timer? _announceTimer;
  bool _open = false;
  int _highlight = -1;
  String _query = '';

  bool get _enabled => widget.onChanged != null;

  NdsOption<T>? get _selected => widget.options.where((o) => o.value == widget.value).firstOrNull;

  List<NdsOption<T>> get _filtered {
    if (_query.isEmpty) return widget.options;
    final q = _query.toLowerCase();
    final bool Function(NdsOption<T> option) matches = switch (widget.filter) {
      final filter? => (o) => filter(o, _query),
      null => (o) => o.label.toLowerCase().contains(q),
    };
    return [
      for (final o in widget.options)
        if (matches(o)) o,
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
    final oldFocus = oldWidget.focusNode ?? _ownFocus;
    if (oldFocus != _focus) {
      oldFocus?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      final oldLabel = oldWidget.options.where((o) => o.value == oldWidget.value).firstOrNull?.label ?? '';
      // A value cleared because the typed text matched nothing keeps that text.
      if (widget.value != null || _controller.text == oldLabel) _controller.text = _selected?.label ?? '';
    }
  }

  void _onFocus() {
    if (_focus.hasFocus) return setState(() {});
    // Text people typed stays on blur, as in the NDS "error with value
    // retained" example. An exact label match is chosen; anything else
    // clears the value, since only listed values are accepted.
    final text = _controller.text.trim();
    final selected = _selected;
    if (_query.isNotEmpty) {
      final exact = widget.options.where((o) => o.label.toLowerCase() == text.toLowerCase()).firstOrNull;
      if (exact != null) {
        if (exact.value != widget.value) widget.onChanged?.call(exact.value);
        _controller.text = exact.label;
      } else if (selected != null && text != selected.label) {
        widget.onChanged?.call(null);
      }
    } else {
      _controller.text = selected?.label ?? '';
    }
    _announceTimer?.cancel();
    setState(() {
      _open = false;
      _query = '';
    });
  }

  void _filterChanged(String q) {
    setState(() {
      _query = q;
      _open = true;
      _highlight = -1;
      if (q.isEmpty) widget.onChanged?.call(null);
    });
    // Polite, and only once typing pauses.
    _announceTimer?.cancel();
    _announceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && _focus.hasFocus) ndsAnnounce(context, widget.matchesAnnouncement(_filtered.length, _query));
    });
  }

  void _choose(NdsOption<T> o) {
    widget.onChanged?.call(o.value);
    _controller.text = o.label;
    _controller.selection = .collapsed(offset: o.label.length);
    setState(() {
      _open = false;
      _query = '';
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return .ignored;
    final items = _filtered;
    switch (event.logicalKey) {
      case .arrowDown:
        setState(() {
          _open = true;
          _highlight = items.isEmpty ? -1 : (_highlight + 1).clamp(0, items.length - 1).toInt();
        });
      case .arrowUp when _open:
        setState(() => _highlight = items.isEmpty ? -1 : (_highlight - 1).clamp(0, items.length - 1).toInt());
      case .enter when _open && _highlight >= 0 && _highlight < items.length:
        _choose(items[_highlight]);
      case .escape when _open:
        setState(() => _open = false);
      case _:
        return .ignored;
    }
    return .handled;
  }

  @override
  void dispose() {
    _announceTimer?.cancel();
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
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
          padding: const .symmetric(horizontal: NdsSpacing.s150),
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
                    semanticLabel: widget.optional ? '${widget.label} (optional)' : widget.label,
                    semanticsRequired: widget.required ? true : null,
                    semanticsExpanded: _open,
                    onTap: () => setState(() => _open = true),
                    onChanged: _filterChanged,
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
        labelInControl: true,
        label: widget.label,
        required: widget.required,
        optional: widget.optional,
        enabled: _enabled,
        hint: _open ? null : widget.hint,
        error: widget.errorText,
        control: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            control,
            if (_open)
              NdsOptionMenu<T>(
                options: _filtered,
                selected: widget.value,
                highlighted: _highlight,
                emptyText: widget.emptyTextBuilder?.call(_query) ?? widget.emptyText,
                onSelect: _choose,
              ),
          ],
        ),
      ),
    );
  }
}
