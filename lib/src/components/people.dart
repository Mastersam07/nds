import 'package:flutter/widgets.dart';

import '../forms/search_field.dart';
import '../foundation/interaction.dart';
import '../foundation/layout.dart';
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

  /// Job title in plain words, up to three lines.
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
    const radius = BorderRadius.all(Radius.circular(NdsRadius.r050));

    return NdsPressable(
      onPressed: onPressed,
      isLink: true,
      semanticLabel: '$name. $role',
      excludeChildSemantics: true,
      builder: (context, s) {
        final nameText = Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme
              .font((m ? t.titleMedium : t.titleSmall).copyWith(fontWeight: FontWeight.w600))
              .copyWith(
                color: c.textPrimary,
                decoration: s.hovered ? TextDecoration.underline : null,
                decorationColor: c.textPrimary,
              ),
        );
        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badgeLabel != null) ...[NdsBadge(label: badgeLabel!), const SizedBox(height: NdsSpacing.s100)],
            nameText,
          ],
        );
        final roleText = Text(
          role,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: t.bodySmall.copyWith(color: c.textSecondary),
        );
        final picture = AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: m ? BorderRadius.zero : radius,
            child: ColoredBox(
              color: c.surfaceMuted,
              child: photo == null ? null : FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: photo),
            ),
          ),
        );
        final Widget body;
        if (m) {
          body = ClipRRect(
            borderRadius: radius,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: picture),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(NdsSpacing.s200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              picture,
              const SizedBox(height: NdsSpacing.s200),
              header,
              const SizedBox(height: NdsSpacing.s100),
              roleText,
            ],
          );
        }
        return NdsFocusRing(visible: s.focusVisible, borderRadius: radius, child: body);
      },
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
    this.view = NdsLeadershipView.preview,
    this.lead,
    this.onViewAll,
    this.viewAllLabel = 'View all',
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

  List<NdsPersonCard> get _visible {
    if (widget.view == NdsLeadershipView.preview) return widget.people.take(4).toList();
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.people;
    return widget.people.where((p) => p.name.toLowerCase().contains(q) || p.role.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final layout = theme.layout;
    final wide = layout.isWide;
    final preview = widget.view == NdsLeadershipView.preview;
    final columns = switch (layout.device) {
      NdsDevice.mobile => 1,
      NdsDevice.tablet => preview ? 2 : 3,
      NdsDevice.desktop => preview ? 4 : 5,
    };
    final people = _visible;

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(widget.title, style: (wide ? t.headlineMedium : t.titleLarge).copyWith(color: c.textPrimary)),
        ),
        if (widget.lead != null) ...[
          const SizedBox(height: NdsSpacing.s100),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(widget.lead!, style: (wide ? t.bodyMedium : t.bodySmall).copyWith(color: c.textSecondary)),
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
            width: wide ? 360 : double.infinity,
            child: NdsSearchField(
              label: widget.searchLabel,
              placeholder: widget.searchLabel,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) => setState(() => _query = v),
            ),
          );
    final header = Padding(
      padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s200),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: intro),
                const SizedBox(width: NdsSpacing.s300),
                toolbar,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: gap),
              Expanded(child: i + j < people.length ? people[i + j] : const SizedBox.shrink()),
            ],
          ],
        ),
      );
    }

    final status = !preview && _query.trim().isNotEmpty
        ? (people.isEmpty ? 'No results found for “${_query.trim()}”' : '${people.length} results')
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        SizedBox(height: wide ? NdsSpacing.s400 - NdsSpacing.s200 : NdsSpacing.s300 - NdsSpacing.s200),
        if (status != null && people.isNotEmpty)
          Semantics(liveRegion: true, label: status, child: const SizedBox.shrink()),
        if (people.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s400),
            child: Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Text(
                    status ?? '',
                    textAlign: TextAlign.center,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: NdsSpacing.s100),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: Text(
                      widget.emptyHint,
                      textAlign: TextAlign.center,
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
