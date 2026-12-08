import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'link.dart';

/// Footer arrangements. Use one layout across a site.
enum NdsFooterLayout {
  /// Identity and social links, link groups with contact details, then the
  /// legal row.
  columns,

  /// Identity, parent organisation, contact and social on the left; link
  /// groups on the right. Suits agencies.
  split,

  /// Identity, social and the legal row only.
  compact,

  /// Contact and link groups on a light band, identity and legal on a
  /// darker band below.
  twoTone,
}

/// A link in the footer: in a group, or in the legal row.
class NdsFooterLink {
  const NdsFooterLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

/// Up to six links under one heading.
class NdsFooterGroup {
  const NdsFooterGroup({required this.heading, required this.links});

  final String heading;
  final List<NdsFooterLink> links;
}

/// General enquiries, not a person.
class NdsFooterContact {
  const NdsFooterContact({this.email, this.onEmail, this.phone, this.onPhone, this.region, this.address});

  final String? email;
  final VoidCallback? onEmail;
  final String? phone;
  final VoidCallback? onPhone;

  /// The state the address is in, like "Federal Capital Territory".
  final String? region;

  /// Use `\n` for line breaks.
  final String? address;
}

/// The official social accounts NDS has brand marks for.
enum NdsSocialPlatform {
  facebook('Facebook'),
  x('X'),
  instagram('Instagram'),
  linkedin('LinkedIn'),
  youtube('YouTube');

  const NdsSocialPlatform(this.displayName);

  final String displayName;

  NdsIconData get icon => switch (this) {
    NdsSocialPlatform.facebook => NdsIcons.socialFacebook,
    NdsSocialPlatform.x => NdsIcons.socialX,
    NdsSocialPlatform.instagram => NdsIcons.socialInstagram,
    NdsSocialPlatform.linkedin => NdsIcons.socialLinkedin,
    NdsSocialPlatform.youtube => NdsIcons.socialYoutube,
  };
}

/// A link to one of the organisation's own social accounts.
class NdsSocialLink {
  const NdsSocialLink({required this.platform, required this.onPressed, this.semanticLabel});

  final NdsSocialPlatform platform;
  final VoidCallback? onPressed;

  /// Defaults to the platform name. Better: "NITDA on LinkedIn".
  final String? semanticLabel;
}

/// The last thing on every screen: who runs the service, where to find
/// contact details, policies and the main sections.
///
/// Lays itself out by its own width: one column under 768px, rows above.
///
/// Design guidance: https://www.design.gov.ng/components/footer/
class NdsFooter extends StatelessWidget {
  const NdsFooter({
    super.key,
    required this.name,
    required this.legal,
    required this.copyright,
    this.layout = NdsFooterLayout.columns,
    this.logo,
    this.prefix,
    this.onHome,
    this.parentText = 'An agency of the',
    this.parentName,
    this.onParent,
    this.groups = const [],
    this.contact,
    this.contactHeading = 'Contact us',
    this.social = const [],
    this.socialLabel = 'Follow us',
    this.maxWidth,
  });

  final NdsFooterLayout layout;

  /// The organisation's name.
  final String name;

  /// The coat of arms or the organisation's logo, drawn 40px wide.
  final Widget? logo;

  /// "Federal Ministry of", for ministries.
  final String? prefix;
  final VoidCallback? onHome;

  /// The parent ministry of an agency, shown in [NdsFooterLayout.split].
  final String parentText;
  final String? parentName;
  final VoidCallback? onParent;

  /// Up to four groups of up to six links.
  final List<NdsFooterGroup> groups;
  final NdsFooterContact? contact;
  final String contactHeading;
  final List<NdsSocialLink> social;
  final String? socialLabel;

  /// Privacy policy, cookie settings, accessibility statement, terms of use
  /// and freedom of information.
  final List<NdsFooterLink> legal;

  /// One line, such as "© 2026 Organisation name". No "All rights reserved".
  final String copyright;

  /// Caps the content width, centred. Null uses the full width.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final margin = theme.layout.gridMargin;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 768;
        final pad = wide ? NdsSpacing.s800 : NdsSpacing.s600;
        final gap = wide ? NdsSpacing.s600 : NdsSpacing.s400;
        Widget inner(List<Widget> rows) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[if (i > 0) SizedBox(height: gap), rows[i]],
                ],
              ),
            ),
          ),
        );
        Widget band(List<Widget> rows, Color color) => Container(
          padding: EdgeInsets.symmetric(vertical: pad),
          decoration: BoxDecoration(
            color: color,
            border: Border(top: BorderSide(color: c.borderDefault)),
          ),
          child: inner(rows),
        );

        final parts = _Parts(this, wide, gap);
        final Widget result = switch (layout) {
          NdsFooterLayout.columns => band([
            parts.identityRow(),
            if (groups.isNotEmpty || contact != null) parts.body(),
            parts.legal(),
          ], c.surfaceSubtle),
          NdsFooterLayout.split => band([parts.splitBody(), parts.legal()], c.surfaceSubtle),
          NdsFooterLayout.compact => band([parts.identityRow(), parts.legal(top: NdsSpacing.s400)], c.surfaceSubtle),
          NdsFooterLayout.twoTone => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              band([parts.twoToneBody()], c.surfaceSubtle),
              band([parts.identityRow(), parts.legal(border: false)], c.surfaceMuted),
            ],
          ),
        };
        return Semantics(container: true, explicitChildNodes: true, child: result);
      },
    );
  }
}

class _Parts {
  _Parts(this.f, this.wide, this.gap);

  final NdsFooter f;
  final bool wide;
  final double gap;

  Widget identity() => _FooterIdentity(footer: f);

  Widget socialRow({bool withLabel = true}) {
    if (f.social.isEmpty) return const SizedBox.shrink();
    return _FooterSocial(links: f.social, label: withLabel ? f.socialLabel : null);
  }

  Widget identityRow() {
    if (wide) {
      return Row(
        children: [
          Expanded(
            child: Align(alignment: AlignmentDirectional.centerStart, child: identity()),
          ),
          if (f.social.isNotEmpty) ...[const SizedBox(width: NdsSpacing.s300), socialRow()],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        identity(),
        if (f.social.isNotEmpty) ...[const SizedBox(height: NdsSpacing.s300), socialRow()],
      ],
    );
  }

  Widget groups(int columns) => _Grid(
    columns: columns,
    children: [for (final g in f.groups) _FooterGroup(group: g)],
  );

  Widget contact({bool showHeading = true}) =>
      _FooterContactView(contact: f.contact!, heading: f.contactHeading, showHeading: showHeading);

  Widget body() {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (f.groups.isNotEmpty) groups(2),
          if (f.groups.isNotEmpty && f.contact != null) SizedBox(height: gap),
          if (f.contact != null) contact(),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (f.groups.isNotEmpty) Expanded(child: groups(3)),
          if (f.groups.isNotEmpty && f.contact != null) SizedBox(width: gap),
          if (f.contact != null) SizedBox(width: constraints.maxWidth * 0.25 - NdsSpacing.s300, child: contact()),
        ],
      ),
    );
  }

  Widget splitBody() {
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        identity(),
        if (f.parentName != null) ...[const SizedBox(height: NdsSpacing.s100), _FooterParent(footer: f)],
        if (f.contact != null) ...[const SizedBox(height: NdsSpacing.s300), contact(showHeading: false)],
        if (f.social.isNotEmpty) ...[const SizedBox(height: NdsSpacing.s300), socialRow(withLabel: false)],
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          about,
          if (f.groups.isNotEmpty) ...[SizedBox(height: gap), groups(2)],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: constraints.maxWidth * 0.43, child: about),
          const SizedBox(width: NdsSpacing.s800),
          if (f.groups.isNotEmpty) Expanded(child: groups(3)),
        ],
      ),
    );
  }

  Widget twoToneBody() {
    final cells = [if (f.contact != null) contact(), for (final g in f.groups) _FooterGroup(group: g)];
    if (wide) return _Grid(columns: 4, columnGap: NdsSpacing.s400, children: cells);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (f.contact != null) contact(),
        if (f.contact != null && f.groups.isNotEmpty) SizedBox(height: gap),
        if (f.groups.isNotEmpty) groups(2),
      ],
    );
  }

  Widget legal({double? top, bool border = true}) =>
      _FooterLegal(footer: f, top: border ? (top ?? gap) : 0, border: border);
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children, this.columnGap = NdsSpacing.s400});

  final int columns;
  final List<Widget> children;
  final double columnGap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (i > 0) rows.add(const SizedBox(height: NdsSpacing.s300));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: columnGap),
              Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink()),
            ],
          ],
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _FooterIdentity extends StatelessWidget {
  const _FooterIdentity({required this.footer});

  final NdsFooter footer;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final full = footer.prefix == null ? footer.name : '${footer.prefix} ${footer.name}';
    return NdsPressable(
      onPressed: footer.onHome,
      isLink: true,
      semanticLabel: '$full, home',
      excludeChildSemantics: true,
      mouseCursor: footer.onHome == null ? MouseCursor.defer : null,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (footer.logo != null) ...[
              SizedBox(
                width: NdsSpacing.s500,
                child: FittedBox(fit: BoxFit.contain, child: footer.logo),
              ),
              const SizedBox(width: NdsSpacing.s150),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (footer.prefix != null)
                    Text(footer.prefix!.toUpperCase(), style: t.utilityOverline.copyWith(color: c.textSecondary)),
                  Text(
                    footer.name,
                    style: t.titleSmall.copyWith(
                      color: c.textPrimary,
                      decoration: s.hovered ? TextDecoration.underline : null,
                      decorationColor: c.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterParent extends StatelessWidget {
  const _FooterParent({required this.footer});

  final NdsFooter footer;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text('${footer.parentText} ', style: theme.typography.bodySmall.copyWith(color: theme.colors.textSecondary)),
        NdsLink(label: footer.parentName!, onPressed: footer.onParent, size: NdsLinkSize.sm),
      ],
    );
  }
}

class _FooterSocial extends StatelessWidget {
  const _FooterSocial({required this.links, this.label});

  final List<NdsSocialLink> links;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Wrap(
      spacing: NdsSpacing.s150,
      runSpacing: NdsSpacing.s100,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (label != null) Text(label!, style: theme.typography.bodySmall.copyWith(color: c.textSecondary)),
        Wrap(
          spacing: NdsSpacing.s100,
          runSpacing: NdsSpacing.s100,
          children: [
            for (final link in links)
              NdsPressable(
                onPressed: link.onPressed,
                isLink: true,
                semanticLabel: link.semanticLabel ?? link.platform.displayName,
                excludeChildSemantics: true,
                builder: (context, s) => NdsFocusRing(
                  visible: s.focusVisible,
                  child: NdsAnimatedBox(
                    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: s.hovered ? c.surfaceMuted : c.surfaceCanvas,
                      border: Border.all(color: c.borderDefault),
                      borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
                    ),
                    child: NdsIcon(link.platform.icon, color: c.textPrimary),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FooterHeading extends StatelessWidget {
  const _FooterHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: theme.typography.utilityOverline.copyWith(color: theme.colors.textSecondary),
      ),
    );
  }
}

class _FooterLinkView extends StatelessWidget {
  const _FooterLinkView({required this.link});

  final NdsFooterLink link;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return NdsPressable(
      onPressed: link.onPressed,
      isLink: true,
      semanticLabel: link.label,
      excludeChildSemantics: true,
      behavior: HitTestBehavior.translucent,
      builder: (context, s) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          widthFactor: 1,
          alignment: AlignmentDirectional.centerStart,
          child: NdsFocusRing(
            visible: s.focusVisible,
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
            child: Text(
              link.label,
              style: theme.typography.labelLarge.copyWith(
                color: c.textPrimary,
                decoration: s.hovered ? TextDecoration.underline : null,
                decorationColor: c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterGroup extends StatelessWidget {
  const _FooterGroup({required this.group});

  final NdsFooterGroup group;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _FooterHeading(group.heading),
        for (final link in group.links) _FooterLinkView(link: link),
      ],
    );
  }
}

class _FooterContactView extends StatelessWidget {
  const _FooterContactView({required this.contact, required this.heading, required this.showHeading});

  final NdsFooterContact contact;
  final String heading;
  final bool showHeading;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final label = theme.font(t.labelMedium.copyWith(fontWeight: FontWeight.w600)).copyWith(color: c.textPrimary);
    final value = t.bodySmall.copyWith(color: c.textSecondary);

    Widget item(NdsIconData icon, String title, List<Widget> body) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NdsSpacing.s025),
          child: NdsIcon(icon, color: c.textPrimary),
        ),
        const SizedBox(width: NdsSpacing.s150),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: label),
              for (final b in body) ...[const SizedBox(height: NdsSpacing.s025), b],
            ],
          ),
        ),
      ],
    );
    Widget valueLink(String text, VoidCallback? onPressed) => NdsPressable(
      onPressed: onPressed,
      isLink: true,
      semanticLabel: text,
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
        child: Text(
          text,
          style: value.copyWith(
            decoration: s.hovered ? TextDecoration.underline : null,
            decorationColor: c.textSecondary,
          ),
        ),
      ),
    );

    final items = [
      if (contact.email != null) item(NdsIcons.mail, 'Email', [valueLink(contact.email!, contact.onEmail)]),
      if (contact.phone != null) item(NdsIcons.phone, 'Phone', [valueLink(contact.phone!, contact.onPhone)]),
      if (contact.address != null)
        item(NdsIcons.mapPin, 'Address', [
          if (contact.region != null) Text(contact.region!, style: value),
          Text(contact.address!, style: value),
        ]),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showHeading) ...[_FooterHeading(heading), const SizedBox(height: NdsSpacing.s100)],
        if (!showHeading) Semantics(header: true, label: heading, child: const SizedBox.shrink()),
        for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: NdsSpacing.s200), items[i]],
      ],
    );
  }
}

class _FooterLegal extends StatelessWidget {
  const _FooterLegal({required this.footer, required this.top, required this.border});

  final NdsFooter footer;
  final double top;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: EdgeInsets.only(top: top),
      decoration: border
          ? BoxDecoration(
              border: Border(top: BorderSide(color: c.borderDefault)),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: NdsSpacing.s300,
            runSpacing: NdsSpacing.s100,
            children: [for (final link in footer.legal) _FooterLinkView(link: link)],
          ),
          const SizedBox(height: NdsSpacing.s200),
          Text(
            footer.copyright,
            textAlign: TextAlign.center,
            style: theme.typography.bodySmall.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
