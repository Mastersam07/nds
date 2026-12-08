import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'link.dart';

/// A phone number, email address or other value people can act on.
class NdsContactLink {
  const NdsContactLink({required this.label, required this.onPressed, this.semanticLabel});

  final String label;

  /// Open the dialler, mail app or map, for example with `url_launcher`.
  final VoidCallback? onPressed;
  final String? semanticLabel;
}

/// One address among several, such as an office in each state.
class NdsContactEntry {
  const NdsContactEntry({required this.region, required this.text});

  /// The state or city, like "Lagos".
  final String region;

  /// The address. Use `\n` for line breaks.
  final String text;
}

/// One row of an [NdsContactBlock]: an icon, a label and its value.
///
/// Give exactly one of [text], [links] or [entries].
class NdsContactItem {
  const NdsContactItem({
    required this.icon,
    required this.label,
    this.text,
    this.links = const [],
    this.entries = const [],
  });

  /// An email address that opens the mail app.
  NdsContactItem.email(String address, {VoidCallback? onPressed, String label = 'Email'})
    : this(
        icon: NdsIcons.mail,
        label: label,
        links: [NdsContactLink(label: address, onPressed: onPressed)],
      );

  /// One or more phone numbers, shown on one line separated by commas.
  NdsContactItem.phone(List<NdsContactLink> numbers, {String label = 'Phone'})
    : this(icon: NdsIcons.phone, label: label, links: numbers);

  /// One address, or one per office.
  NdsContactItem.address(List<NdsContactEntry> offices, {String label = 'Address'})
    : this(icon: NdsIcons.mapPin, label: label, entries: offices);

  /// When people can call or visit. Use `\n` for line breaks.
  NdsContactItem.hours(String hours, {String label = 'Opening hours'})
    : this(icon: NdsIcons.clock, label: label, text: hours);

  final NdsIconData icon;
  final String label;
  final String? text;
  final List<NdsContactLink> links;
  final List<NdsContactEntry> entries;
}

enum NdsContactBlockType {
  /// Row labels and large links. Up to 400px wide.
  full,

  /// Labels for screen readers only, smaller text and medium links. Up to
  /// 320px wide, for footers and sidebars.
  compact,
}

/// The organisation's email, phone, address and opening hours in one block.
///
/// For general enquiries, not a named person.
///
/// Design guidance: https://www.design.gov.ng/components/contact-block/
class NdsContactBlock extends StatelessWidget {
  const NdsContactBlock({super.key, required this.items, this.heading = 'Contact us', this.type = .full});

  final List<NdsContactItem> items;

  /// Null leaves the heading out, when the page already has one.
  final String? heading;
  final NdsContactBlockType type;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final compact = type == .compact;
    final textStyle = (compact ? t.bodySmall : t.bodyMedium).copyWith(color: c.textPrimary);
    final linkSize = compact ? NdsLinkSize.md : NdsLinkSize.lg;

    Widget item(NdsContactItem item) {
      final Widget value = switch (item) {
        NdsContactItem(:final text?) => Text(text, style: textStyle),
        NdsContactItem(:final links) when links.isNotEmpty => Wrap(
          crossAxisAlignment: .end,
          children: [
            for (final (i, link) in links.indexed) ...[
              Semantics(
                label: link.semanticLabel,
                child: NdsLink(label: link.label, onPressed: link.onPressed, size: linkSize),
              ),
              if (i < links.length - 1) Text(', ', style: textStyle),
            ],
          ],
        ),
        NdsContactItem(:final entries) => Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            for (final (i, entry) in entries.indexed)
              Container(
                padding: .only(
                  top: i == 0 ? 0 : NdsSpacing.s150,
                  bottom: i == entries.length - 1 ? 0 : NdsSpacing.s150,
                ),
                decoration: i == entries.length - 1
                    ? null
                    : BoxDecoration(
                        border: Border(bottom: BorderSide(color: c.borderSubtle)),
                      ),
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Text(
                      entry.region,
                      style: (i == 0 ? t.labelSmallRegular : t.labelMediumRegular).copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: NdsSpacing.s025),
                    Text(entry.text, style: textStyle),
                  ],
                ),
              ),
          ],
        ),
      };
      final labelGap = item.entries.isNotEmpty ? NdsSpacing.s150 : NdsSpacing.s050;
      return Semantics(
        container: true,
        child: Row(
          crossAxisAlignment: .start,
          children: [
            Padding(
              padding: .only(top: compact ? NdsSpacing.s025 : NdsSpacing.s050),
              child: NdsIcon(item.icon, size: NdsIconSize.sm, color: c.textPrimary),
            ),
            SizedBox(width: compact ? NdsSpacing.s100 : NdsSpacing.s150),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  if (compact)
                    Semantics(label: item.label, child: const SizedBox.shrink())
                  else ...[
                    Text(item.label, style: t.labelMediumEmphasized.copyWith(color: c.textSecondary)),
                    SizedBox(height: labelGap),
                  ],
                  value,
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compact ? 320 : 400),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          if (heading case final heading?) ...[
            Semantics(
              header: true,
              child: Text(heading, style: (compact ? t.titleSmall : t.titleMedium).copyWith(color: c.textPrimary)),
            ),
            SizedBox(height: compact ? NdsSpacing.s200 : NdsSpacing.s300),
          ],
          for (final (i, entry) in items.indexed) ...[
            if (i > 0) SizedBox(height: compact ? NdsSpacing.s150 : NdsSpacing.s200),
            item(entry),
          ],
        ],
      ),
    );
  }
}

enum NdsMapEmbedState {
  /// The app's map widget, such as one from `google_maps_flutter`.
  interactive,

  /// A map image. The whole frame opens the directions.
  static,

  /// While the map loads.
  loading,

  /// The map failed, or map cookies were declined: points people to the
  /// written address and the directions link.
  unavailable,
}

/// A map frame and a directions link. Keep the written address on the
/// screen too: the map supports it, it never replaces it.
///
/// The package draws the frame and states; the map itself comes from your
/// app through [map]. An interactive map stays out of the Tab order, so the
/// keyboard moves straight on to the directions link.
///
/// Design guidance: https://www.design.gov.ng/patterns/office-location/
class NdsMapEmbed extends StatelessWidget {
  const NdsMapEmbed({
    super.key,
    required this.title,
    required this.onDirections,
    this.state = .interactive,
    this.map,
    this.directionsLabel = 'Get directions in Google Maps',
    this.directionsSemanticLabel = ' (opens in your maps app)',
    this.loadingText = 'Loading map…',
    this.unavailableTitle = 'The map could not be loaded',
    this.unavailableHint = 'Use the address and the directions link instead.',
  }) : assert(
         map != null || state == .loading || state == .unavailable,
         'Interactive and static maps need a map widget.',
       );

  /// Names the place, like "Map showing the ministry, Abuja".
  final String title;

  /// Opens directions in a maps app.
  final VoidCallback? onDirections;
  final NdsMapEmbedState state;
  final Widget? map;
  final String directionsLabel;

  /// Hidden text read after [directionsLabel], and after [title] on a static
  /// map: says the link leaves the app.
  final String directionsSemanticLabel;
  final String loadingText;
  final String unavailableTitle;
  final String unavailableHint;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    const radius = BorderRadius.all(.circular(NdsRadius.r100));
    final height = theme.layout.isMobile ? 240.0 : 400.0;
    final decoration = BoxDecoration(
      color: c.surfaceSubtle,
      border: .all(color: c.borderDefault),
      borderRadius: radius,
    );

    final frame = switch (state) {
      .interactive => Semantics(
        label: title,
        child: Container(
          height: height,
          decoration: decoration,
          clipBehavior: .antiAlias,
          child: switch (map) {
            final map? => ExcludeFocus(child: map),
            null => null,
          },
        ),
      ),
      .static => NdsPressable(
        onPressed: onDirections,
        isLink: true,
        semanticLabel: '$title$directionsSemanticLabel',
        excludeChildSemantics: true,
        builder: (context, s) => NdsFocusRing(
          visible: s.focusVisible,
          borderRadius: radius,
          child: Container(
            height: height,
            decoration: decoration,
            clipBehavior: .antiAlias,
            child: SizedBox.expand(
              child: FittedBox(fit: .cover, clipBehavior: .hardEdge, child: map),
            ),
          ),
        ),
      ),
      .loading => Container(
        height: height,
        decoration: decoration,
        padding: const .all(NdsSpacing.s200),
        alignment: .center,
        child: Semantics(
          liveRegion: true,
          child: Text(loadingText, style: t.bodySmall.copyWith(color: c.textSecondary)),
        ),
      ),
      .unavailable => Container(
        height: height,
        decoration: decoration,
        padding: const .all(NdsSpacing.s200),
        alignment: .center,
        child: Semantics(
          liveRegion: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 288),
            child: Column(
              mainAxisSize: .min,
              children: [
                NdsIcon(NdsIcons.mapPin, size: NdsSpacing.s300, color: c.textSecondary),
                const SizedBox(height: NdsSpacing.s100),
                Text(
                  unavailableTitle,
                  textAlign: .center,
                  style: t.bodySmallEmphasized.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: NdsSpacing.s050),
                Text(
                  unavailableHint,
                  textAlign: .center,
                  style: t.bodySmall.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    };

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        frame,
        if (state != .loading) ...[
          const SizedBox(height: NdsSpacing.s200),
          Align(
            alignment: .centerStart,
            // One link node: the visible label, then the hidden note.
            child: MergeSemantics(
              child: Row(
                mainAxisSize: .min,
                children: [
                  Flexible(
                    child: NdsLink(
                      label: directionsLabel,
                      onPressed: onDirections,
                      trailingIcon: NdsIcons.externalLink,
                    ),
                  ),
                  Semantics(container: true, label: directionsSemanticLabel.trim(), child: const SizedBox.shrink()),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The office location pattern: the written address beside a map.
///
/// On phones the map comes first and the contact details follow; on wider
/// screens the details sit on the left.
///
/// Design guidance: https://www.design.gov.ng/patterns/office-location/
class NdsOfficeLocation extends StatelessWidget {
  const NdsOfficeLocation({super.key, required this.contact, required this.map});

  /// Usually an [NdsContactBlock] with the address and opening hours.
  final Widget contact;

  /// Usually an [NdsMapEmbed].
  final Widget map;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    if (theme.layout.isMobile) {
      return Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          map,
          const SizedBox(height: NdsSpacing.s300),
          contact,
        ],
      );
    }
    return Row(
      crossAxisAlignment: .start,
      children: [
        Flexible(child: contact),
        const SizedBox(width: NdsSpacing.s400),
        Expanded(child: map),
      ],
    );
  }
}
