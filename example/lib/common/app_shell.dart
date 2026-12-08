import 'package:example/common/editor/customizer_panel.dart';
import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/components.dart';
import 'package:example/docs/docs.dart';
import 'package:example/docs/foundations.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

final List<DocGroup> allGroups = [...foundationGroups, DocGroup(title: 'Components', pages: const []), ...componentGroups];

ComponentDoc? docForRoute(String? name) {
  final slug = (name == null || name == '/' || name.isEmpty) ? 'introduction' : name.replaceFirst('/', '');
  for (final g in allGroups) {
    for (final p in g.pages) {
      if (p.slug == slug) return p;
    }
  }
  return null;
}

/// Pages swap in place, so the shell does not appear to move.
Route<void> docsRoute(RouteSettings settings) {
  final doc = docForRoute(settings.name) ?? introductionDoc;
  return PageRouteBuilder<void>(
    settings: settings,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    maintainState: false,
    pageBuilder: (context, _, _) => AppShell(doc: doc),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.doc});

  final ComponentDoc doc;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _menuOpen = false;

  void _go(ComponentDoc doc) {
    setState(() => _menuOpen = false);
    if (doc.slug == widget.doc.slug) return;
    Navigator.of(context).pushNamed(doc.slug == 'introduction' ? '/' : '/${doc.slug}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final editor = EditorScope.of(context);
    final wide = theme.layout.device == NdsDevice.desktop;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final page = ComponentDocPage(key: ValueKey(widget.doc.slug), doc: widget.doc);
    final sidebar = _Sidebar(current: widget.doc.slug, onSelect: _go);

    Widget site = ColoredBox(
      color: c.surfaceCanvas,
      child: Column(
        children: [
          const NdsBanner.siteWide(
            message: 'An unofficial Flutter port of the Nigerian Design System. '
                'Not affiliated with the Federal Government of Nigeria.',
          ),
          _Header(
            showMenu: !wide,
            menuOpen: _menuOpen,
            onMenu: () => setState(() => _menuOpen = !_menuOpen),
            editorOpen: editor.open,
            onEditor: editor.toggle,
          ),
          Expanded(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: 272, child: sidebar),
                      Container(width: NdsBorderWidth.thin, color: c.borderDivider),
                      Expanded(child: page),
                    ],
                  )
                : Stack(
                    children: [
                      Positioned.fill(child: ExcludeFocus(excluding: _menuOpen, child: page)),
                      if (_menuOpen) Positioned.fill(child: ColoredBox(color: c.surfaceCanvas, child: sidebar)),
                    ],
                  ),
          ),
        ],
      ),
    );

    final frame = switch (editor.config.device) {
      NdsDevice.mobile => 390.0,
      NdsDevice.tablet => 834.0,
      _ => null,
    };
    if (frame != null) {
      site = ColoredBox(
        color: c.surfaceContainer,
        child: Center(
          child: Container(
            width: frame,
            decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: c.borderDefault), end: BorderSide(color: c.borderDefault))),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: Size(frame, MediaQuery.sizeOf(context).height)),
              child: site,
            ),
          ),
        ),
      );
    }

    final docked = windowWidth >= 700;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: ExcludeFocus(excluding: editor.open && !docked, child: site)),
              if (editor.open && !docked) const Positioned.fill(child: CustomizerPanel()),
            ],
          ),
        ),
        if (editor.open && docked) const SizedBox(width: CustomizerPanel.width, child: CustomizerPanel()),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.showMenu,
    required this.menuOpen,
    required this.onMenu,
    required this.editorOpen,
    required this.onEditor,
  });

  final bool showMenu;
  final bool menuOpen;
  final VoidCallback onMenu;
  final bool editorOpen;
  final VoidCallback onEditor;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return Container(
      height: theme.layout.navHeight,
      padding: EdgeInsets.symmetric(horizontal: theme.layout.isMobile ? NdsSpacing.s200 : NdsSpacing.s400),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: Border(bottom: BorderSide(color: c.staticNaijaGreen, width: NdsSpacing.s050)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.staticNaijaGreen, borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050))),
            alignment: Alignment.center,
            child: NdsIcon(NdsIcons.shieldCheck, size: 20, color: c.textWhite),
          ),
          const SizedBox(width: NdsSpacing.s150),
          Flexible(
            child: Text(
              'Nigerian Design System',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.titleSmall.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(width: NdsSpacing.s100),
          const NdsBadge(label: 'Flutter', variant: NdsBadgeVariant.success),
          const Spacer(),
          NdsButton(
            label: 'Customise',
            size: NdsButtonSize.sm,
            variant: editorOpen ? NdsButtonVariant.secondary : NdsButtonVariant.tertiary,
            onPressed: onEditor,
          ),
          const SizedBox(width: NdsSpacing.s100),
          if (showMenu)
            NdsButton(
              label: menuOpen ? 'Close' : 'Menu',
              size: NdsButtonSize.sm,
              variant: NdsButtonVariant.tertiary,
              leadingIcon: menuOpen ? NdsIcons.close : NdsIcons.menu,
              onPressed: onMenu,
            ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatefulWidget {
  const _Sidebar({required this.current, required this.onSelect});

  final String current;
  final ValueChanged<ComponentDoc> onSelect;

  @override
  State<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<_Sidebar> {
  static double _offset = 0;
  late final ScrollController _scroll = ScrollController(initialScrollOffset: _offset);

  @override
  void dispose() {
    _offset = _scroll.hasClients ? _scroll.offset : _offset;
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return Semantics(
      container: true,
      label: 'Documentation',
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s300, horizontal: NdsSpacing.s200),
        children: [
          for (final group in allGroups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(NdsSpacing.s150, NdsSpacing.s200, NdsSpacing.s150, NdsSpacing.s100),
              child: Text(
                group.title.toUpperCase(),
                style: (group.pages.isEmpty ? t.labelMediumEmphasized : t.utilityOverline).copyWith(
                  color: group.pages.isEmpty ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            for (final page in group.pages)
              NdsPressable(
                onPressed: () => widget.onSelect(page),
                selected: page.slug == widget.current,
                isLink: true,
                semanticLabel: page.title,
                excludeChildSemantics: true,
                builder: (context, s) {
                  final selected = page.slug == widget.current;
                  return NdsFocusRing(
                    visible: s.focusVisible,
                    inset: true,
                    child: Container(
                      height: NdsSpacing.s500,
                      padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: selected
                            ? c.primary.subtle
                            : s.hovered
                                ? c.surfaceMuted
                                : null,
                        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
                      ),
                      child: Text(
                        page.title,
                        style: (selected ? t.labelMediumEmphasized : t.labelMediumRegular)
                            .copyWith(color: selected ? c.brand900 : c.textPrimary),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}
