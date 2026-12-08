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
import 'lockup.dart';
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
    this.subMenuType = .list,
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

/// The site masthead: the [lockup], optional search, primary navigation and
/// an optional ReportGov button.
///
/// Desktop shows the navigation inline. Phones show a Menu button and a
/// search button, and open the navigation under the header. Escape closes
/// the menu and returns focus to the Menu button. Put the official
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
    this.mobileMenu = .drillDown,
    this.loading = false,
    this.brandRule = false,
    this.navLabel = 'Main',
    this.menuLabel = 'Menu',
    this.closeLabel = 'Close',
    this.searchLabel = 'Search',
    this.backLabel = 'Back',
    this.backSemanticLabel,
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

  /// Shows grey placeholders while the site's identity and menu load. An
  /// [NdsLockup] with a coat of arms keeps its arms and divider; only the
  /// name lines become placeholders.
  final bool loading;

  /// The 4px Naija Green line under the header. Off by default: NDS 1.2.0
  /// hides it and marks the current section on the navigation's bottom edge
  /// instead.
  final bool brandRule;
  final String navLabel;
  final String menuLabel;
  final String closeLabel;
  final String searchLabel;
  final String backLabel;

  /// The accessible name of the Back row in a drill-down menu, given the
  /// section's name. Defaults to "[backLabel] from Services": pass this when
  /// translating.
  final String Function(String section)? backSemanticLabel;

  @override
  State<NdsHeader> createState() => _NdsHeaderState();
}

class _NdsHeaderState extends State<NdsHeader> {
  int? _openIndex;
  bool _menuOpen = false;
  bool _searchOpen = false;
  int? _drillIndex;
  final Set<int> _expanded = {};
  final FocusNode _menuButton = FocusNode(debugLabel: 'NdsHeader menu');
  final FocusNode _backRow = FocusNode(debugLabel: 'NdsHeader back');
  final FocusNode _mobileMenuNode = FocusNode(debugLabel: 'NdsHeader mobile menu', canRequestFocus: false);
  final Map<int, FocusNode> _sectionRows = {};

  FocusNode _sectionRow(int i) => _sectionRows.putIfAbsent(i, () => FocusNode(debugLabel: 'NdsHeader section $i'));

  @override
  void dispose() {
    _menuButton.dispose();
    _backRow.dispose();
    _mobileMenuNode.dispose();
    for (final node in _sectionRows.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// Focuses [node] after this frame, once the row it belongs to is built.
  void _focusLater(FocusNode node) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && node.context != null) node.requestFocus();
  });

  void _go(VoidCallback? action) {
    // A link in the mobile menu closes it: keep focus in the header.
    if (_mobileMenuNode.hasFocus) _focusLater(_menuButton);
    setState(() {
      _openIndex = null;
      _menuOpen = false;
      _drillIndex = null;
      _expanded.clear();
    });
    action?.call();
  }

  void _closeMenu() {
    setState(() {
      _menuOpen = false;
      _drillIndex = null;
      _expanded.clear();
    });
    _menuButton.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final mobile = (widget.device ?? theme.device) == .mobile;
    final divider = Container(height: NdsBorderWidth.thin, color: c.borderSubtle);
    final rows = switch ((widget.loading, mobile)) {
      (true, _) => _loading(context, mobile),
      (false, true) => _mobile(context),
      (false, false) => _desktop(context),
    };
    final menuShown = !widget.loading && mobile && _menuOpen;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.loading ? 'Loading' : null,
      child: CallbackShortcuts(
        bindings: {if (menuShown) const SingleActivator(.escape): _closeMenu},
        child: ColoredBox(
          color: c.surfaceCanvas,
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              NdsContainer(child: rows.identity),
              divider,
              NdsContainer(child: rows.nav),
              divider,
              if (widget.onSearch case final onSearch? when !widget.loading && mobile && _searchOpen) ...[
                Padding(
                  padding: const .symmetric(vertical: NdsSpacing.s150),
                  child: NdsContainer(
                    child: NdsSearchField(placeholder: widget.searchPlaceholder, onSubmitted: onSearch),
                  ),
                ),
                divider,
              ],
              if (menuShown) _mobileMenu(context),
              if (widget.brandRule) Container(height: NdsSpacing.s050, color: c.staticNaijaGreen),
            ],
          ),
        ),
      ),
    );
  }

  ({Widget identity, Widget nav}) _desktop(BuildContext context) {
    final search = widget.onSearch;
    final identity = Padding(
      padding: const .symmetric(vertical: NdsSpacing.s200),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final searchWidth = (constraints.maxWidth * 0.3).clamp(160.0, 320.0);
          return Row(
            children: [
              Expanded(
                child: Align(alignment: .centerStart, child: widget.lockup),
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
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: Semantics(
              label: widget.navLabel,
              explicitChildNodes: true,
              child: SingleChildScrollView(
                scrollDirection: .horizontal,
                child: Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    for (final (i, item) in widget.navigation.indexed)
                      _DesktopItem(
                        item: item,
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
                variant: .special,
                size: .sm,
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
      padding: const .symmetric(vertical: NdsSpacing.s150),
      child: Align(alignment: .centerStart, child: widget.lockup),
    );
    final menu = NdsPressable(
      onPressed: () => setState(() {
        _menuOpen = !_menuOpen;
        _searchOpen = false;
        _drillIndex = null;
      }),
      focusNode: _menuButton,
      expanded: _menuOpen,
      semanticLabel: _menuOpen ? widget.closeLabel : widget.menuLabel,
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: .min,
            children: [
              NdsIcon(_menuOpen ? NdsIcons.close : NdsIcons.menu, size: NdsIconSize.sm, color: c.textPrimary),
              const SizedBox(width: NdsSpacing.s100),
              Text(
                _menuOpen ? widget.closeLabel : widget.menuLabel,
                style: t.labelLarge.copyWith(
                  color: c.textPrimary,
                  decoration: s.hovered ? .underline : null,
                  decorationColor: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final nav = Padding(
      padding: const .symmetric(vertical: NdsSpacing.s100),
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
                    border: .all(color: c.borderDefault),
                    borderRadius: const .all(.circular(NdsRadius.r050)),
                  ),
                  alignment: .center,
                  child: NdsIcon(NdsIcons.search, size: NdsIconSize.sm, color: c.textPrimary),
                ),
              ),
            ),
          if (widget.onReportGov != null) ...[
            const SizedBox(width: NdsSpacing.s150),
            NdsButton(label: widget.reportGovLabel, variant: .special, size: .sm, onPressed: widget.onReportGov),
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
    final rows = switch ((widget.mobileMenu, _drillIndex)) {
      (.drillDown, final drill?) => [
        _MobileRow(
          label: widget.backLabel,
          semanticLabel:
              widget.backSemanticLabel?.call(items[drill].label) ?? '${widget.backLabel} from ${items[drill].label}',
          focusNode: _backRow,
          leading: RotatedBox(quarterTurns: 1, child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm)),
          onPressed: () {
            setState(() => _drillIndex = null);
            _focusLater(_sectionRow(drill));
          },
        ),
        _MobileGroupLabel(items[drill].subMenuHeading ?? items[drill].label),
        for (final link in items[drill].links) _MobileRow(label: link.label, onPressed: () => _go(link.onPressed)),
      ],
      _ => [
        for (final (i, item) in items.indexed) ...[
          _MobileRow(
            label: item.label,
            focusNode: _sectionRow(i),
            current: item.current,
            trailing: switch ((item.hasSubMenu, widget.mobileMenu)) {
              (false, _) => null,
              (true, .drillDown) => RotatedBox(quarterTurns: 3, child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm)),
              (true, .dropdown) => AnimatedRotation(
                turns: _expanded.contains(i) ? 0.5 : 0,
                duration: ndsDuration(context, NdsMotion.normal),
                child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm),
              ),
            },
            expanded: item.hasSubMenu && widget.mobileMenu == .dropdown ? _expanded.contains(i) : null,
            onPressed: !item.hasSubMenu
                ? () => _go(item.onPressed)
                : () {
                    setState(() {
                      if (widget.mobileMenu == .drillDown) {
                        _drillIndex = i;
                      } else if (!_expanded.remove(i)) {
                        _expanded.add(i);
                      }
                    });
                    if (widget.mobileMenu == .drillDown) _focusLater(_backRow);
                  },
          ),
          if (widget.mobileMenu == .dropdown && _expanded.contains(i)) _MobileSublinks(links: item.links, onGo: _go),
        ],
      ],
    };
    return Focus(
      focusNode: _mobileMenuNode,
      skipTraversal: true,
      includeSemantics: false,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceCanvas),
        child: Column(crossAxisAlignment: .stretch, mainAxisSize: .min, children: rows),
      ),
    );
  }

  ({Widget identity, Widget nav}) _loading(BuildContext context, bool mobile) {
    final c = NdsTheme.of(context).colors;
    Widget bone(double width, double height, {double radius = NdsRadius.r025}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: .all(.circular(radius))),
    );
    final coatSize = mobile ? const Size(47, 40) : const Size(66, 56);
    // NDS keeps the lockup's coat of arms and divider while loading: only the
    // name lines become placeholders. Other lockups keep a grey box.
    final mark = switch (widget.lockup) {
      NdsLockup(type: .ministry || .agency || .logoWithName, :final coatOfArms?) => [
        SizedBox.fromSize(
          size: coatSize,
          child: FittedBox(fit: .contain, child: coatOfArms),
        ),
        SizedBox(width: mobile ? NdsSpacing.s150 : NdsSpacing.s200),
        Container(width: NdsBorderWidth.thin, height: mobile ? 36 : 48, color: c.borderDivider),
        SizedBox(width: mobile ? NdsSpacing.s150 : NdsSpacing.s200),
      ],
      _ => [bone(coatSize.width, coatSize.height), const SizedBox(width: NdsSpacing.s200)],
    };
    final identity = Padding(
      padding: .symmetric(vertical: mobile ? NdsSpacing.s150 : NdsSpacing.s200),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ExcludeSemantics(
              child: Row(mainAxisSize: .min, children: mark),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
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
                clipBehavior: .hardEdge,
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
          borderRadius: .zero,
          child: NdsAnimatedBox(
            padding: const .symmetric(horizontal: NdsSpacing.s200),
            alignment: .center,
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
              mainAxisSize: .min,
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
    final rich = item.subMenuType == .rich;
    return Container(
      width: 280,
      padding: rich ? const .all(NdsSpacing.s200) : .zero,
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: .all(color: c.borderSubtle),
        borderRadius: const .all(.circular(NdsRadius.r050)),
        boxShadow: [
          BoxShadow(color: c.borderSubtle, offset: const Offset(0, NdsSpacing.s050), blurRadius: NdsSpacing.s200),
        ],
      ),
      clipBehavior: .antiAlias,
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          if (item.subMenuHeading case final heading? when rich) ...[
            Semantics(
              header: true,
              child: Text(heading, style: t.labelMediumEmphasized.copyWith(color: c.textSecondary)),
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
                borderRadius: rich ? const .all(.circular(NdsRadius.r025)) : .zero,
                child: Container(
                  constraints: BoxConstraints(minHeight: rich ? 0 : NdsSpacing.s500),
                  padding: rich
                      ? const .symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s100)
                      : const .symmetric(horizontal: NdsSpacing.s200),
                  alignment: .centerStart,
                  decoration: BoxDecoration(
                    color: s.hovered ? c.tertiary.hover : null,
                    borderRadius: rich ? const .all(.circular(NdsRadius.r025)) : null,
                  ),
                  child: rich
                      ? Column(
                          crossAxisAlignment: .start,
                          mainAxisSize: .min,
                          children: [
                            Text(
                              link.label,
                              style: theme
                                  .font(t.bodyMedium.copyWith(fontWeight: .w600))
                                  .copyWith(color: c.textPrimary),
                            ),
                            if (link.description case final description?) ...[
                              const SizedBox(height: NdsSpacing.s050),
                              Text(description, style: t.bodySmall.copyWith(color: c.textSecondary)),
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
    this.semanticLabel,
    this.focusNode,
    this.current = false,
    this.leading,
    this.trailing,
    this.expanded,
  });

  final String label;
  final String? semanticLabel;
  final FocusNode? focusNode;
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
      focusNode: focusNode,
      isLink: trailing == null && leading == null,
      expanded: expanded,
      selected: current ? true : null,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        inset: true,
        borderRadius: .zero,
        child: Container(
          constraints: const BoxConstraints(minHeight: NdsSpacing.s600),
          padding: const .fromLTRB(NdsSpacing.s150, NdsSpacing.s150, NdsSpacing.s200, NdsSpacing.s150),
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
                if (leading case final leading?) ...[leading, const SizedBox(width: NdsSpacing.s100)],
                Expanded(
                  child: Text(label, style: theme.typography.labelLarge.copyWith(color: fg)),
                ),
                if (trailing case final trailing?) ...[const SizedBox(width: NdsSpacing.s150), trailing],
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
      padding: const .fromLTRB(NdsSpacing.s200, NdsSpacing.s200, NdsSpacing.s200, NdsSpacing.s100),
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
      padding: const .fromLTRB(NdsSpacing.s200 + NdsSpacing.s300, NdsSpacing.s100, NdsSpacing.s200, NdsSpacing.s200),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          for (final link in links)
            NdsPressable(
              onPressed: () => onGo(link.onPressed),
              isLink: true,
              semanticLabel: link.label,
              excludeChildSemantics: true,
              builder: (context, s) => NdsFocusRing(
                visible: s.focusVisible,
                borderRadius: const .all(.circular(NdsRadius.r025)),
                child: Padding(
                  padding: const .symmetric(vertical: NdsSpacing.s100),
                  child: Text(
                    link.label,
                    style: theme.typography.bodyMedium.copyWith(
                      color: c.textPrimary,
                      decoration: s.hovered ? .underline : null,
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
