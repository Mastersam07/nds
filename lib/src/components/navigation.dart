import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

class NdsCrumb {
  const NdsCrumb({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

enum NdsBreadcrumbMobile {
  /// One "‹ Parent" link on small screens.
  parent,

  /// The full trail on every screen.
  trail,
}

/// Shows where a screen sits, so people can go back up a level.
///
/// Trails longer than four steps collapse to Home › … › Current; the ellipsis
/// expands them.
///
/// Design guidance: https://www.design.gov.ng/components/breadcrumb/
class NdsBreadcrumb extends StatefulWidget {
  const NdsBreadcrumb({
    super.key,
    required this.items,
    required this.current,
    this.mobile = .parent,
    this.collapse = true,
    this.semanticLabel = 'Breadcrumb',
    this.expandLabel = 'Show all breadcrumb levels',
  });

  /// From Home to the parent, in order.
  final List<NdsCrumb> items;
  final String current;
  final NdsBreadcrumbMobile mobile;
  final bool collapse;
  final String semanticLabel;
  final String expandLabel;

  @override
  State<NdsBreadcrumb> createState() => _NdsBreadcrumbState();
}

class _NdsBreadcrumbState extends State<NdsBreadcrumb> {
  bool _expanded = false;

  /// The first crumb the ellipsis reveals, focused after expanding.
  final _revealed = FocusNode();

  @override
  void dispose() {
    _revealed.dispose();
    super.dispose();
  }

  void _expand() {
    setState(() => _expanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _revealed.requestFocus();
    });
  }

  Widget _caret(Color color, double size, double turns) => RotatedBox(
    quarterTurns: (turns * 4).round(),
    child: NdsIcon(NdsIcons.caret, size: size, color: color),
  );

  Widget _link(NdsThemeData theme, NdsCrumb crumb, TextStyle style, {FocusNode? focusNode}) {
    final c = theme.colors;
    return NdsPressable(
      onPressed: crumb.onPressed,
      focusNode: focusNode,
      isLink: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: Text(
          crumb.label,
          style: style.copyWith(
            color: s.hovered ? c.textPrimary : style.color,
            decoration: s.hovered ? .underline : .none,
            decorationColor: c.textPrimary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final items = widget.items;

    if (theme.layout.isMobile && widget.mobile == .parent && items.isNotEmpty) {
      final parent = items.last;
      return Semantics(
        container: true,
        label: widget.semanticLabel,
        child: NdsPressable(
          onPressed: parent.onPressed,
          isLink: true,
          semanticLabel: 'Back to ${parent.label}',
          excludeChildSemantics: true,
          builder: (context, s) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: NdsSpacing.s600),
            child: Row(
              mainAxisSize: .min,
              children: [
                NdsFocusRing(
                  visible: s.focusVisible,
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      _caret(c.textPrimary, NdsIconSize.sm, 0.25),
                      const SizedBox(width: NdsSpacing.s050),
                      Text(
                        parent.label,
                        style: t.labelSmall.copyWith(color: c.textPrimary, decoration: s.hovered ? .underline : null),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final linkStyle = t.utilityCaption.copyWith(color: c.textSecondary);
    final collapsed = widget.collapse && !_expanded && items.length > 3;
    final crumbs = <Widget>[
      for (final (i, item) in (collapsed ? [items.first] : items).indexed)
        _link(theme, item, linkStyle, focusNode: i == 1 ? _revealed : null),
      if (collapsed)
        NdsPressable(
          onPressed: _expand,
          semanticLabel: widget.expandLabel,
          excludeChildSemantics: true,
          builder: (context, s) => NdsFocusRing(
            visible: s.focusVisible,
            child: Padding(
              padding: const .symmetric(horizontal: NdsSpacing.s050),
              child: Text('…', style: t.labelSmall.copyWith(color: s.hovered ? c.textPrimary : c.textSecondary)),
            ),
          ),
        ),
      Semantics(
        label: '${widget.current}, current page',
        excludeSemantics: true,
        child: Text(widget.current, style: t.labelSmall.copyWith(color: c.textPrimary)),
      ),
    ];

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Wrap(
        crossAxisAlignment: .center,
        spacing: NdsSpacing.s100,
        runSpacing: 0,
        children: [
          for (final (i, crumb) in crumbs.indexed)
            Padding(
              padding: const .symmetric(vertical: NdsSpacing.s050),
              child: Row(
                mainAxisSize: .min,
                children: [
                  crumb,
                  if (i < crumbs.length - 1) ...[
                    const SizedBox(width: NdsSpacing.s100),
                    _caret(c.textSecondary, NdsSpacing.s150, 0.75),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum NdsPaginationType {
  /// Page numbers between Previous and Next.
  numbered,

  /// "Page 7 of 20" between Previous and Next.
  prevNext,
}

/// Moves through a long list split into pages. Hide it when there is one page.
///
/// Design guidance: https://www.design.gov.ng/components/pagination/
class NdsPagination extends StatelessWidget {
  const NdsPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.type = .numbered,
    this.previousLabel = 'Previous',
    this.nextLabel = 'Next',
    this.semanticLabel = 'Pagination',
  }) : assert(currentPage >= 1 && currentPage <= totalPages);

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final NdsPaginationType type;
  final String previousLabel;
  final String nextLabel;
  final String semanticLabel;

  /// Pages to show, with null for an ellipsis.
  ///
  /// With [siblings] of 1 or more and seven pages or fewer, every page shows.
  /// Otherwise the first and last pages and [siblings] pages either side of
  /// [current] show. An ellipsis only stands for two or more pages; a gap of
  /// one shows that page instead.
  static List<int?> pageWindow(int current, int total, {int siblings = 1}) {
    if (siblings > 0 && total <= 7) return [for (var i = 1; i <= total; i++) i];
    final shown = {1, total, for (var i = current - siblings; i <= current + siblings; i++) i}
      ..removeWhere((page) => page < 1 || page > total);
    final pages = shown.toList()..sort();
    return [
      for (final (i, page) in pages.indexed) ...[
        if (i > 0 && page - pages[i - 1] == 2) page - 1,
        if (i > 0 && page - pages[i - 1] > 2) null,
        page,
      ],
    ];
  }

  Widget _cell(
    NdsThemeData theme, {
    required Widget child,
    required VoidCallback? onPressed,
    required String semantic,
    bool current = false,
  }) {
    final c = theme.colors;
    final size = theme.layout.isMobile ? NdsSpacing.s500 + NdsSpacing.s050 : NdsSpacing.s500;
    return NdsPressable(
      onPressed: current ? null : onPressed,
      isLink: true,
      selected: current,
      semanticLabel: semantic,
      excludeChildSemantics: true,
      mouseCursor: current ? SystemMouseCursors.basic : null,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: NdsAnimatedBox(
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          padding: const .symmetric(horizontal: NdsSpacing.s150),
          decoration: BoxDecoration(
            color: switch ((current, s.hovered)) {
              (true, _) => c.primary.subtle,
              (false, true) => c.tertiary.hover,
              (false, false) => c.tertiary.hover.withValues(alpha: 0),
            },
            borderRadius: const .all(.circular(NdsRadius.r050)),
          ),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final wide = theme.layout.isWide;
    final hasPrev = currentPage > 1;
    final hasNext = currentPage < totalPages;
    final text = t.bodyMedium.copyWith(color: c.textPrimary);

    Widget arrowCell(bool next) {
      final (enabled, label, arrow) = next
          ? (hasNext, nextLabel, NdsIcons.arrowRight)
          : (hasPrev, previousLabel, NdsIcons.arrowLeft);
      final showLabel = wide || type == .prevNext;
      final icon = NdsIcon(arrow, color: c.textPrimary);
      // A hidden arrow keeps its space but is out of focus, semantics and
      // reach: NDS leaves Previous out on page 1 and Next on the last page.
      return Opacity(
        opacity: enabled ? 1 : 0,
        child: IgnorePointer(
          ignoring: !enabled,
          child: ExcludeFocus(
            excluding: !enabled,
            child: ExcludeSemantics(
              excluding: !enabled,
              child: _cell(
                theme,
                onPressed: enabled ? () => onPageChanged(next ? currentPage + 1 : currentPage - 1) : null,
                semantic: '$label page',
                child: Row(
                  mainAxisSize: .min,
                  children: next
                      ? [
                          if (showLabel) ...[Text(label, style: text), const SizedBox(width: NdsSpacing.s100)],
                          icon,
                        ]
                      : [
                          icon,
                          if (showLabel) ...[const SizedBox(width: NdsSpacing.s100), Text(label, style: text)],
                        ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget pageCell(int page) {
      final current = page == currentPage;
      return _cell(
        theme,
        onPressed: () => onPageChanged(page),
        current: current,
        semantic: current ? 'Page $page, current page' : 'Page $page',
        child: Text('$page', style: current ? t.bodyMediumEmphasized.copyWith(color: c.brand900) : text),
      );
    }

    final List<Widget> middle = switch (type) {
      .prevNext => [
        Padding(
          padding: const .symmetric(horizontal: NdsSpacing.s100),
          child: Text('Page $currentPage of $totalPages', style: t.bodySmall.copyWith(color: c.textSecondary)),
        ),
      ],
      .numbered => [
        for (final page in pageWindow(currentPage, totalPages, siblings: wide ? 1 : 0))
          if (page case final page?)
            pageCell(page)
          else
            Padding(
              padding: const .symmetric(horizontal: NdsSpacing.s050),
              child: ExcludeSemantics(
                child: Text('…', style: t.bodyMedium.copyWith(color: c.textSecondary)),
              ),
            ),
      ],
    };

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Wrap(
        crossAxisAlignment: .center,
        spacing: NdsSpacing.s050,
        runSpacing: NdsSpacing.s050,
        children: [arrowCell(false), ...middle, arrowCell(true)],
      ),
    );
  }
}

enum NdsStepperLayout { inline, stacked, vertical, compact }

enum NdsStepState { complete, current, upcoming, error, explainer }

class NdsStep {
  const NdsStep({required this.label, this.description, this.hasError = false});

  final String label;

  /// Stacked and vertical layouts only.
  final String? description;
  final bool hasError;
}

/// Shows how many steps a task has, where someone is and what is left.
///
/// Leave [currentStep] null for an explainer ("How it works"), where every
/// marker is a plain number.
///
/// Design guidance: https://www.design.gov.ng/components/stepper/
class NdsStepper extends StatelessWidget {
  const NdsStepper({
    super.key,
    required this.steps,
    this.currentStep,
    this.layout = .inline,
    this.semanticLabel = 'Progress',
  });

  final List<NdsStep> steps;

  /// Zero-based. Earlier steps show as done.
  final int? currentStep;
  final NdsStepperLayout layout;
  final String semanticLabel;

  NdsStepState _state(int i) => switch (currentStep) {
    _ when steps[i].hasError => .error,
    null => .explainer,
    final cur when i < cur => .complete,
    final cur when i == cur => .current,
    _ => .upcoming,
  };

  String _semantic(int i) {
    final state = switch (_state(i)) {
      .complete => 'completed',
      .current => 'current step',
      .upcoming => 'not started',
      .error => 'has a problem',
      .explainer => '',
    };
    final base = 'Step ${i + 1} of ${steps.length}: ${steps[i].label}';
    return state.isEmpty ? base : '$base, $state';
  }

  Widget _marker(NdsThemeData theme, int i, double size) {
    final c = theme.colors;
    final t = theme.typography;
    final big = size > NdsSpacing.s300;
    final numberStyle = (big ? t.labelMediumEmphasized : t.labelSmallEmphasized);
    final iconSize = big ? 18.0 : 14.0;
    final state = _state(i);
    return switch (state) {
      .complete => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: c.controlSelected, shape: .circle),
        alignment: .center,
        child: NdsIcon(NdsIcons.check, size: iconSize, color: c.onControlSelected),
      ),
      .error => NdsIcon(NdsIcons.error, size: size, color: c.error.surface),
      .explainer => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: c.textPrimary, shape: .circle),
        alignment: .center,
        child: Text('${i + 1}', style: numberStyle.copyWith(color: c.textWhite)),
      ),
      .current || .upcoming => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c.surfaceCanvas,
          shape: .circle,
          border: .all(color: state == .current ? c.controlSelected : c.borderStrong, width: NdsBorderWidth.thick),
        ),
        alignment: .center,
        child: Text(
          '${i + 1}',
          style: numberStyle.copyWith(color: state == .current ? c.textPrimary : c.textSecondary),
        ),
      ),
    };
  }

  TextStyle _labelStyle(NdsThemeData theme, int i, {required bool big}) {
    final c = theme.colors;
    final t = theme.typography;
    final state = _state(i);
    if (big) {
      return t.titleSmall.copyWith(color: layout == .vertical && state == .upcoming ? c.textSecondary : c.textPrimary);
    }
    final emphasized = state == .current || state == .error;
    return (emphasized ? t.labelMediumEmphasized : t.labelMedium).copyWith(
      color: state == .upcoming ? c.textSecondary : c.textPrimary,
    );
  }

  Color _connector(NdsThemeData theme, int i) {
    final c = theme.colors;
    return _state(i) == .complete ? c.controlSelected : c.borderDefault;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final n = steps.length;

    final cur = (currentStep ?? 0).clamp(0, n - 1).toInt();
    final body = switch (layout) {
      .compact => Semantics(
        label: _semantic(cur),
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 343),
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              Text('Step ${cur + 1} of $n', style: t.bodySmall.copyWith(color: c.textSecondary)),
              const SizedBox(height: NdsSpacing.s100),
              Text(steps[cur].label, style: t.titleSmall.copyWith(color: c.textPrimary)),
              const SizedBox(height: NdsSpacing.s100),
              ClipRRect(
                borderRadius: const .all(.circular(NdsRadius.r025)),
                child: SizedBox(
                  height: NdsSpacing.s050,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: c.surfaceMuted)),
                      FractionallySizedBox(
                        widthFactor: (cur + 1) / n,
                        heightFactor: 1,
                        child: ColoredBox(color: c.controlSelected),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      .inline => SingleChildScrollView(
        scrollDirection: .horizontal,
        child: Row(
          children: [
            for (final (i, step) in steps.indexed) ...[
              Semantics(
                label: _semantic(i),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    _marker(theme, i, NdsSpacing.s300),
                    const SizedBox(width: NdsSpacing.s100),
                    Text(step.label, style: _labelStyle(theme, i, big: false)),
                  ],
                ),
              ),
              if (i < n - 1) ...[
                const SizedBox(width: NdsSpacing.s150),
                Container(
                  width: NdsSpacing.s600,
                  height: NdsBorderWidth.thick,
                  color: _state(i) == .error ? c.borderDefault : _connector(theme, i),
                ),
                const SizedBox(width: NdsSpacing.s150),
              ],
            ],
          ],
        ),
      ),
      .stacked => Row(
        crossAxisAlignment: .start,
        children: [
          for (final (i, step) in steps.indexed)
            Expanded(
              child: Semantics(
                label: _semantic(i),
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        _marker(theme, i, NdsSpacing.s400),
                        if (i < n - 1) ...[
                          const SizedBox(width: NdsSpacing.s200),
                          Expanded(
                            child: Container(height: NdsBorderWidth.thick, color: _connector(theme, i)),
                          ),
                          const SizedBox(width: NdsSpacing.s200),
                        ],
                      ],
                    ),
                    const SizedBox(height: NdsSpacing.s200),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: NdsSpacing.s300),
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(step.label, style: _labelStyle(theme, i, big: true)),
                          if (step.description case final description?) ...[
                            const SizedBox(height: NdsSpacing.s100),
                            Text(description, style: t.bodyMedium.copyWith(color: c.textSecondary)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      .vertical => Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          for (final (i, step) in steps.indexed)
            Semantics(
              label: _semantic(i),
              excludeSemantics: true,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    Column(
                      children: [
                        _marker(theme, i, NdsSpacing.s400),
                        if (i < n - 1) ...[
                          const SizedBox(height: NdsSpacing.s050),
                          Expanded(
                            child: Container(width: NdsBorderWidth.thick, color: _connector(theme, i)),
                          ),
                          const SizedBox(height: NdsSpacing.s050),
                        ],
                      ],
                    ),
                    const SizedBox(width: NdsSpacing.s200),
                    Expanded(
                      child: Padding(
                        padding: const .only(top: NdsSpacing.s050, bottom: NdsSpacing.s400),
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(step.label, style: _labelStyle(theme, i, big: true)),
                            if (step.description case final description?) ...[
                              const SizedBox(height: NdsSpacing.s100),
                              Text(description, style: t.bodyMedium.copyWith(color: c.textSecondary)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    };
    return Semantics(container: true, label: semanticLabel, child: body);
  }
}
