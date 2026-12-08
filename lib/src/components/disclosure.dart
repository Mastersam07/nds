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
    const radius = BorderRadius.all(.circular(NdsRadius.r050));
    final bg = switch ((open, _hovered || _focusVisible)) {
      (true, _) => c.surfaceSubtle,
      (false, true) => c.surfaceMuted,
      (false, false) => c.surfaceCanvas,
    };

    // The pressable leaves out its children's semantics, so the heading flag
    // goes on a merged node with the button and its expanded state.
    final header = MergeSemantics(
      child: Semantics(
        header: true,
        child: NdsPressable(
          onPressed: _toggle,
          expanded: open,
          semanticLabel: widget.title,
          excludeChildSemantics: true,
          onFocusChange: (focused) => setState(() {
            _focusVisible = focused && FocusManager.instance.highlightMode == .traditional;
          }),
          builder: (context, s) => Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: (widget.emphasized ? t.labelMediumEmphasized : t.labelMedium).copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: NdsSpacing.s100),
              SizedBox.square(
                dimension: NdsSpacing.s300,
                child: Center(child: NdsIcon(open ? NdsIcons.minusSmall : NdsIcons.plusSmall, color: c.textSecondary)),
              ),
            ],
          ),
        ),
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
          padding: const .all(NdsSpacing.s150),
          alignment: .centerStart,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: .all(color: open ? c.borderDefault : c.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              header,
              AnimatedSize(
                duration: ndsDuration(context, NdsMotion.normal),
                curve: Curves.easeOutCubic,
                alignment: .topCenter,
                child: open
                    ? Padding(
                        padding: const .only(top: NdsSpacing.s100),
                        child: DefaultTextStyle.merge(
                          style: t.bodySmall.copyWith(color: c.textSecondary),
                          child: switch ((widget.child, widget.content)) {
                            (final child?, _) => child,
                            (null, final content?) => Text(content),
                            (null, null) => throw FlutterError('NdsAccordion needs content or a child.'),
                          },
                        ),
                      )
                    : const SizedBox(width: .infinity),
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    mainAxisSize: .min,
    children: [
      for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: NdsSpacing.s100), child],
    ],
  );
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
/// Only the open tab is a Tab stop (roving tab stop): Tab moves on from it to
/// the panel. Left and Right move between tabs and wrap, Home and End go to
/// the first and last, and a tab opens as focus reaches it (automatic
/// activation).
///
/// Design guidance: https://www.design.gov.ng/components/tabs/
class NdsTabs extends StatefulWidget {
  const NdsTabs({super.key, required this.tabs, this.initialIndex = 0, this.index, this.onChanged, this.semanticLabel});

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
    if (event is! KeyDownEvent) return .ignored;
    final n = widget.tabs.length;
    final rtl = Directionality.of(context) == .rtl;
    final next = switch (event.logicalKey) {
      .arrowRight => (_current + (rtl ? -1 : 1)) % n,
      .arrowLeft => (_current + (rtl ? 1 : -1)) % n,
      .home => 0,
      .end => n - 1,
      _ => null,
    };
    if (next == null) return .ignored;
    final target = next < 0 ? next + n : next;
    _select(target);
    _nodes[target].requestFocus();
    return .handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final current = _current;
    final tab = widget.tabs[current];

    final bar = Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderDivider)),
      ),
      child: SingleChildScrollView(
        scrollDirection: .horizontal,
        child: Focus(
          onKeyEvent: _onKey,
          canRequestFocus: false,
          skipTraversal: true,
          child: Semantics(
            label: widget.semanticLabel,
            container: true,
            child: Row(
              children: [
                for (final (i, item) in widget.tabs.indexed)
                  NdsPressable(
                    onPressed: () => _select(i),
                    focusNode: _nodes[i]..skipTraversal = i != current,
                    selected: i == current,
                    semanticLabel: '${item.label}, tab ${i + 1} of ${widget.tabs.length}',
                    excludeChildSemantics: true,
                    builder: (context, s) {
                      final selected = i == current;
                      return NdsFocusRing(
                        visible: s.focusVisible,
                        inset: true,
                        borderRadius: const .vertical(top: .circular(NdsRadius.r050)),
                        child: Stack(
                          children: [
                            NdsAnimatedBox(
                              padding: const .fromLTRB(
                                NdsSpacing.s200,
                                NdsSpacing.s150,
                                NdsSpacing.s200,
                                NdsSpacing.s150 + NdsSpacing.s050,
                              ),
                              decoration: BoxDecoration(
                                color: s.hovered ? c.tertiary.hover : c.tertiary.hover.withValues(alpha: 0),
                                borderRadius: const .vertical(top: .circular(NdsRadius.r050)),
                              ),
                              child: Text(
                                item.label,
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
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        bar,
        const SizedBox(height: NdsSpacing.s400),
        KeyedSubtree(
          key: ValueKey(current),
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              if (tab.showHeading) ...[
                Semantics(
                  header: true,
                  child: Text(tab.label, style: t.titleLarge.copyWith(color: c.textPrimary)),
                ),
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
