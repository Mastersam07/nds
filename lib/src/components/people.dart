import 'package:flutter/widgets.dart';

import '../forms/search_field.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'button.dart';
import 'feedback.dart';

/// A linked card for one person: photo, optional group badge, name and
/// role.
///
/// On phones the photo sits beside the text; on wider screens above it.
///
/// Design guidance: https://www.design.gov.ng/patterns/meet-the-leadership/
class NdsPersonCard extends StatelessWidget {
  const NdsPersonCard({
    super.key,
    required this.name,
    required this.role,
    required this.onPressed,
    this.photo,
    this.badgeLabel,
    this.mobile,
  });

  /// Full name with title, up to two lines. The link's accessible name.
  final String name;

  /// Job title in plain words, up to three lines. Read out as the link's
  /// hint, after the name.
  final String role;

  /// Opens the person's profile.
  final VoidCallback? onPressed;

  /// A square head-and-shoulders image. Decorative: the name is read out.
  final Widget? photo;

  /// Agency, board or group.
  final String? badgeLabel;

  /// Photo beside the text. Null follows the screen size.
  final bool? mobile;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final m = mobile ?? theme.layout.isMobile;
    const radius = BorderRadius.all(.circular(NdsRadius.r050));

    // The name alone is the link's accessible name; the role is its hint.
    return MergeSemantics(
      child: Semantics(
        hint: role,
        child: NdsPressable(
          onPressed: onPressed,
          isLink: true,
          semanticLabel: name,
          excludeChildSemantics: true,
          builder: (context, s) {
            final nameText = Text(
              name,
              maxLines: 2,
              overflow: .ellipsis,
              style: theme
                  .font((m ? t.titleMedium : t.titleSmall).copyWith(fontWeight: .w600))
                  .copyWith(
                    color: c.textPrimary,
                    decoration: s.hovered ? .underline : null,
                    decorationColor: c.textPrimary,
                  ),
            );
            final header = Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                if (badgeLabel case final badgeLabel?) ...[
                  NdsBadge(label: badgeLabel),
                  const SizedBox(height: NdsSpacing.s100),
                ],
                nameText,
              ],
            );
            final roleText = Text(
              role,
              maxLines: 3,
              overflow: .ellipsis,
              style: t.bodySmall.copyWith(color: c.textSecondary),
            );
            final picture = AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: m ? .zero : radius,
                child: ColoredBox(
                  color: c.surfaceMuted,
                  child: switch (photo) {
                    final photo? => FittedBox(fit: .cover, clipBehavior: .hardEdge, child: photo),
                    null => null,
                  },
                ),
              ),
            );
            final body = switch (m) {
              true => ClipRRect(
                borderRadius: radius,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: .stretch,
                    children: [
                      Expanded(child: picture),
                      Expanded(
                        child: Padding(
                          padding: const .all(NdsSpacing.s200),
                          child: Column(
                            crossAxisAlignment: .start,
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              header,
                              const SizedBox(height: NdsSpacing.s100),
                              roleText,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              false => Column(
                crossAxisAlignment: .stretch,
                mainAxisSize: .min,
                children: [
                  picture,
                  const SizedBox(height: NdsSpacing.s200),
                  header,
                  const SizedBox(height: NdsSpacing.s100),
                  roleText,
                ],
              ),
            };
            return NdsFocusRing(visible: s.focusVisible, borderRadius: radius, child: body);
          },
        ),
      ),
    );
  }
}

/// Which leadership list to show.
enum NdsLeadershipView {
  /// Up to four people and a View all button, for a home page.
  preview,

  /// Everyone, with a search by name or role, for the About section.
  all,
}

/// Introduces an organisation's leaders, in protocol order.
///
/// Don't sort people alphabetically: order follows protocol.
///
/// Design guidance: https://www.design.gov.ng/patterns/meet-the-leadership/
class NdsMeetTheLeadership extends StatefulWidget {
  const NdsMeetTheLeadership({
    super.key,
    required this.title,
    required this.people,
    this.view = .preview,
    this.lead,
    this.onViewAll,
    this.viewAllLabel = 'View all leadership',
    this.searchLabel = 'Search by name or role',
    this.emptyHint = 'Check the spelling, or try a different name or role.',
  });

  /// The section heading, like "Meet the leadership" or a committee name.
  final String title;

  /// In protocol order. Searching matches [NdsPersonCard.name] and
  /// [NdsPersonCard.role].
  final List<NdsPersonCard> people;
  final NdsLeadershipView view;

  /// One sentence of about 80 characters.
  final String? lead;

  /// Opens the full list, in the preview.
  final VoidCallback? onViewAll;
  final String viewAllLabel;
  final String searchLabel;
  final String emptyHint;

  @override
  State<NdsMeetTheLeadership> createState() => _NdsMeetTheLeadershipState();
}

class _NdsMeetTheLeadershipState extends State<NdsMeetTheLeadership> {
  String _query = '';

  List<NdsPersonCard> get _visible => switch ((widget.view, _query.trim().toLowerCase())) {
    (.preview, _) => widget.people.take(4).toList(),
    (.all, '') => widget.people,
    (.all, final q) =>
      widget.people.where((p) => p.name.toLowerCase().contains(q) || p.role.toLowerCase().contains(q)).toList(),
  };

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final layout = theme.layout;
    final wide = layout.isWide;
    final preview = widget.view == .preview;
    final columns = switch (layout.device) {
      .mobile => 1,
      .tablet => preview ? 2 : 3,
      .desktop => preview ? 4 : 5,
    };
    final people = _visible;

    final intro = Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Semantics(
          header: true,
          child: Text(widget.title, style: (wide ? t.headlineMedium : t.titleLarge).copyWith(color: c.textPrimary)),
        ),
        if (widget.lead case final lead?) ...[
          const SizedBox(height: NdsSpacing.s100),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(lead, style: (wide ? t.bodyMedium : t.bodySmall).copyWith(color: c.textSecondary)),
          ),
        ],
      ],
    );
    final Widget toolbar = preview
        ? NdsButton(
            label: widget.viewAllLabel,
            trailingIcon: NdsIcons.arrowRight,
            fullWidth: !wide,
            onPressed: widget.onViewAll,
          )
        : SizedBox(
            width: wide ? 360 : .infinity,
            child: NdsSearchField(
              label: widget.searchLabel,
              placeholder: widget.searchLabel,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) => setState(() => _query = v),
            ),
          );
    final header = Padding(
      padding: const .symmetric(vertical: NdsSpacing.s200),
      child: wide
          ? Row(
              crossAxisAlignment: .end,
              children: [
                Expanded(child: intro),
                const SizedBox(width: NdsSpacing.s300),
                toolbar,
              ],
            )
          : Column(
              crossAxisAlignment: .stretch,
              mainAxisSize: .min,
              children: [
                intro,
                const SizedBox(height: NdsSpacing.s300),
                toolbar,
              ],
            ),
    );

    final gap = wide ? NdsSpacing.s300 : NdsSpacing.s150;
    final rows = <Widget>[];
    for (var i = 0; i < people.length; i += columns) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(
        Row(
          crossAxisAlignment: .start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: gap),
              Expanded(child: i + j < people.length ? people[i + j] : const SizedBox.shrink()),
            ],
          ],
        ),
      );
    }

    final query = _query.trim();
    final status = switch ((preview, query.isEmpty, people.isEmpty)) {
      (true, _, _) || (_, true, _) => null,
      (_, _, true) => 'No results found for “$query”',
      _ => '${people.length} results',
    };

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        header,
        SizedBox(height: wide ? NdsSpacing.s400 - NdsSpacing.s200 : NdsSpacing.s300 - NdsSpacing.s200),
        if (status != null && people.isNotEmpty)
          Semantics(liveRegion: true, label: status, child: const SizedBox.shrink()),
        if (people.isEmpty)
          Padding(
            padding: const .symmetric(vertical: NdsSpacing.s400),
            child: Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Text(
                    status ?? '',
                    textAlign: .center,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: NdsSpacing.s100),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: Text(
                      widget.emptyHint,
                      textAlign: .center,
                      style: t.bodyMedium.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...rows,
      ],
    );
  }
}
