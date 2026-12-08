import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

/// One header that opens and closes a panel of related content.
///
/// Design guidance: https://www.design.gov.ng/components/accordion/
class NdsAccordion extends StatefulWidget {
  const NdsAccordion({
    super.key,
    required this.title,
    this.content,
    this.child,
    this.initiallyOpen = false,
    this.open,
    this.onChanged,
    this.emphasized = false,
  }) : assert(content != null || child != null);

  /// Says what is inside, as a question or a short phrase.
  final String title;

  /// Semi Bold title, as in the FAQ pattern.
  final bool emphasized;

  /// Short text. Link out for long content.
  final String? content;
  final Widget? child;
  final bool initiallyOpen;

  /// Controlled open state. Leave null to let the accordion manage itself.
  final bool? open;
  final ValueChanged<bool>? onChanged;

  @override
  State<NdsAccordion> createState() => _NdsAccordionState();
}

class _NdsAccordionState extends State<NdsAccordion> {
  late bool _open = widget.open ?? widget.initiallyOpen;

  bool get _isOpen => widget.open ?? _open;

  void _toggle() {
    final next = !_isOpen;
    if (widget.open == null) setState(() => _open = next);
    widget.onChanged?.call(next);
  }

  bool _hovered = false;
  bool _focusVisible = false;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final open = _isOpen;
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r050));
    final bg = open
        ? c.surfaceSubtle
        : (_hovered || _focusVisible)
            ? c.surfaceMuted
            : c.surfaceCanvas;

    final header = NdsPressable(
      onPressed: _toggle,
      expanded: open,
      semanticLabel: widget.title,
      excludeChildSemantics: true,
      onFocusChange: (focused) => setState(() {
        _focusVisible = focused && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
      }),
      builder: (context, s) => Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                widget.title,
                style: (widget.emphasized ? t.labelMediumEmphasized : t.labelMedium).copyWith(color: c.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: NdsSpacing.s100),
          SizedBox.square(
            dimension: NdsSpacing.s300,
            child: Center(
              child: NdsIcon(open ? NdsIcons.minusSmall : NdsIcons.plusSmall, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: NdsFocusRing(
        visible: _focusVisible,
        borderRadius: radius,
        child: NdsAnimatedBox(
          constraints: const BoxConstraints(minHeight: NdsSpacing.s600),
          padding: const EdgeInsets.all(NdsSpacing.s150),
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: open ? c.borderDefault : c.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              header,
              AnimatedSize(
                duration: ndsDuration(context, NdsMotion.normal),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: open
                    ? Padding(
                        padding: const EdgeInsets.only(top: NdsSpacing.s100),
                        child: DefaultTextStyle.merge(
                          style: t.bodySmall.copyWith(color: c.textSecondary),
                          child: widget.child ?? Text(widget.content!),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Accordions stacked 8px apart.
///
/// Design guidance: https://www.design.gov.ng/components/accordion/
class NdsAccordionGroup extends StatelessWidget {
  const NdsAccordionGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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

class NdsTab {
  const NdsTab({required this.label, required this.content, this.showHeading = true});

  final String label;
  final Widget content;

  /// Each panel starts with a heading repeating its label.
  final bool showHeading;
}

/// Two to five tabs. The 4px bar, not the colour, shows which tab is open.
///
/// Arrow keys move between tabs and open them as they arrive (automatic
/// activation).
///
/// Design guidance: https://www.design.gov.ng/components/tabs/
class NdsTabs extends StatefulWidget {
  const NdsTabs({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.index,
    this.onChanged,
    this.semanticLabel,
  });

  final List<NdsTab> tabs;
  final int initialIndex;
  final int? index;
  final ValueChanged<int>? onChanged;
  final String? semanticLabel;

  @override
  State<NdsTabs> createState() => _NdsTabsState();
}

class _NdsTabsState extends State<NdsTabs> {
  late int _index = widget.index ?? widget.initialIndex;
  late List<FocusNode> _nodes = _makeNodes();

  int get _current => widget.index ?? _index;

  List<FocusNode> _makeNodes() => [for (final _ in widget.tabs) FocusNode()];

  @override
  void didUpdateWidget(NdsTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      for (final n in _nodes) {
        n.dispose();
      }
      _nodes = _makeNodes();
      _index = _index.clamp(0, widget.tabs.length - 1).toInt();
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _select(int i) {
    if (widget.index == null) setState(() => _index = i);
    widget.onChanged?.call(i);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final n = widget.tabs.length;
    int? next;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) next = (_current + (rtl ? -1 : 1)) % n;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) next = (_current + (rtl ? 1 : -1)) % n;
    if (event.logicalKey == LogicalKeyboardKey.home) next = 0;
    if (event.logicalKey == LogicalKeyboardKey.end) next = n - 1;
    if (next == null) return KeyEventResult.ignored;
    final target = next < 0 ? next + n : next;
    _select(target);
    _nodes[target].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final current = _current;
    final tab = widget.tabs[current];

    final bar = Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderDivider))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Focus(
          onKeyEvent: _onKey,
          canRequestFocus: false,
          skipTraversal: true,
          child: Semantics(
            label: widget.semanticLabel,
            container: true,
            child: Row(
              children: [
                for (var i = 0; i < widget.tabs.length; i++)
                  FocusTraversalOrder(
                    order: NumericFocusOrder(i == current ? 0 : 1),
                    child: NdsPressable(
                      onPressed: () => _select(i),
                      focusNode: _nodes[i],
                      selected: i == current,
                      semanticLabel: '${widget.tabs[i].label}, tab ${i + 1} of ${widget.tabs.length}',
                      excludeChildSemantics: true,
                      builder: (context, s) {
                        final selected = i == current;
                        return NdsFocusRing(
                          visible: s.focusVisible,
                          inset: true,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(NdsRadius.r050)),
                          child: Stack(
                            children: [
                              NdsAnimatedBox(
                                padding: const EdgeInsets.fromLTRB(
                                  NdsSpacing.s200,
                                  NdsSpacing.s150,
                                  NdsSpacing.s200,
                                  NdsSpacing.s150 + NdsSpacing.s050,
                                ),
                                decoration: BoxDecoration(
                                  color: s.hovered ? c.tertiary.hover : c.tertiary.hover.withValues(alpha: 0),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(NdsRadius.r050)),
                                ),
                                child: Text(
                                  widget.tabs[i].label,
                                  style: t.labelMedium.copyWith(color: selected ? c.textPrimary : c.textSecondary),
                                ),
                              ),
                              if (selected)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: NdsSpacing.s050,
                                  child: ColoredBox(color: c.primary.base),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        bar,
        const SizedBox(height: NdsSpacing.s400),
        KeyedSubtree(
          key: ValueKey(current),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tab.showHeading) ...[
                Semantics(header: true, child: Text(tab.label, style: t.titleLarge.copyWith(color: c.textPrimary))),
                const SizedBox(height: NdsSpacing.s200),
              ],
              tab.content,
            ],
          ),
        ),
      ],
    );
  }
}
