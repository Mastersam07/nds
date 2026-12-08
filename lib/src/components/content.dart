
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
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
    this.size = NdsCardSize.small,
    this.padding = NdsCardPadding.padded,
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
    final large = size == NdsCardSize.large;
    final bleed = padding == NdsCardPadding.fullBleed;
    const outer = Radius.circular(NdsRadius.r050);
    const inner = Radius.circular(NdsRadius.r050 - NdsBorderWidth.thin);

    Widget buildCard(BuildContext context, NdsStates s, bool sideBySide) {
      final text = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption != null) ...[
            Text(caption!.toUpperCase(), style: t.utilityOverline.copyWith(color: c.textSecondary)),
            const SizedBox(height: NdsSpacing.s050),
          ],
          if (title != null)
            Text(
              title!,
              style: theme.font((large ? t.titleMedium : t.titleSmall).copyWith(fontWeight: FontWeight.w600)).copyWith(
                color: c.textPrimary,
                decoration: s.hovered && onPressed != null ? TextDecoration.underline : null,
                decorationColor: c.textPrimary,
              ),
            ),
          if (body != null) ...[
            const SizedBox(height: NdsSpacing.s050),
            Text(body!, style: (large ? t.bodyMedium : t.bodySmall).copyWith(color: c.textSecondary)),
          ],
        ],
      );
      final content = Padding(
        padding: bleed
            ? EdgeInsets.zero
            : EdgeInsets.all(large ? NdsSpacing.s400 : NdsSpacing.s200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            text,
            if (actions.isNotEmpty && onPressed == null) ...[
              const SizedBox(height: NdsSpacing.s200),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: NdsSpacing.s150,
                runSpacing: NdsSpacing.s150,
                children: actions,
              ),
            ],
          ],
        ),
      );
      Widget? mediaBox;
      if (media != null) {
        mediaBox = ClipRRect(
          borderRadius: bleed
              ? BorderRadius.zero
              : sideBySide
                  ? const BorderRadius.horizontal(left: inner)
                  : const BorderRadius.vertical(top: inner),
          child: ColoredBox(
            color: c.surfaceContainer,
            child: sideBySide
                ? SizedBox.expand(child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: media))
                : AspectRatio(
                    aspectRatio: mediaAspectRatio,
                    child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: media),
                  ),
          ),
        );
      }
      final inside = sideBySide && mediaBox != null
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 45, child: mediaBox),
                  if (bleed) const SizedBox(width: NdsSpacing.s300),
                  Expanded(flex: 55, child: content),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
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
            color: bleed
                ? null
                : s.hovered && onPressed != null
                    ? c.surfaceMuted
                    : c.surfaceCanvas,
            borderRadius: bleed ? null : const BorderRadius.all(outer),
            border: bleed ? null : Border.all(color: c.borderSubtle),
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

    Widget item(NdsKeyFigure f) {
      return Semantics(
        label: '${f.value} ${f.label}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: align,
          mainAxisSize: MainAxisSize.min,
          children: [
            _CountUp(
              value: f.value,
              animate: animate,
              style: t.headlineLarge.copyWith(
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: textAlign,
            ),
            const SizedBox(height: NdsSpacing.s100),
            Text(f.label, textAlign: textAlign, style: t.bodyMedium.copyWith(color: c.textMuted)),
          ],
        ),
      );
    }

    final line = BorderSide(color: c.borderDivider);
    final Widget list;
    if (wide) {
      list = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < figures.length; i++)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s300),
                  decoration: BoxDecoration(
                    border: i > 0 && divider ? BorderDirectional(start: line) : null,
                  ),
                  child: item(figures[i]),
                ),
              ),
          ],
        ),
      );
    } else {
      list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < figures.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s300),
              decoration: BoxDecoration(border: i > 0 && divider ? Border(top: line) : null),
              child: item(figures[i]),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        list,
        if (source != null) ...[
          const SizedBox(height: NdsSpacing.s300),
          SizedBox(
            width: double.infinity,
            child: Text(source!, textAlign: textAlign, style: t.bodySmall.copyWith(color: c.textSecondary)),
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

  @override
  Widget build(BuildContext context) {
    final match = _number.firstMatch(value);
    if (!animate || match == null) return Text(value, style: style, textAlign: textAlign);
    final prefix = match.group(1)!;
    final digits = match.group(2)!;
    final suffix = match.group(3)!;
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
        return Text('$prefix$s$suffix', style: style, textAlign: textAlign);
      },
    );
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
  const NdsTableColumn({
    required this.label,
    required this.cell,
    this.sortKey,
    this.numeric = false,
    this.flex = 1,
  });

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

  List<T> get _sorted {
    final col = _sortColumn;
    if (col == null || widget.columns[col].sortKey == null) return widget.rows;
    final key = widget.columns[col].sortKey!;
    final list = [...widget.rows]..sort((a, b) => key(a).compareTo(key(b)));
    return _ascending ? list : list.reversed.toList();
  }

  void _sort(int i) {
    setState(() {
      if (_sortColumn == i) {
        _ascending = !_ascending;
      } else {
        _sortColumn = i;
        _ascending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final rows = _sorted;
    final line = BorderSide(color: c.borderDivider);

    Widget cellBox(Widget child, NdsTableColumn<T> col) {
      return Expanded(
        flex: col.flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s150),
          child: Align(
            alignment: col.numeric ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
            child: child,
          ),
        ),
      );
    }

    final header = Container(
      decoration: BoxDecoration(color: c.surfaceSubtle, border: Border(bottom: BorderSide(color: c.borderDefault))),
      child: Row(
        children: [
          for (var i = 0; i < widget.columns.length; i++)
            cellBox(
              widget.columns[i].sortKey == null
                  ? Text(widget.columns[i].label, style: t.labelMediumEmphasized.copyWith(color: c.textPrimary))
                  : NdsPressable(
                      onPressed: () => _sort(i),
                      semanticLabel: '${widget.columns[i].label}, '
                          '${_sortColumn == i ? (_ascending ? 'sorted ascending' : 'sorted descending') : 'not sorted'}',
                      excludeChildSemantics: true,
                      builder: (context, s) => NdsFocusRing(
                        visible: s.focusVisible,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                widget.columns[i].label,
                                style: t.labelMediumEmphasized.copyWith(
                                  color: c.textPrimary,
                                  decoration: s.hovered ? TextDecoration.underline : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: NdsSpacing.s050),
                            NdsIcon(
                              _sortColumn != i
                                  ? NdsIcons.sortBoth
                                  : _ascending
                                      ? NdsIcons.sortAsc
                                      : NdsIcons.sortDesc,
                              size: NdsSpacing.s200,
                              color: _sortColumn == i ? c.textPrimary : c.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
              widget.columns[i],
            ),
        ],
      ),
    );

    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        for (final row in rows)
          Container(
            decoration: BoxDecoration(border: Border(bottom: line)),
            child: Row(
              children: [
                for (final col in widget.columns)
                  cellBox(
                    Text(
                      col.cell(row),
                      style: t.bodySmall.copyWith(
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.caption, style: t.titleSmall.copyWith(color: c.textPrimary)),
          const SizedBox(height: NdsSpacing.s150),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= widget.minWidth) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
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
          padding: EdgeInsets.symmetric(horizontal: layout.gridMargin),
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
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: RotationTransition(
        turns: _controller,
        child: NdsIcon(NdsIcons.spinner, size: widget.size, color: widget.color),
      ),
    );
  }
}
