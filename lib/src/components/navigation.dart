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
    this.mobile = NdsBreadcrumbMobile.parent,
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

  Widget _caret(Color color, double size, double turns) {
    return RotatedBox(
      quarterTurns: (turns * 4).round(),
      child: NdsIcon(NdsIcons.caret, size: size, color: color),
    );
  }

  Widget _link(NdsThemeData theme, NdsCrumb crumb, TextStyle style) {
    final c = theme.colors;
    return NdsPressable(
      onPressed: crumb.onPressed,
      isLink: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: Text(
          crumb.label,
          style: style.copyWith(
            color: s.hovered ? c.textPrimary : style.color,
            decoration: s.hovered ? TextDecoration.underline : TextDecoration.none,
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

    if (theme.layout.isMobile && widget.mobile == NdsBreadcrumbMobile.parent && items.isNotEmpty) {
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
              mainAxisSize: MainAxisSize.min,
              children: [
                NdsFocusRing(
                  visible: s.focusVisible,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _caret(c.textPrimary, NdsIconSize.sm, 0.25),
                      const SizedBox(width: NdsSpacing.s050),
                      Text(
                        parent.label,
                        style: t.labelSmall.copyWith(
                          color: c.textPrimary,
                          decoration: s.hovered ? TextDecoration.underline : null,
                        ),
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
    final crumbs = <Widget>[];
    final collapsed = widget.collapse && !_expanded && items.length > 3;
    final visible = collapsed ? [items.first] : items;
    for (final item in visible) {
      crumbs.add(_link(theme, item, linkStyle));
    }
    if (collapsed) {
      crumbs.add(NdsPressable(
        onPressed: () => setState(() => _expanded = true),
        semanticLabel: widget.expandLabel,
        excludeChildSemantics: true,
        builder: (context, s) => NdsFocusRing(
          visible: s.focusVisible,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s050),
            child: Text('…', style: t.labelSmall.copyWith(color: s.hovered ? c.textPrimary : c.textSecondary)),
          ),
        ),
      ));
    }
    crumbs.add(Semantics(
      label: '${widget.current}, current page',
      excludeSemantics: true,
      child: Text(widget.current, style: t.labelSmall.copyWith(color: c.textPrimary)),
    ));

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: NdsSpacing.s100,
        runSpacing: 0,
        children: [
          for (var i = 0; i < crumbs.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s050),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  crumbs[i],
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
    this.type = NdsPaginationType.numbered,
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
  static List<int?> pageWindow(int current, int total, {int siblings = 1}) {
    if (total <= 5 + siblings * 2 - 2) return [for (var i = 1; i <= total; i++) i];
    final start = (current - siblings).clamp(2, total - 1).toInt();
    final end = (current + siblings).clamp(2, total - 1).toInt();
    return [
      1,
      if (start > 2) null,
      for (var i = start; i <= end; i++) i,
      if (end < total - 1) null,
      total,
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
          padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
          decoration: BoxDecoration(
            color: current
                ? c.primary.subtle
                : s.hovered
                    ? c.tertiary.hover
                    : c.tertiary.hover.withValues(alpha: 0),
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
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
      final enabled = next ? hasNext : hasPrev;
      final label = next ? nextLabel : previousLabel;
      final showLabel = wide || type == NdsPaginationType.prevNext;
      final icon = NdsIcon(next ? NdsIcons.arrowRight : NdsIcons.arrowLeft, color: c.textPrimary);
      return Opacity(
        opacity: enabled ? 1 : 0,
        child: IgnorePointer(
          ignoring: !enabled,
          child: ExcludeSemantics(
            excluding: !enabled,
            child: _cell(
              theme,
              onPressed: () => onPageChanged(next ? currentPage + 1 : currentPage - 1),
              semantic: '$label page',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: next
                    ? [if (showLabel) ...[Text(label, style: text), const SizedBox(width: NdsSpacing.s100)], icon]
                    : [icon, if (showLabel) ...[const SizedBox(width: NdsSpacing.s100), Text(label, style: text)]],
              ),
            ),
          ),
        ),
      );
    }

    final middle = <Widget>[];
    if (type == NdsPaginationType.prevNext) {
      middle.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s100),
        child: Text('Page $currentPage of $totalPages', style: t.bodySmall.copyWith(color: c.textSecondary)),
      ));
    } else {
      final pages = wide
          ? pageWindow(currentPage, totalPages)
          : pageWindow(currentPage, totalPages, siblings: 0);
      for (final p in pages) {
        if (p == null) {
          middle.add(Padding(
            padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s050),
            child: ExcludeSemantics(child: Text('…', style: t.bodyMedium.copyWith(color: c.textSecondary))),
          ));
        } else {
          final current = p == currentPage;
          middle.add(_cell(
            theme,
            onPressed: () => onPageChanged(p),
            current: current,
            semantic: current ? 'Page $p, current page' : 'Page $p',
            child: Text(
              '$p',
              style: current
                  ? t.bodyMediumEmphasized.copyWith(color: c.brand900)
                  : text,
            ),
          ));
        }
      }
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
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
    this.layout = NdsStepperLayout.inline,
    this.semanticLabel = 'Progress',
  });

  final List<NdsStep> steps;

  /// Zero-based. Earlier steps show as done.
  final int? currentStep;
  final NdsStepperLayout layout;
  final String semanticLabel;

  NdsStepState _state(int i) {
    final cur = currentStep;
    if (steps[i].hasError) return NdsStepState.error;
    if (cur == null) return NdsStepState.explainer;
    if (i < cur) return NdsStepState.complete;
    if (i == cur) return NdsStepState.current;
    return NdsStepState.upcoming;
  }

  String _semantic(int i) {
    final state = switch (_state(i)) {
      NdsStepState.complete => 'completed',
      NdsStepState.current => 'current step',
      NdsStepState.upcoming => 'not started',
      NdsStepState.error => 'has a problem',
      NdsStepState.explainer => '',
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
      NdsStepState.complete => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c.primary.base, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: NdsIcon(NdsIcons.check, size: iconSize, color: c.primary.text),
        ),
      NdsStepState.error => NdsIcon(NdsIcons.error, size: size, color: c.error.surface),
      NdsStepState.explainer => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c.textPrimary, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('${i + 1}', style: numberStyle.copyWith(color: c.textWhite)),
        ),
      NdsStepState.current || NdsStepState.upcoming => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            shape: BoxShape.circle,
            border: Border.all(
              color: state == NdsStepState.current ? c.primary.border : c.borderStrong,
              width: NdsBorderWidth.thick,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '${i + 1}',
            style: numberStyle.copyWith(color: state == NdsStepState.current ? c.textPrimary : c.textSecondary),
          ),
        ),
    };
  }

  TextStyle _labelStyle(NdsThemeData theme, int i, {required bool big}) {
    final c = theme.colors;
    final t = theme.typography;
    final state = _state(i);
    if (big) {
      return t.titleSmall.copyWith(
        color: layout == NdsStepperLayout.vertical && state == NdsStepState.upcoming ? c.textSecondary : c.textPrimary,
      );
    }
    final emphasized = state == NdsStepState.current || state == NdsStepState.error;
    return (emphasized ? t.labelMediumEmphasized : t.labelMedium).copyWith(
      color: state == NdsStepState.upcoming ? c.textSecondary : c.textPrimary,
    );
  }

  Color _connector(NdsThemeData theme, int i) {
    final c = theme.colors;
    return _state(i) == NdsStepState.complete ? c.primary.border : c.borderDefault;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final n = steps.length;

    Widget body;
    switch (layout) {
      case NdsStepperLayout.compact:
        final cur = (currentStep ?? 0).clamp(0, n - 1).toInt();
        body = Semantics(
          label: _semantic(cur),
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 343),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Step ${cur + 1} of $n', style: t.bodySmall.copyWith(color: c.textSecondary)),
                const SizedBox(height: NdsSpacing.s100),
                Text(steps[cur].label, style: t.titleSmall.copyWith(color: c.textPrimary)),
                const SizedBox(height: NdsSpacing.s100),
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
                  child: SizedBox(
                    height: NdsSpacing.s050,
                    child: Stack(
                      children: [
                        Positioned.fill(child: ColoredBox(color: c.surfaceMuted)),
                        FractionallySizedBox(
                          widthFactor: (cur + 1) / n,
                          heightFactor: 1,
                          child: ColoredBox(color: c.primary.base),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case NdsStepperLayout.inline:
        body = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                Semantics(
                  label: _semantic(i),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _marker(theme, i, NdsSpacing.s300),
                      const SizedBox(width: NdsSpacing.s100),
                      Text(steps[i].label, style: _labelStyle(theme, i, big: false)),
                    ],
                  ),
                ),
                if (i < n - 1) ...[
                  const SizedBox(width: NdsSpacing.s150),
                  Container(
                    width: NdsSpacing.s600,
                    height: NdsBorderWidth.thick,
                    color: _state(i) == NdsStepState.error ? c.borderDefault : _connector(theme, i),
                  ),
                  const SizedBox(width: NdsSpacing.s150),
                ],
              ],
            ],
          ),
        );
      case NdsStepperLayout.stacked:
        body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Semantics(
                  label: _semantic(i),
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _marker(theme, i, NdsSpacing.s400),
                          if (i < n - 1) ...[
                            const SizedBox(width: NdsSpacing.s200),
                            Expanded(child: Container(height: NdsBorderWidth.thick, color: _connector(theme, i))),
                            const SizedBox(width: NdsSpacing.s200),
                          ],
                        ],
                      ),
                      const SizedBox(height: NdsSpacing.s200),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: NdsSpacing.s300),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(steps[i].label, style: _labelStyle(theme, i, big: true)),
                            if (steps[i].description != null) ...[
                              const SizedBox(height: NdsSpacing.s100),
                              Text(steps[i].description!, style: t.bodyMedium.copyWith(color: c.textSecondary)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      case NdsStepperLayout.vertical:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < n; i++)
              Semantics(
                label: _semantic(i),
                excludeSemantics: true,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        children: [
                          _marker(theme, i, NdsSpacing.s400),
                          if (i < n - 1) ...[
                            const SizedBox(height: NdsSpacing.s050),
                            Expanded(child: Container(width: NdsBorderWidth.thick, color: _connector(theme, i))),
                            const SizedBox(height: NdsSpacing.s050),
                          ],
                        ],
                      ),
                      const SizedBox(width: NdsSpacing.s200),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: NdsSpacing.s050, bottom: NdsSpacing.s400),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(steps[i].label, style: _labelStyle(theme, i, big: true)),
                              if (steps[i].description != null) ...[
                                const SizedBox(height: NdsSpacing.s100),
                                Text(steps[i].description!, style: t.bodyMedium.copyWith(color: c.textSecondary)),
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
        );
    }
    return Semantics(container: true, label: semanticLabel, child: body);
  }
}
