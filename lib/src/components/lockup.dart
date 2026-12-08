import 'package:flutter/widgets.dart';

import '../foundation/interaction.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

/// Which identity a site shows. It comes from the site's setup, not from
/// the page.
enum NdsLockupType {
  /// Coat of arms, divider, "FEDERAL MINISTRY OF" and the ministry name.
  ministry,

  /// Coat of arms, divider and the agency name.
  agency,

  /// Coat of arms, divider and the organisation's full logo.
  logoWithName,

  /// The organisation's seal and its name, without the coat of arms.
  sealName,

  /// The approved service logo alone.
  governmentService,
}

/// The coat of arms or the organisation's logo with its name, linking home.
///
/// It sits at the left of [NdsHeader]. The package ships no artwork: pass the
/// approved coat of arms, logo or seal as widgets, such as `Image.asset`.
/// The arms and the seal are decorative here, because the name beside them is
/// read out; for [NdsLockupType.logoWithName] and
/// [NdsLockupType.governmentService] the name lives only in [semanticLabel].
///
/// Design guidance: https://www.design.gov.ng/components/lockup/
class NdsLockup extends StatelessWidget {
  const NdsLockup({
    super.key,
    required this.type,
    required this.name,
    this.coatOfArms,
    this.logo,
    this.seal,
    this.onPressed,
    this.semanticLabel,
    this.mobile,
    this.prefix = 'Federal Ministry of',
  }) : assert(
         coatOfArms != null || type == .sealName || type == .governmentService,
         'Ministry, agency and logo-with-name lockups need the coat of arms.',
       ),
       assert(
         logo != null || (type != .logoWithName && type != .governmentService),
         'Logo-with-name and government-service lockups need a logo.',
       ),
       assert(seal != null || type != .sealName, 'Seal + name lockups need a seal.');

  final NdsLockupType type;

  /// The full official name. For ministries, leave out "Federal Ministry of":
  /// [prefix] adds it.
  final String name;
  final Widget? coatOfArms;
  final Widget? logo;
  final Widget? seal;

  /// Goes to the home page. Null shows the lockup as plain content, not a
  /// link.
  final VoidCallback? onPressed;

  /// Defaults to the full name followed by ", home", or the full name alone
  /// when [onPressed] is null.
  final String? semanticLabel;

  /// Mobile sizes: a smaller mark and a name that wraps within 249px. Null
  /// follows the screen size.
  final bool? mobile;

  /// Shown above the name on ministry lockups.
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final m = mobile ?? theme.layout.isMobile;
    // Masthead sizes are an approved exception to the type scale.
    final gap = m ? NdsSpacing.s150 : NdsSpacing.s200;
    final nameMax = switch ((type, m)) {
      (_, true) => 249.0,
      (.sealName, false) => 520.0,
      (_, false) => 440.0,
    };
    final coatSize = m ? const Size(47, 40) : const Size(66, 56);
    final dividerHeight = m ? 36.0 : 48.0;
    final nameSize = m ? 17.0 : 22.0;
    final nameLine = m ? 19.0 : 23.0;
    final tracking = m ? -0.495 : -0.66;
    final sealSize = m ? 52.0 : 72.0;
    final logoHeight = switch ((type, m)) {
      (.governmentService, true) => 40.0,
      (.governmentService, false) => 56.0,
      (_, true) => 30.0,
      (_, false) => 44.0,
    };
    final fullName = type == .ministry ? '$prefix $name' : name;

    Widget content(NdsStates s) {
      final nameStyle = theme
          .font(
            theme.typography.titleSmall.copyWith(
              fontSize: nameSize,
              height: nameLine / nameSize,
              letterSpacing: tracking,
              fontWeight: .w700,
            ),
          )
          .copyWith(
            color: c.textPrimary,
            decoration: s.hovered ? .underline : .none,
            decorationColor: c.textPrimary,
            decorationThickness: 1,
          );
      final prefixStyle = theme
          .font(theme.typography.labelSmall.copyWith(fontSize: 10, height: 12 / 10, fontWeight: .w700))
          .copyWith(color: c.textSecondary);

      Widget mark(Widget child, Size size) => SizedBox.fromSize(
        size: size,
        child: FittedBox(fit: .contain, child: child),
      );
      final divider = Container(width: NdsBorderWidth.thin, height: dividerHeight, color: c.borderDivider);
      Widget text({bool withPrefix = false}) => Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: nameMax),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              if (withPrefix) ...[
                Text(prefix.toUpperCase(), style: prefixStyle),
                const SizedBox(height: NdsSpacing.s050),
              ],
              Text(name, style: nameStyle),
            ],
          ),
        ),
      );
      Widget logoBox(Widget logo) => SizedBox(
        height: logoHeight,
        child: FittedBox(fit: .contain, alignment: .centerLeft, child: logo),
      );

      final children = switch ((type, coatOfArms, logo, seal)) {
        (.ministry, final arms?, _, _) => [
          mark(arms, coatSize),
          SizedBox(width: gap),
          divider,
          SizedBox(width: gap),
          text(withPrefix: true),
        ],
        (.agency, final arms?, _, _) => [
          mark(arms, coatSize),
          SizedBox(width: gap),
          divider,
          SizedBox(width: gap),
          text(),
        ],
        (.logoWithName, final arms?, final logo?, _) => [
          mark(arms, coatSize),
          SizedBox(width: gap),
          divider,
          SizedBox(width: gap),
          logoBox(logo),
        ],
        (.sealName, _, _, final seal?) => [mark(seal, .square(sealSize)), SizedBox(width: gap), text()],
        (.governmentService, _, final logo?, _) => [logoBox(logo)],
        (final type, _, _, _) => throw FlutterError(
          'NdsLockup: a ${type.name} lockup is missing its artwork. Ministry, agency and logo-with-name lockups '
          'need coatOfArms, logo-with-name and government-service lockups need logo, and seal + name lockups '
          'need seal.',
        ),
      };
      return NdsFocusRing(
        visible: s.focusVisible,
        borderRadius: const .all(.circular(NdsRadius.r025)),
        child: Row(mainAxisSize: .min, children: children),
      );
    }

    // Without a home link it is an image of the name, not a control.
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: semanticLabel ?? fullName,
        excludeSemantics: true,
        child: content(const NdsStates(disabled: true)),
      );
    }
    return NdsPressable(
      onPressed: onPressed,
      isLink: true,
      semanticLabel: semanticLabel ?? '$fullName, home',
      excludeChildSemantics: true,
      builder: (context, s) => content(s),
    );
  }
}
