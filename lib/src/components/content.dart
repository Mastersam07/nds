import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

enum NdsCardSize { small, large }

enum NdsCardPadding { padded, fullBleed }

/// One self-contained item, such as a news story, a service or a report.
///
/// With [onPressed] the whole card is one link named by [title]. Static cards
/// may carry [actions] instead: one link, or one or two buttons.
///
/// Design guidance: https://www.design.gov.ng/components/card/
class NdsCard extends StatelessWidget {
  const NdsCard({
    super.key,
    this.title,
    this.body,
    this.caption,
    this.media,
    this.mediaAspectRatio = 4 / 3,
    this.horizontal = false,
    this.size = .small,
    this.padding = .padded,
    this.onPressed,
    this.actions = const [],
  }) : assert(onPressed == null || title != null, 'Clickable cards need a title.');

  final String? title;
  final String? body;

  /// One line, such as the date. Shown as an overline.
  final String? caption;

  /// Usually an [Image]. It is cropped to cover [mediaAspectRatio].
  final Widget? media;
  final double mediaAspectRatio;

  /// Puts the media at the side on screens 640px and wider.
  final bool horizontal;
  final NdsCardSize size;
  final NdsCardPadding padding;
  final VoidCallback? onPressed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final large = size == .large;
    final bleed = padding == .fullBleed;
    const outer = Radius.circular(NdsRadius.r050);
    const inner = Radius.circular(NdsRadius.r050 - NdsBorderWidth.thin);

    Widget buildCard(BuildContext context, NdsStates s, bool sideBySide) {
      final text = Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          if (caption case final caption?) ...[
            Text(caption.toUpperCase(), style: t.utilityOverline.copyWith(color: c.textSecondary)),
            const SizedBox(height: NdsSpacing.s050),
          ],
          if (title case final title?)
            Text(
              title,
              style: theme
                  .font((large ? t.titleMedium : t.titleSmall).copyWith(fontWeight: .w600))
                  .copyWith(
                    color: c.textPrimary,
                    decoration: s.hovered && onPressed != null ? .underline : null,
                    decorationColor: c.textPrimary,
                  ),
            ),
          if (body case final body?) ...[
            const SizedBox(height: NdsSpacing.s050),
            Text(body, style: (large ? t.bodyMedium : t.bodySmall).copyWith(color: c.textSecondary)),
          ],
        ],
      );
      final content = Padding(
        padding: switch ((bleed, large)) {
          (true, _) => .zero,
          (false, true) => const .all(NdsSpacing.s400),
          (false, false) => const .all(NdsSpacing.s200),
        },
        child: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            text,
            if (actions.isNotEmpty && onPressed == null) ...[
              const SizedBox(height: NdsSpacing.s200),
              Wrap(alignment: .end, spacing: NdsSpacing.s150, runSpacing: NdsSpacing.s150, children: actions),
            ],
          ],
        ),
      );
      final mediaBox = switch (media) {
        final media? => ClipRRect(
          borderRadius: switch ((bleed, sideBySide)) {
            (true, _) => .zero,
            (false, true) => const BorderRadius.horizontal(left: inner),
            (false, false) => const .vertical(top: inner),
          },
          child: ColoredBox(
            color: c.surfaceContainer,
            child: sideBySide
                ? SizedBox.expand(
                    child: FittedBox(fit: .cover, clipBehavior: .hardEdge, child: media),
                  )
                : AspectRatio(
                    aspectRatio: mediaAspectRatio,
                    child: FittedBox(fit: .cover, clipBehavior: .hardEdge, child: media),
                  ),
          ),
        ),
        null => null,
      };
      final inside = sideBySide && mediaBox != null
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: .stretch,
                children: [
                  Expanded(flex: 45, child: mediaBox),
                  if (bleed) const SizedBox(width: NdsSpacing.s300),
                  Expanded(flex: 55, child: content),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: .stretch,
              mainAxisSize: .min,
              children: [
                if (mediaBox != null) ...[mediaBox, if (bleed) const SizedBox(height: NdsSpacing.s200)],
                content,
              ],
            );
      return NdsFocusRing(
        visible: s.focusVisible,
        child: NdsAnimatedBox(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: switch ((bleed, s.hovered && onPressed != null)) {
              (true, _) => null,
              (false, true) => c.surfaceMuted,
              (false, false) => c.surfaceCanvas,
            },
            borderRadius: bleed ? null : const .all(outer),
            border: bleed ? null : .all(color: c.borderSubtle),
          ),
          child: inside,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = horizontal && constraints.maxWidth >= 640;
        if (onPressed == null) {
          return buildCard(context, const NdsStates(), sideBySide);
        }
        return NdsPressable(
          onPressed: onPressed,
          isLink: true,
          semanticLabel: title,
          builder: (context, s) => buildCard(context, s, sideBySide),
        );
      },
    );
  }
}

class NdsKeyFigure {
  const NdsKeyFigure({required this.value, required this.label});

  final String value;
  final String label;
}

/// A row of numbers with short labels that shows results at a glance.
///
/// Values count up from zero when [countUp] is on and the value starts with a
/// number; reduced motion shows the final value at once.
///
/// Design guidance: https://www.design.gov.ng/components/key-figures/
class NdsKeyFigures extends StatelessWidget {
  const NdsKeyFigures({
    super.key,
    required this.figures,
    this.source,
    this.alignStart = false,
    this.divider = true,
    this.countUp = true,
  });

  final List<NdsKeyFigure> figures;

  /// Where the figures come from, and the date.
  final String? source;
  final bool alignStart;
  final bool divider;
  final bool countUp;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final wide = theme.layout.isWide;
    final align = alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textAlign = alignStart ? TextAlign.start : TextAlign.center;
    final animate = countUp && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    final numberStyle = t.headlineLarge.copyWith(
      color: c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget item(NdsKeyFigure f) => Semantics(
      label: '${f.value} ${f.label}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: .min,
        children: [
          _CountUp(value: f.value, animate: animate, style: numberStyle, textAlign: textAlign),
          const SizedBox(height: NdsSpacing.s100),
          Text(
            f.label,
            textAlign: textAlign,
            style: t.bodyMedium.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );

    final line = BorderSide(color: c.borderDivider);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double numberWidth(String value) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: numberStyle),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // Figures sit side by side only when every number fits its column. A
    // number never breaks across lines, so a row that is too narrow stacks.
    bool fitsSideBySide(double width) {
      final column = width / figures.length - NdsSpacing.s300 * 2;
      return figures.every((f) => numberWidth(f.value) <= column);
    }

    Widget sideBySide() => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          for (final (i, figure) in figures.indexed)
            Expanded(
              child: Container(
                padding: const .symmetric(horizontal: NdsSpacing.s300),
                decoration: BoxDecoration(border: i > 0 && divider ? BorderDirectional(start: line) : null),
                child: item(figure),
              ),
            ),
        ],
      ),
    );

    Widget stacked() => Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final (i, figure) in figures.indexed)
          Container(
            padding: const .symmetric(vertical: NdsSpacing.s300),
            decoration: BoxDecoration(border: i > 0 && divider ? Border(top: line) : null),
            child: item(figure),
          ),
      ],
    );

    final list = switch (wide) {
      true => LayoutBuilder(builder: (context, box) => fitsSideBySide(box.maxWidth) ? sideBySide() : stacked()),
      false => stacked(),
    };

    return Column(
      crossAxisAlignment: alignStart ? .start : .center,
      mainAxisSize: .min,
      children: [
        list,
        if (source case final source?) ...[
          const SizedBox(height: NdsSpacing.s300),
          SizedBox(
            width: .infinity,
            child: Text(
              source,
              textAlign: textAlign,
              style: t.bodySmall.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}

class _CountUp extends StatelessWidget {
  const _CountUp({required this.value, required this.animate, required this.style, required this.textAlign});

  final String value;
  final bool animate;
  final TextStyle style;
  final TextAlign textAlign;

  static final RegExp _number = RegExp(r'^([^\d]*)([\d,]+(?:\.\d+)?)(.*)$');

  /// One line that shrinks to fit rather than breaking inside the number.
  Widget _figure(String text) => FittedBox(
    fit: .scaleDown,
    alignment: switch (textAlign) {
      .center => .center,
      _ => .centerStart,
    },
    child: Text(text, style: style, textAlign: textAlign, maxLines: 1, softWrap: false),
  );

  @override
  Widget build(BuildContext context) {
    // A match always fills all three groups, so the nulls never reach the fallback.
    if (_number.firstMatch(value)?.groups([1, 2, 3]) case [final prefix?, final digits?, final suffix?] when animate) {
      final target = double.parse(digits.replaceAll(',', ''));
      final decimals = digits.contains('.') ? digits.split('.').last.length : 0;
      final grouped = digits.contains(',');
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          var s = v.toStringAsFixed(decimals);
          if (grouped) s = _group(s);
          return _figure('$prefix$s$suffix');
        },
      );
    }
    return _figure(value);
  }

  static String _group(String s) {
    final parts = s.split('.');
    final whole = parts.first;
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    if (parts.length > 1) buf.write('.${parts[1]}');
    return buf.toString();
  }
}

class NdsTableColumn<T> {
  const NdsTableColumn({required this.label, required this.cell, this.sortKey, this.numeric = false, this.flex = 1});

  final String label;
  final String Function(T row) cell;

  /// Makes the column sortable.
  final Comparable<dynamic> Function(T row)? sortKey;
  final bool numeric;
  final int flex;
}

/// Rows and columns people read and compare. Sortable headers are buttons.
/// Below the tablet breakpoint the table scrolls sideways.
///
/// Design guidance: https://www.design.gov.ng/components/data-table/
class NdsDataTable<T> extends StatefulWidget {
  const NdsDataTable({
    super.key,
    required this.caption,
    required this.columns,
    required this.rows,
    this.initialSortColumn,
    this.minWidth = 640,
  });

  /// Says what the table shows, and when. It names the table.
  final String caption;
  final List<NdsTableColumn<T>> columns;
  final List<T> rows;
  final int? initialSortColumn;
  final double minWidth;

  @override
  State<NdsDataTable<T>> createState() => _NdsDataTableState<T>();
}

class _NdsDataTableState<T> extends State<NdsDataTable<T>> {
  late int? _sortColumn = widget.initialSortColumn;
  bool _ascending = true;

  /// Stable: rows with equal keys keep their original order either way.
  List<T> get _sorted {
    final key = switch (_sortColumn) {
      final col? => widget.columns[col].sortKey,
      null => null,
    };
    if (key == null) return widget.rows;
    final rows = widget.rows;
    final keys = [for (final row in rows) key(row)];
    final sign = _ascending ? 1 : -1;
    final order = [for (var i = 0; i < rows.length; i++) i]
      ..sort(
        (a, b) => switch (keys[a].compareTo(keys[b]) * sign) {
          0 => a.compareTo(b),
          final c => c,
        },
      );
    return [for (final i in order) rows[i]];
  }

  ({String label, NdsIconData icon}) _sortState(int i) => switch ((_sortColumn == i, _ascending)) {
    (false, _) => (label: 'not sorted', icon: NdsIcons.sortBoth),
    (true, true) => (label: 'sorted ascending', icon: NdsIcons.sortAsc),
    (true, false) => (label: 'sorted descending', icon: NdsIcons.sortDesc),
  };

  void _sort(int i) {
    setState(() {
      if (_sortColumn == i) {
        _ascending = !_ascending;
      } else {
        _sortColumn = i;
        _ascending = true;
      }
    });
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      final label = 'Sorted by ${widget.columns[i].label}, ${_ascending ? 'ascending' : 'descending'}';
      unawaited(SemanticsService.sendAnnouncement(View.of(context), label, Directionality.of(context)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final rows = _sorted;
    final line = BorderSide(color: c.borderDefault);
    const cellPadding = EdgeInsets.symmetric(horizontal: NdsSpacing.s200, vertical: NdsSpacing.s150);

    Widget cellBox(Widget child, NdsTableColumn<T> col, {EdgeInsets padding = cellPadding}) => Expanded(
      flex: col.flex,
      child: Padding(
        padding: padding,
        child: Align(alignment: col.numeric ? .centerEnd : .centerStart, child: child),
      ),
    );

    // The first column holds row headers; its header is Label/large.
    TextStyle headerStyle(int i) =>
        (i == 0 ? t.labelLargeEmphasized : t.labelMediumEmphasized).copyWith(color: c.textPrimary);

    final header = Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.borderDark, width: NdsBorderWidth.thick),
        ),
      ),
      child: Row(
        crossAxisAlignment: .end,
        children: [
          for (final (i, column) in widget.columns.indexed)
            switch (column.sortKey) {
              null => cellBox(Text(column.label, style: headerStyle(i)), column),
              _ => Expanded(
                flex: column.flex,
                child: NdsPressable(
                  onPressed: () => _sort(i),
                  semanticLabel: '${column.label}, ${_sortState(i).label}',
                  excludeChildSemantics: true,
                  builder: (context, s) => NdsFocusRing(
                    visible: s.focusVisible,
                    borderRadius: const .all(.circular(NdsRadius.r025)),
                    child: NdsAnimatedBox(
                      padding: cellPadding,
                      decoration: BoxDecoration(
                        color: s.hovered ? c.tertiary.hover : c.tertiary.hover.withValues(alpha: 0),
                        borderRadius: const .all(.circular(NdsRadius.r025)),
                      ),
                      child: Row(
                        mainAxisAlignment: column.numeric ? .end : .start,
                        children: [
                          Flexible(
                            child: Text(
                              column.label,
                              style: headerStyle(
                                i,
                              ).copyWith(decoration: s.hovered ? .underline : null, decorationColor: c.textPrimary),
                            ),
                          ),
                          const SizedBox(width: NdsSpacing.s100),
                          NdsIcon(
                            _sortState(i).icon,
                            size: NdsSpacing.s200,
                            color: _sortColumn == i ? c.textPrimary : c.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            },
        ],
      ),
    );

    final table = Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        header,
        for (final row in rows)
          Container(
            decoration: BoxDecoration(border: Border(bottom: line)),
            child: Row(
              children: [
                for (final (i, col) in widget.columns.indexed)
                  cellBox(
                    Text(
                      col.cell(row),
                      style: (i == 0 ? t.bodyMediumEmphasized : t.bodyMedium).copyWith(
                        color: c.textPrimary,
                        fontFeatures: col.numeric ? const [FontFeature.tabularFigures()] : null,
                      ),
                    ),
                    col,
                  ),
              ],
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      label: widget.caption,
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          Text(widget.caption, style: t.titleMedium.copyWith(color: c.textPrimary)),
          const SizedBox(height: NdsSpacing.s200),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= widget.minWidth) return table;
              return SingleChildScrollView(
                scrollDirection: .horizontal,
                child: SizedBox(width: widget.minWidth, child: table),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Centres content at the NDS container width with the device's page margin.
class NdsContainer extends StatelessWidget {
  const NdsContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layout = NdsTheme.of(context).layout;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.containerMax + layout.gridMargin * 2),
        child: Padding(
          padding: .symmetric(horizontal: layout.gridMargin),
          child: child,
        ),
      ),
    );
  }
}

class NdsDivider extends StatelessWidget {
  const NdsDivider({super.key, this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final color = NdsTheme.of(context).colors.borderDivider;
    return vertical
        ? Container(width: NdsBorderWidth.thin, color: color)
        : Container(height: NdsBorderWidth.thin, color: color);
  }
}

/// Spinner from the NDS icon set, rotating once a second.
class NdsSpinner extends StatefulWidget {
  const NdsSpinner({super.key, this.size = NdsIconSize.md, this.color, this.semanticLabel = 'Loading'});

  final double size;
  final Color? color;
  final String semanticLabel;

  @override
  State<NdsSpinner> createState() => _NdsSpinnerState();
}

class _NdsSpinnerState extends State<NdsSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.semanticLabel,
    child: RotationTransition(
      turns: _controller,
      child: NdsIcon(NdsIcons.spinner, size: widget.size, color: widget.color),
    ),
  );
}
