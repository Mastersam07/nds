import 'package:flutter/widgets.dart';

/// A panel that floats under an anchor, for menus that must not push the
/// page down: the header's submenus and the language switcher.
///
/// Tapping outside the anchor and the panel, or pressing Escape, calls
/// [onClose]. When the panel closes while focus is inside it, focus goes back
/// to the anchor.
///
/// The panel follows the anchor in Tab order: Tab on the anchor moves into
/// the open panel, Shift+Tab on its first item goes back to the anchor, and
/// Tab past its last item closes it and moves on to whatever follows the
/// anchor. Not exported: components use it internally.
class NdsAnchoredPanel extends StatefulWidget {
  const NdsAnchoredPanel({
    super.key,
    required this.open,
    required this.onClose,
    required this.anchor,
    required this.panel,
    this.alignEnd = false,
    this.gap = 4,
  });

  final bool open;
  final VoidCallback onClose;
  final Widget anchor;
  final Widget panel;

  /// Line the panel's right edge up with the anchor's, instead of the left.
  final bool alignEnd;

  /// Space between the anchor and the panel.
  final double gap;

  @override
  State<NdsAnchoredPanel> createState() => _NdsAnchoredPanelState();
}

class _NdsAnchoredPanelState extends State<NdsAnchoredPanel> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final Object _group = Object();
  final FocusNode _anchorNode = FocusNode(debugLabel: 'NdsAnchoredPanel anchor', canRequestFocus: false);
  final FocusNode _panelNode = FocusNode(debugLabel: 'NdsAnchoredPanel panel', canRequestFocus: false);

  /// Set by Tab on the last item: after closing, focus moves past the anchor.
  bool _advanceOnClose = false;

  @override
  void initState() {
    super.initState();
    // The portal stays shown; the overlay child is empty while closed, so
    // opening and closing never call into the portal during a build.
    _portal.show();
  }

  @override
  void didUpdateWidget(NdsAnchoredPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open && !widget.open && _panelNode.hasFocus) {
      final advance = _advanceOnClose;
      // The panel's items are still mounted: move focus once they are gone.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final trigger = _trigger;
        trigger?.requestFocus();
        if (advance) trigger?.nextFocus();
      });
    }
    _advanceOnClose = false;
  }

  @override
  void dispose() {
    _anchorNode.dispose();
    _panelNode.dispose();
    super.dispose();
  }

  FocusNode? get _trigger => _anchorNode.traversalDescendants.firstOrNull;

  /// The panel's focusable items, top to bottom.
  List<FocusNode> get _items =>
      _panelNode.descendants.where((n) => n.canRequestFocus && !n.skipTraversal && n.context != null).toList()..sort(
        (a, b) => switch (a.rect.top.compareTo(b.rect.top)) {
          0 => a.rect.left.compareTo(b.rect.left),
          final order => order,
        },
      );

  void _close() {
    if (widget.open) widget.onClose();
  }

  void _enter() {
    if (_items.firstOrNull case final first?) {
      first.requestFocus();
    } else {
      _trigger?.nextFocus();
    }
  }

  void _tab({required bool forward}) {
    final items = _items;
    final index = items.indexOf(FocusManager.instance.primaryFocus ?? _panelNode);
    switch ((forward, index)) {
      case (true, final i) when i == items.length - 1:
        _advanceOnClose = true;
        _close();
      case (true, final i):
        items[i + 1].requestFocus();
      case (false, final i) when i <= 0:
        _trigger?.requestFocus();
      case (false, final i):
        items[i - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    const escapeKey = SingleActivator(.escape);
    const tabKey = SingleActivator(.tab);
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) {
        if (!widget.open) return const SizedBox.shrink();
        return CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: widget.alignEnd ? .bottomRight : .bottomLeft,
          followerAnchor: widget.alignEnd ? .topRight : .topLeft,
          offset: Offset(0, widget.gap),
          child: Align(
            alignment: widget.alignEnd ? .topRight : .topLeft,
            child: TapRegion(
              groupId: _group,
              onTapOutside: (_) => _close(),
              child: Focus(
                focusNode: _panelNode,
                skipTraversal: true,
                includeSemantics: false,
                child: CallbackShortcuts(
                  bindings: {
                    escapeKey: _close,
                    tabKey: () => _tab(forward: true),
                    const SingleActivator(.tab, shift: true): () => _tab(forward: false),
                  },
                  child: widget.panel,
                ),
              ),
            ),
          ),
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: TapRegion(
          groupId: _group,
          child: Focus(
            focusNode: _anchorNode,
            skipTraversal: true,
            includeSemantics: false,
            child: CallbackShortcuts(
              bindings: {escapeKey: _close, if (widget.open) tabKey: _enter},
              child: widget.anchor,
            ),
          ),
        ),
      ),
    );
  }
}
