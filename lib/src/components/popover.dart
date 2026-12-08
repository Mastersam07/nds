import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A panel that floats under an anchor, for menus that must not push the
/// page down: the header's submenus and the language switcher.
///
/// Tapping outside the anchor and the panel, or pressing Escape, calls
/// [onClose]. Not exported: components use it internally.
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

  @override
  void initState() {
    super.initState();
    // The portal stays shown; the overlay child is empty while closed, so
    // opening and closing never call into the portal during a build.
    _portal.show();
  }

  void _close() {
    if (widget.open) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final escape = <ShortcutActivator, VoidCallback>{const SingleActivator(LogicalKeyboardKey.escape): _close};
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) {
        if (!widget.open) return const SizedBox.shrink();
        return CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: widget.alignEnd ? Alignment.bottomRight : Alignment.bottomLeft,
          followerAnchor: widget.alignEnd ? Alignment.topRight : Alignment.topLeft,
          offset: Offset(0, widget.gap),
          child: Align(
            alignment: widget.alignEnd ? Alignment.topRight : Alignment.topLeft,
            child: TapRegion(
              groupId: _group,
              onTapOutside: (_) => _close(),
              child: CallbackShortcuts(bindings: escape, child: widget.panel),
            ),
          ),
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: TapRegion(
          groupId: _group,
          child: CallbackShortcuts(bindings: escape, child: widget.anchor),
        ),
      ),
    );
  }
}
