import 'package:flutter/widgets.dart';

import '../forms/search_field.dart';
import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/layout.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'button.dart';
import 'content.dart';
import 'popover.dart';

/// How a navigation item's links are shown.
enum NdsSubMenuType {
  /// A simple list of links.
  list,

  /// A short heading above links that each carry a description.
  rich,
}

/// How the menu opens on phones.
enum NdsHeaderMobileMenu {
  /// Each section opens as its own panel, with a Back row.
  drillDown,

  /// Sections open in place, under their row.
  dropdown,
}

/// A link inside a navigation item's submenu.
class NdsNavLink {
  const NdsNavLink({required this.label, required this.onPressed, this.description});

  final String label;
  final VoidCallback? onPressed;

  /// One line under the label, in [NdsSubMenuType.rich] menus.
  final String? description;
}

/// A top-level section in [NdsHeader]. Give it [onPressed] to link straight
/// to a page, or [links] to open a submenu.
class NdsNavItem {
  const NdsNavItem({
    required this.label,
    this.onPressed,
    this.current = false,
    this.links = const [],
    this.subMenuType = NdsSubMenuType.list,
    this.subMenuHeading,
  });

  final String label;
  final VoidCallback? onPressed;

  /// The section the page is in: Naija Green text and a 4px bar.
  final bool current;
  final List<NdsNavLink> links;
  final NdsSubMenuType subMenuType;

  /// The heading above the links in a rich submenu.
  final String? subMenuHeading;

  bool get hasSubMenu => links.isNotEmpty;
}

/// The site masthead: the [lockup], optional search, primary navigation, an
/// optional ReportGov button and the Naija Green brand rule.
///
/// Desktop shows the navigation inline. Phones show a Menu button and a
/// search button, and open the navigation under the header. Put the official
/// [NdsBanner] above it, and one header on each screen.
///
/// Design guidance: https://www.design.gov.ng/components/header/
class NdsHeader extends StatefulWidget {
  const NdsHeader({
    super.key,
    required this.lockup,
    required this.navigation,
    this.onSearch,
    this.searchPlaceholder = 'Search website',
    this.onReportGov,
    this.reportGovLabel = 'ReportGov',
    this.tools = const [],
    this.device,
    this.mobileMenu = NdsHeaderMobileMenu.drillDown,
    this.loading = false,
    this.brandRule = true,
    this.navLabel = 'Main',
    this.menuLabel = 'Menu',
    this.closeLabel = 'Close',
    this.searchLabel = 'Search',
    this.backLabel = 'Back',
  });

  /// Usually an [NdsLockup].
  final Widget lockup;
  final List<NdsNavItem> navigation;

  /// Shows search: a field on desktop, a button that opens one on phones.
  final ValueChanged<String>? onSearch;
  final String searchPlaceholder;

  /// Shows the red ReportGov button at the end of the navigation row.
  final VoidCallback? onReportGov;
  final String reportGovLabel;

  /// Extra controls at the end of the navigation row, such as an
  /// [NdsLanguageSwitcher].
  final List<Widget> tools;

  /// Desktop or mobile layout. Null uses mobile on phones only.
  final NdsDevice? device;
  final NdsHeaderMobileMenu mobileMenu;

  /// Shows grey placeholders while the site's identity and menu load.
  final bool loading;

  /// The 4px Naija Green line under the header.
  final bool brandRule;
  final String navLabel;
  final String menuLabel;
  final String closeLabel;
  final String searchLabel;
  final String backLabel;

  @override
  State<NdsHeader> createState() => _NdsHeaderState();
}

class _NdsHeaderState extends State<NdsHeader> {
  int? _openIndex;
  bool _menuOpen = false;
  bool _searchOpen = false;
  int? _drillIndex;
  final Set<int> _expanded = {};

  void _go(VoidCallback? action) {
    setState(() {
      _openIndex = null;
      _menuOpen = false;
      _drillIndex = null;
      _expanded.clear();
    });
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final mobile = (widget.device ?? theme.device) == NdsDevice.mobile;
    final divider = Container(height: NdsBorderWidth.thin, color: c.borderSubtle);
    final rows = widget.loading
        ? _loading(context, mobile)
        : mobile
        ? _mobile(context)
        : _desktop(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.loading ? 'Loading' : null,
      child: ColoredBox(
        color: c.surfaceCanvas,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            NdsContainer(child: rows.identity),
            divider,
            NdsContainer(child: rows.nav),
            divider,
            if (!widget.loading && mobile && _searchOpen && widget.onSearch != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s150),
                child: NdsContainer(
                  child: NdsSearchField(placeholder: widget.searchPlaceholder, onSubmitted: widget.onSearch!),
                ),
              ),
              divider,
            ],
            if (!widget.loading && mobile && _menuOpen) _mobileMenu(context),
            if (widget.brandRule) Container(height: NdsSpacing.s050, color: c.staticNaijaGreen),
          ],
        ),
      ),
    );
  }

  ({Widget identity, Widget nav}) _desktop(BuildContext context) {
    final search = widget.onSearch;
    final identity = Padding(
      padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s200),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final searchWidth = (constraints.maxWidth * 0.3).clamp(160.0, 320.0);
          return Row(
            children: [
              Expanded(
                child: Align(alignment: AlignmentDirectional.centerStart, child: widget.lockup),
              ),
              if (search != null) ...[
                const SizedBox(width: NdsSpacing.s200),
                SizedBox(
                  width: searchWidth,
                  child: NdsSearchField(placeholder: widget.searchPlaceholder, onSubmitted: search),
                ),
              ],
            ],
          );
        },
      ),
    );
    final nav = SizedBox(
      height: NdsSpacing.s600,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              label: widget.navLabel,
              explicitChildNodes: true,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.navigation.length; i++)
                      _DesktopItem(
                        item: widget.navigation[i],
                        open: _openIndex == i,
                        onToggle: () => setState(() => _openIndex = _openIndex == i ? null : i),
                        onClose: () => setState(() => _openIndex = null),
                        onGo: _go,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.onReportGov != null) ...[
            const SizedBox(width: NdsSpacing.s300),
            Center(
              child: NdsButton(
                label: widget.reportGovLabel,
                variant: NdsButtonVariant.special,
                size: NdsButtonSize.sm,
                onPressed: widget.onReportGov,
              ),
            ),
          ],
          for (final tool in widget.tools) ...[const SizedBox(width: NdsSpacing.s200), Center(child: tool)],
        ],
      ),
    );
    return (identity: identity, nav: nav);
  }

  ({Widget identity, Widget nav}) _mobile(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final identity = Padding(
      padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s150),
      child: Align(alignment: AlignmentDirectional.centerStart, child: widget.lockup),
    );
    final menu = NdsPressable(
      onPressed: () => setState(() {
        _menuOpen = !_menuOpen;
        _searchOpen = false;
        _drillIndex = null;
      }),
      expanded: _menuOpen,
      semanticLabel: _menuOpen ? widget.closeLabel : widget.menuLabel,
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NdsIcon(_menuOpen ? NdsIcons.close : NdsIcons.menu, size: NdsIconSize.sm, color: c.textPrimary),
              const SizedBox(width: NdsSpacing.s100),
              Text(
                _menuOpen ? widget.closeLabel : widget.menuLabel,
                style: t.labelLarge.copyWith(
                  color: c.textPrimary,
                  decoration: s.hovered ? TextDecoration.underline : null,
                  decorationColor: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final nav = Padding(
      padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s100),
      child: Row(
        children: [
          Semantics(label: widget.navLabel, explicitChildNodes: true, child: menu),
          const Spacer(),
          if (widget.onSearch != null)
            NdsPressable(
              onPressed: () => setState(() {
                _searchOpen = !_searchOpen;
                _menuOpen = false;
              }),
              expanded: _searchOpen,
              semanticLabel: widget.searchLabel,
              excludeChildSemantics: true,
              builder: (context, s) => NdsFocusRing(
                visible: s.focusVisible,
                child: Container(
                  width: NdsSpacing.s500,
                  height: NdsSpacing.s500,
                  decoration: BoxDecoration(
                    color: s.hovered || _searchOpen ? c.surfaceMuted : c.surfaceCanvas,
                    border: Border.all(color: c.borderDefault),
                    borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
                  ),
                  alignment: Alignment.center,
                  child: NdsIcon(NdsIcons.search, size: NdsIconSize.sm, color: c.textPrimary),
                ),
              ),
            ),
          if (widget.onReportGov != null) ...[
            const SizedBox(width: NdsSpacing.s150),
            NdsButton(
              label: widget.reportGovLabel,
              variant: NdsButtonVariant.special,
              size: NdsButtonSize.sm,
              onPressed: widget.onReportGov,
            ),
          ],
          for (final tool in widget.tools) ...[const SizedBox(width: NdsSpacing.s150), tool],
        ],
      ),
    );
    return (identity: identity, nav: nav);
  }

  Widget _mobileMenu(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    final items = widget.navigation;
    final drill = _drillIndex;
    final List<Widget> rows;
    if (widget.mobileMenu == NdsHeaderMobileMenu.drillDown && drill != null) {
      final item = items[drill];
      rows = [
        _MobileRow(
          label: widget.backLabel,
          leading: RotatedBox(quarterTurns: 1, child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm)),
          onPressed: () => setState(() => _drillIndex = null),
        ),
        _MobileGroupLabel(item.subMenuHeading ?? item.label),
        for (final link in item.links) _MobileRow(label: link.label, onPressed: () => _go(link.onPressed)),
      ];
    } else {
      rows = [
        for (var i = 0; i < items.length; i++) ...[
          _MobileRow(
            label: items[i].label,
            current: items[i].current,
            trailing: !items[i].hasSubMenu
                ? null
                : widget.mobileMenu == NdsHeaderMobileMenu.drillDown
                ? RotatedBox(quarterTurns: 3, child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm))
                : AnimatedRotation(
                    turns: _expanded.contains(i) ? 0.5 : 0,
                    duration: ndsDuration(context, NdsMotion.normal),
                    child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm),
                  ),
            expanded: items[i].hasSubMenu && widget.mobileMenu == NdsHeaderMobileMenu.dropdown
                ? _expanded.contains(i)
                : null,
            onPressed: !items[i].hasSubMenu
                ? () => _go(items[i].onPressed)
                : () => setState(() {
                    if (widget.mobileMenu == NdsHeaderMobileMenu.drillDown) {
                      _drillIndex = i;
                    } else if (!_expanded.remove(i)) {
                      _expanded.add(i);
                    }
                  }),
          ),
          if (widget.mobileMenu == NdsHeaderMobileMenu.dropdown && _expanded.contains(i))
            _MobileSublinks(links: items[i].links, onGo: _go),
        ],
      ];
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surfaceCanvas),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: rows),
    );
  }

  ({Widget identity, Widget nav}) _loading(BuildContext context, bool mobile) {
    final c = NdsTheme.of(context).colors;
    Widget bone(double width, double height, {double radius = NdsRadius.r025}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.all(Radius.circular(radius))),
    );
    final identity = Padding(
      padding: EdgeInsets.symmetric(vertical: mobile ? NdsSpacing.s150 : NdsSpacing.s200),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            bone(mobile ? 47 : 66, mobile ? 40 : 56),
            const SizedBox(width: NdsSpacing.s200),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bone(112, NdsSpacing.s150),
                  const SizedBox(height: NdsSpacing.s100),
                  bone(mobile ? 176 : 288, NdsSpacing.s150),
                  const SizedBox(height: NdsSpacing.s100),
                  bone(176, NdsSpacing.s150),
                ],
              ),
            ),
            if (!mobile && widget.onSearch != null)
              bone((constraints.maxWidth * 0.3).clamp(160.0, 320.0), NdsSpacing.s500, radius: NdsRadius.r050),
          ],
        ),
      ),
    );
    const widths = [48.0, 72.0, 64.0, 128.0, 96.0, 80.0, 88.0, 56.0];
    final nav = SizedBox(
      height: NdsSpacing.s600,
      child: Row(
        children: [
          Expanded(
            child: ClipRect(
              child: Wrap(
                spacing: NdsSpacing.s200,
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final w in widths.take(mobile ? 1 : widget.navigation.length.clamp(1, widths.length)))
                    bone(w, NdsSpacing.s300, radius: NdsRadius.r100),
                ],
              ),
            ),
          ),
          if (widget.onReportGov != null) bone(88, NdsSpacing.s400, radius: NdsRadius.r050),
        ],
      ),
    );
    return (identity: identity, nav: nav);
  }
}

class _DesktopItem extends StatelessWidget {
  const _DesktopItem({
    required this.item,
    required this.open,
    required this.onToggle,
    required this.onClose,
    required this.onGo,
  });

  final NdsNavItem item;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onClose;
  final ValueChanged<VoidCallback?> onGo;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final trigger = NdsPressable(
      onPressed: item.hasSubMenu ? onToggle : () => onGo(item.onPressed),
      isLink: !item.hasSubMenu,
      expanded: item.hasSubMenu ? open : null,
      selected: item.current ? true : null,
      semanticLabel: item.label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final fg = item.current && !open ? c.primary.base : c.textPrimary;
        return NdsFocusRing(
          visible: s.focusVisible,
          inset: true,
          borderRadius: BorderRadius.zero,
          child: NdsAnimatedBox(
            padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s200),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: s.hovered || open ? c.tertiary.hover : c.surfaceCanvas,
              border: Border(
                bottom: BorderSide(
                  color: item.current && !open ? c.primary.base : c.surfaceCanvas.withValues(alpha: 0),
                  width: NdsSpacing.s050,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.label, style: t.labelLarge.copyWith(color: fg)),
                if (item.hasSubMenu) ...[
                  const SizedBox(width: NdsSpacing.s050),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: ndsDuration(context, NdsMotion.normal),
                    child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm, color: fg),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (!item.hasSubMenu) return trigger;
    return NdsAnchoredPanel(
      open: open,
      onClose: onClose,
      gap: NdsSpacing.s100,
      anchor: trigger,
      panel: _SubMenu(item: item, onGo: onGo),
    );
  }
}

class _SubMenu extends StatelessWidget {
  const _SubMenu({required this.item, required this.onGo});

  final NdsNavItem item;
  final ValueChanged<VoidCallback?> onGo;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final rich = item.subMenuType == NdsSubMenuType.rich;
    return Container(
      width: 280,
      padding: rich ? const EdgeInsets.all(NdsSpacing.s200) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: Border.all(color: c.borderSubtle),
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
        boxShadow: [
          BoxShadow(color: c.borderSubtle, offset: const Offset(0, NdsSpacing.s050), blurRadius: NdsSpacing.s200),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rich && item.subMenuHeading != null) ...[
            Semantics(
              header: true,
              child: Text(item.subMenuHeading!, style: t.labelMediumEmphasized.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: NdsSpacing.s150),
          ],
          for (final link in item.links)
            NdsPressable(
              onPressed: () => onGo(link.onPressed),
              isLink: true,
              semanticLabel: link.description == null ? link.label : '${link.label}. ${link.description}',
              excludeChildSemantics: true,
              builder: (context, s) => NdsFocusRing(
                visible: s.focusVisible,
                inset: true,
                borderRadius: rich ? const BorderRadius.all(Radius.circular(NdsRadius.r025)) : BorderRadius.zero,
                child: Container(
                  constraints: BoxConstraints(minHeight: rich ? 0 : NdsSpacing.s500),
                  padding: rich
                      ? const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s100)
                      : const EdgeInsets.symmetric(horizontal: NdsSpacing.s200),
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: s.hovered ? c.tertiary.hover : null,
                    borderRadius: rich ? const BorderRadius.all(Radius.circular(NdsRadius.r025)) : null,
                  ),
                  child: rich
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              link.label,
                              style: theme
                                  .font(t.bodyMedium.copyWith(fontWeight: FontWeight.w600))
                                  .copyWith(color: c.textPrimary),
                            ),
                            if (link.description != null) ...[
                              const SizedBox(height: NdsSpacing.s050),
                              Text(link.description!, style: t.bodySmall.copyWith(color: c.textSecondary)),
                            ],
                          ],
                        )
                      : Text(link.label, style: t.bodyMedium.copyWith(color: c.textPrimary)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MobileRow extends StatelessWidget {
  const _MobileRow({
    required this.label,
    required this.onPressed,
    this.current = false,
    this.leading,
    this.trailing,
    this.expanded,
  });

  final String label;
  final VoidCallback onPressed;
  final bool current;
  final Widget? leading;
  final Widget? trailing;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final fg = current ? c.primary.base : c.textPrimary;
    return NdsPressable(
      onPressed: onPressed,
      isLink: trailing == null && leading == null,
      expanded: expanded,
      selected: current ? true : null,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        inset: true,
        borderRadius: BorderRadius.zero,
        child: Container(
          constraints: const BoxConstraints(minHeight: NdsSpacing.s600),
          padding: const EdgeInsets.fromLTRB(NdsSpacing.s150, NdsSpacing.s150, NdsSpacing.s200, NdsSpacing.s150),
          decoration: BoxDecoration(
            color: s.hovered ? c.tertiary.hover : null,
            border: Border(
              left: BorderSide(
                color: current ? c.primary.base : c.surfaceCanvas.withValues(alpha: 0),
                width: NdsSpacing.s050,
              ),
              bottom: BorderSide(color: c.borderSubtle),
            ),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: fg),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: NdsSpacing.s100)],
                Expanded(
                  child: Text(label, style: theme.typography.labelLarge.copyWith(color: fg)),
                ),
                if (trailing != null) ...[const SizedBox(width: NdsSpacing.s150), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileGroupLabel extends StatelessWidget {
  const _MobileGroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(NdsSpacing.s200, NdsSpacing.s200, NdsSpacing.s200, NdsSpacing.s100),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.typography.labelMediumEmphasized.copyWith(color: c.textSecondary)),
      ),
    );
  }
}

class _MobileSublinks extends StatelessWidget {
  const _MobileSublinks({required this.links, required this.onGo});

  final List<NdsNavLink> links;
  final ValueChanged<VoidCallback?> onGo;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        NdsSpacing.s200 + NdsSpacing.s300,
        NdsSpacing.s100,
        NdsSpacing.s200,
        NdsSpacing.s200,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final link in links)
            NdsPressable(
              onPressed: () => onGo(link.onPressed),
              isLink: true,
              semanticLabel: link.label,
              excludeChildSemantics: true,
              builder: (context, s) => NdsFocusRing(
                visible: s.focusVisible,
                borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s100),
                  child: Text(
                    link.label,
                    style: theme.typography.bodyMedium.copyWith(
                      color: c.textPrimary,
                      decoration: s.hovered ? TextDecoration.underline : null,
                      decorationColor: c.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
