import 'package:example/common/editor/customizer_panel.dart';
import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/components.dart';
import 'package:example/docs/docs.dart';
import 'package:example/docs/foundations.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

final List<DocGroup> allGroups = [
  ...foundationGroups,
  DocGroup(title: 'Components', pages: const []),
  ...componentGroups,
];

ComponentDoc? docForRoute(String? name) {
  final slug = switch (name) {
    null || '/' || '' => 'introduction',
    final name => name.replaceFirst('/', ''),
  };
  return allGroups.expand((g) => g.pages).where((p) => p.slug == slug).firstOrNull;
}

/// Pages swap in place, so the shell does not appear to move.
Route<void> docsRoute(RouteSettings settings) {
  final doc = docForRoute(settings.name) ?? introductionDoc;
  return PageRouteBuilder<void>(
    settings: settings,
    transitionDuration: .zero,
    reverseTransitionDuration: .zero,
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
    final wide = theme.layout.device == .desktop;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final page = ComponentDocPage(key: ValueKey(widget.doc.slug), doc: widget.doc);
    final sidebar = _Sidebar(
      current: widget.doc.slug,
      onSelect: _go,
      // The top bar has no room for Customise on narrow screens, so the menu
      // always offers it there.
      onCustomise: wide
          ? null
          : () {
              setState(() => _menuOpen = false);
              editor.toggle();
            },
    );

    Widget site = ColoredBox(
      color: c.surfaceCanvas,
      child: Column(
        children: [
          const NdsBanner.siteWide(
            message:
                'An unofficial Flutter port of the Nigerian Design System. '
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
                    crossAxisAlignment: .stretch,
                    children: [
                      SizedBox(width: 272, child: sidebar),
                      Container(width: NdsBorderWidth.thin, color: c.borderDivider),
                      Expanded(child: page),
                    ],
                  )
                : Stack(
                    children: [
                      Positioned.fill(
                        child: ExcludeFocus(excluding: _menuOpen, child: page),
                      ),
                      if (_menuOpen)
                        Positioned.fill(
                          child: ColoredBox(color: c.surfaceCanvas, child: sidebar),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );

    final frame = switch (editor.config.device) {
      .mobile => 390.0,
      .tablet => 834.0,
      _ => null,
    };
    if (frame != null) {
      site = ColoredBox(
        color: c.surfaceContainer,
        child: Center(
          child: Container(
            width: frame,
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: c.borderDefault),
                end: BorderSide(color: c.borderDefault),
              ),
            ),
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
      crossAxisAlignment: .stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeFocus(excluding: editor.open && !docked, child: site),
              ),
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

  /// Below this much room (after text scaling) the badge and Customise
  /// don't fit beside the title and Menu; Customise moves into the menu.
  static const double _compactBelow = 480;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      return _bar(context, compact: showMenu && box.maxWidth / scale < _compactBelow);
    },
  );

  Widget _bar(BuildContext context, {required bool compact}) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return Container(
      height: theme.layout.navHeight,
      padding: .symmetric(horizontal: theme.layout.isMobile ? NdsSpacing.s200 : NdsSpacing.s400),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: Border(
          bottom: BorderSide(color: c.staticNaijaGreen, width: NdsSpacing.s050),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.staticNaijaGreen, borderRadius: const .all(.circular(NdsRadius.r050))),
            alignment: .center,
            child: NdsIcon(NdsIcons.shieldCheck, size: 20, color: c.textWhite),
          ),
          const SizedBox(width: NdsSpacing.s150),
          Flexible(
            child: Text(
              'Nigerian Design System',
              maxLines: 1,
              overflow: .ellipsis,
              style: t.titleSmall.copyWith(color: c.textPrimary),
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: NdsSpacing.s100),
            const NdsBadge(label: 'Flutter', variant: .success),
          ],
          const Spacer(),
          if (!compact) ...[
            NdsButton(label: 'Customise', size: .sm, variant: editorOpen ? .secondary : .tertiary, onPressed: onEditor),
            const SizedBox(width: NdsSpacing.s100),
          ],
          if (showMenu)
            NdsButton(
              label: menuOpen ? 'Close' : 'Menu',
              size: .sm,
              variant: .tertiary,
              leadingIcon: menuOpen ? NdsIcons.close : NdsIcons.menu,
              onPressed: onMenu,
            ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatefulWidget {
  const _Sidebar({required this.current, required this.onSelect, this.onCustomise});

  final String current;
  final ValueChanged<ComponentDoc> onSelect;

  /// Shows a Customise button at the top of the menu.
  final VoidCallback? onCustomise;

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
        padding: const .symmetric(vertical: NdsSpacing.s300, horizontal: NdsSpacing.s200),
        children: [
          if (widget.onCustomise case final onCustomise?)
            Padding(
              padding: const .symmetric(horizontal: NdsSpacing.s150),
              child: NdsButton(
                label: 'Customise the theme',
                variant: .secondary,
                fullWidth: true,
                onPressed: onCustomise,
              ),
            ),
          for (final group in allGroups) ...[
            Padding(
              padding: const .fromLTRB(NdsSpacing.s150, NdsSpacing.s200, NdsSpacing.s150, NdsSpacing.s100),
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
                      padding: const .symmetric(horizontal: NdsSpacing.s150),
                      alignment: .centerStart,
                      decoration: BoxDecoration(
                        color: switch ((selected, s.hovered)) {
                          (true, _) => c.primary.subtle,
                          (_, true) => c.surfaceMuted,
                          _ => null,
                        },
                        borderRadius: const .all(.circular(NdsRadius.r050)),
                      ),
                      child: Text(
                        page.title,
                        style: (selected ? t.labelMediumEmphasized : t.labelMediumRegular).copyWith(
                          color: selected ? c.brand900 : c.textPrimary,
                        ),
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
