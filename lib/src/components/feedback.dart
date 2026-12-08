import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';
import '../foundation/icon.dart';
import '../foundation/icon_data.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'link.dart';

enum NdsAlertLayout {
  standard,

  /// 8px padding, for one-line messages.
  compact,
}

/// A message about the screen or form people are on: an 8px status strip,
/// tinted panel, optional title, message, reference number, links and action.
///
/// Design guidance: https://www.design.gov.ng/components/alert/
class NdsAlert extends StatelessWidget {
  const NdsAlert({
    super.key,
    this.status = .info,
    this.layout = .standard,
    this.title,
    this.message,
    this.reference,
    this.links = const [],
    this.action,
  });

  final NdsStatus status;
  final NdsAlertLayout layout;
  final String? title;

  /// One or two sentences. Say what to do next.
  final String? message;

  /// Reference number, shown large.
  final String? reference;
  final List<NdsAlertLink> links;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final sc = c.status(status);
    final compact = layout == .compact;
    final gap = compact ? NdsSpacing.s050 : NdsSpacing.s100;
    final children = <Widget>[
      if (title case final title?)
        Semantics(
          header: true,
          child: Text(title, style: t.bodyMediumEmphasized.copyWith(color: c.textPrimary)),
        ),
      if (message case final message?) Text(message, style: t.bodySmall.copyWith(color: c.textPrimary)),
      if (reference case final reference?) Text(reference, style: t.titleMedium.copyWith(color: c.textPrimary)),
      if (links.isNotEmpty)
        Column(
          crossAxisAlignment: .start,
          children: [
            for (var i = 0; i < links.length; i++) ...[
              if (i > 0) const SizedBox(height: NdsSpacing.s050),
              NdsLink(label: links[i].label, onPressed: links[i].onPressed, color: c.textPrimary),
            ],
          ],
        ),
      if (action case final action?) action,
    ];
    final urgent = status == .error || status == .warning;
    return Semantics(
      container: true,
      liveRegion: urgent,
      child: ClipRRect(
        borderRadius: const .all(.circular(NdsRadius.r050)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: .stretch,
            children: [
              SizedBox(
                width: NdsSpacing.s100,
                child: ColoredBox(color: sc.surface),
              ),
              Expanded(
                child: Container(
                  padding: .all(compact ? NdsSpacing.s100 : NdsSpacing.s200),
                  decoration: BoxDecoration(
                    color: sc.background,
                    border: BorderDirectional(
                      top: BorderSide(color: sc.border),
                      end: BorderSide(color: sc.border),
                      bottom: BorderSide(color: sc.border),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisSize: .min,
                    children: [
                      for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NdsAlertLink {
  const NdsAlertLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

enum NdsBadgeVariant { neutral, info, success, warning, error }

/// Compact label for status, category or count.
///
/// Design guidance: https://www.design.gov.ng/components/badge/
class NdsBadge extends StatelessWidget {
  const NdsBadge({super.key, required String this.label, this.variant = .neutral, this.icon})
    : count = null,
      countLabel = null,
      onRemove = null,
      removeLabel = null;

  /// Removes a filter. [removeLabel] names the action, such as
  /// "Remove Lagos filter".
  const NdsBadge.dismissible({
    super.key,
    required String this.label,
    required VoidCallback this.onRemove,
    required String this.removeLabel,
    this.variant = .neutral,
  }) : icon = null,
       count = null,
       countLabel = null;

  /// A number. [countLabel] says what it counts, for screen readers.
  const NdsBadge.numeric({super.key, required int this.count, required String this.countLabel, this.variant = .neutral})
    : label = null,
      icon = null,
      onRemove = null,
      removeLabel = null;

  final String? label;
  final NdsBadgeVariant variant;
  final NdsIconData? icon;
  final int? count;
  final String? countLabel;
  final VoidCallback? onRemove;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final (Color bg, Color border, Color fg) = switch (variant) {
      .neutral => (c.tertiary.base, c.tertiary.border, c.textSecondary),
      .info => (c.info.background, c.info.border, c.info.surface),
      .success => (c.success.background, c.success.border, c.success.surface),
      .warning => (c.warning.background, c.warning.border, c.warning.surface),
      .error => (c.error.background, c.error.border, c.error.surface),
    };
    final style = theme.typography.labelSmall.copyWith(color: fg);
    final EdgeInsetsGeometry padding;
    if (count != null) {
      padding = const .all(NdsSpacing.s050);
    } else if (onRemove != null) {
      padding = const EdgeInsetsDirectional.only(start: NdsSpacing.s100, end: NdsSpacing.s050);
    } else if (icon != null) {
      padding = const .fromSTEB(NdsSpacing.s050, NdsSpacing.s050, NdsSpacing.s100, NdsSpacing.s050);
    } else {
      padding = const .symmetric(horizontal: NdsSpacing.s100, vertical: NdsSpacing.s050);
    }
    final content = Row(
      mainAxisSize: .min,
      children: [
        if (icon case final icon?) ...[
          NdsIcon(icon, size: NdsIconSize.sm, color: fg),
          const SizedBox(width: NdsSpacing.s025),
        ],
        if (count != null)
          Semantics(
            label: '$count $countLabel',
            excludeSemantics: true,
            child: Text('$count', style: style),
          )
        else
          Flexible(
            child: Text(label!, style: style, maxLines: 1, overflow: .ellipsis),
          ),
        if (onRemove != null) ...[
          const SizedBox(width: NdsSpacing.s050),
          NdsPressable(
            onPressed: onRemove,
            semanticLabel: removeLabel,
            excludeChildSemantics: true,
            builder: (context, s) => NdsFocusRing(
              visible: s.focusVisible,
              borderRadius: const .all(.circular(NdsRadius.r025)),
              child: SizedBox.square(
                dimension: NdsSpacing.s300,
                child: Center(
                  child: NdsIcon(NdsIcons.close, size: NdsIconSize.sm, color: fg),
                ),
              ),
            ),
          ),
        ],
      ],
    );
    return Container(
      constraints: BoxConstraints(minHeight: NdsSpacing.s300, minWidth: count != null ? NdsSpacing.s300 : 0),
      padding: onRemove != null ? (padding as EdgeInsetsDirectional).copyWith(top: 0, bottom: 0) : padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const .all(.circular(NdsRadius.r050)),
        border: .all(color: border),
      ),
      child: content,
    );
  }
}

enum NdsBannerType { siteWide, official }

/// Official-site or site-wide announcement bar at the top of a screen.
///
/// Design guidance: https://www.design.gov.ng/components/banner/
class NdsBanner extends StatelessWidget {
  const NdsBanner.siteWide({
    super.key,
    required String this.message,
    this.linkText,
    this.onLink,
    this.onDismiss,
    this.dismissLabel = 'Dismiss announcement',
  }) : type = NdsBannerType.siteWide,
       knowText = 'How you know',
       onKnow = null,
       officialText = '';

  const NdsBanner.official({
    super.key,
    this.officialText = 'An official website of the Federal Republic of Nigeria',
    this.knowText = 'How you know',
    this.onKnow,
  }) : type = NdsBannerType.official,
       message = null,
       linkText = null,
       onLink = null,
       onDismiss = null,
       dismissLabel = '';

  final NdsBannerType type;
  final String? message;
  final String? linkText;
  final VoidCallback? onLink;
  final VoidCallback? onDismiss;
  final String dismissLabel;
  final String officialText;
  final String knowText;
  final VoidCallback? onKnow;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final wide = theme.layout.isWide;

    if (type == .official) {
      final style = (wide ? t.labelMedium : t.labelSmall).copyWith(color: c.textPrimary);
      return Container(
        width: .infinity,
        color: c.surfaceContainer,
        padding: .symmetric(vertical: NdsSpacing.s100, horizontal: wide ? NdsSpacing.s500 : NdsSpacing.s200),
        child: Wrap(
          crossAxisAlignment: .center,
          spacing: NdsSpacing.s100,
          runSpacing: NdsSpacing.s050,
          children: [
            NdsIcon(NdsIcons.shieldCheck, size: NdsSpacing.s200, color: c.staticNaijaGreen),
            Text(officialText, style: style),
            if (onKnow != null)
              NdsPressable(
                onPressed: onKnow,
                isLink: true,
                builder: (context, s) => NdsFocusRing(
                  visible: s.focusVisible,
                  borderRadius: const .all(.circular(NdsRadius.r025)),
                  child: Text(
                    knowText,
                    style: style.copyWith(
                      color: c.primary.base,
                      decoration: .underline,
                      decorationColor: c.primary.base,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final white = c.textWhite;
    final messageStyle = t.bodySmallEmphasized.copyWith(color: white);
    return Semantics(
      container: true,
      child: Container(
        width: .infinity,
        color: c.staticNaijaGreen,
        padding: wide
            ? const .symmetric(vertical: NdsSpacing.s075, horizontal: NdsSpacing.s200)
            : const .fromSTEB(NdsSpacing.s200, NdsSpacing.s150, NdsSpacing.s100, NdsSpacing.s150),
        child: Row(
          crossAxisAlignment: .center,
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: .center,
                spacing: NdsSpacing.s100,
                runSpacing: NdsSpacing.s025,
                children: [
                  Text(message!, style: messageStyle),
                  if (linkText case final linkText?)
                    NdsPressable(
                      onPressed: onLink,
                      isLink: true,
                      builder: (context, s) => NdsFocusRing(
                        visible: s.focusVisible,
                        color: white,
                        gapColor: c.staticNaijaGreen,
                        borderRadius: const .all(.circular(NdsRadius.r025)),
                        child: Text(
                          linkText,
                          style: messageStyle.copyWith(
                            decoration: .underline,
                            decorationColor: white,
                            decorationThickness: s.hovered ? 2 : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (onDismiss != null) ...[
              const SizedBox(width: NdsSpacing.s200),
              NdsPressable(
                onPressed: onDismiss,
                semanticLabel: dismissLabel,
                excludeChildSemantics: true,
                builder: (context, s) => NdsFocusRing(
                  visible: s.focusVisible,
                  color: white,
                  gapColor: c.staticNaijaGreen,
                  borderRadius: const .all(.circular(NdsRadius.r025)),
                  child: Container(
                    width: NdsSpacing.s400,
                    height: NdsSpacing.s400,
                    decoration: BoxDecoration(
                      color: s.hovered ? white.withValues(alpha: 0.12) : null,
                      borderRadius: const .all(.circular(NdsRadius.r025)),
                    ),
                    alignment: .center,
                    child: NdsIcon(NdsIcons.close, size: NdsSpacing.s300, color: white),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
