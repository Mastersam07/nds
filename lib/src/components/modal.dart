import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'button.dart';

enum NdsModalType {
  /// Asks for a decision; has footer buttons.
  dialog,

  /// Gives a notice.
  alert,
}

/// The modal panel: header with title and close, body, and footer actions.
///
/// Show it with [showNdsModal]. The main action names what it does, such as
/// "Submit". Never "OK".
///
/// Escape closes it: it calls [onClose] when set, and otherwise pops the
/// dialog route it sits in.
///
/// Design guidance: https://www.design.gov.ng/components/modal/
class NdsModal extends StatelessWidget {
  const NdsModal({
    super.key,
    this.type = .dialog,
    this.title,
    this.semanticLabel,
    this.message,
    this.content,
    this.confirmLabel = 'Agree',
    this.onConfirm,
    this.cancelLabel = 'Disagree',
    this.onCancel,
    this.showCancel = true,
    this.onClose,
    this.closeLabel = 'Close',
  }) : assert(title != null || semanticLabel != null, 'Give a title, or a semanticLabel when the title is hidden.');

  final NdsModalType type;
  final String? title;

  /// Names the modal when there is no visible title.
  final String? semanticLabel;
  final String? message;
  final Widget? content;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String cancelLabel;
  final VoidCallback? onCancel;
  final bool showCancel;
  final VoidCallback? onClose;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final mobile = theme.layout.isMobile;
    final isDialog = type == .dialog;

    final close = switch (onClose) {
      final onClose? => NdsPressable(
        onPressed: onClose,
        semanticLabel: closeLabel,
        excludeChildSemantics: true,
        builder: (context, s) => NdsFocusRing(
          visible: s.focusVisible,
          child: SizedBox.square(
            dimension: NdsSpacing.s300,
            child: Center(child: NdsIcon(NdsIcons.close, color: c.textPrimary)),
          ),
        ),
      ),
      null => null,
    };

    final buttons = <Widget>[
      if (isDialog && showCancel)
        NdsButton(label: cancelLabel, variant: .tertiary, fullWidth: mobile, onPressed: onCancel ?? onClose),
      if (isDialog || onConfirm != null) NdsButton(label: confirmLabel, fullWidth: mobile, onPressed: onConfirm),
    ];

    final body = SingleChildScrollView(
      padding: .fromLTRB(NdsSpacing.s200, 0, NdsSpacing.s200, buttons.isEmpty ? NdsSpacing.s200 : 0),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          if (message case final message?) Text(message, style: t.bodySmall.copyWith(color: c.textSecondary)),
          if (message != null && content != null) const SizedBox(height: 10),
          if (content case final content?) content,
        ],
      ),
    );

    final panel = LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedHeight;
        return Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: title ?? semanticLabel,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: mobile ? 300 : 414),
            child: Container(
              decoration: BoxDecoration(
                color: c.surfaceCanvas,
                borderRadius: const .all(.circular(NdsRadius.r100)),
                border: .all(color: c.borderSubtle),
              ),
              clipBehavior: .antiAlias,
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  Padding(
                    padding: .fromSTEB(
                      NdsSpacing.s200,
                      NdsSpacing.s200,
                      NdsSpacing.s100,
                      title == null ? NdsSpacing.s100 : NdsSpacing.s150,
                    ),
                    child: Row(
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: switch (title) {
                            final title? => Semantics(
                              header: true,
                              child: Text(title, style: t.titleMedium.copyWith(color: c.textPrimary)),
                            ),
                            null => const SizedBox.shrink(),
                          },
                        ),
                        if (close case final close?) ...[const SizedBox(width: NdsSpacing.s300), close],
                      ],
                    ),
                  ),
                  if (bounded) Flexible(child: body) else body,
                  if (buttons.isNotEmpty)
                    Padding(
                      padding: const .all(NdsSpacing.s200),
                      child: mobile
                          ? Row(
                              children: [
                                for (final (i, button) in buttons.indexed) ...[
                                  if (i > 0) const SizedBox(width: NdsSpacing.s200),
                                  Expanded(child: button),
                                ],
                              ],
                            )
                          : Wrap(
                              alignment: .end,
                              spacing: NdsSpacing.s200,
                              runSpacing: NdsSpacing.s200,
                              children: buttons,
                            ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    return Shortcuts(
      shortcuts: _escape,
      child: Actions(actions: {DismissIntent: _CloseAction(context, onClose)}, child: panel),
    );
  }
}

const _escape = <ShortcutActivator, Intent>{SingleActivator(.escape): DismissIntent()};

/// Escape: [onClose] when set, else pops the dialog route around [context].
///
/// Off for an inline modal with no [onClose], so Escape carries on upwards.
class _CloseAction extends Action<DismissIntent> {
  _CloseAction(this.context, this.onClose);

  final BuildContext context;
  final VoidCallback? onClose;

  @override
  bool isEnabled(DismissIntent intent) => onClose != null || ModalRoute.of(context) is PopupRoute;

  @override
  void invoke(DismissIntent intent) => switch (onClose) {
    final onClose? => onClose(),
    null => Navigator.of(context).pop(),
  };
}

/// Shows [builder]'s modal over a 50% black scrim.
///
/// Focus moves to the first control in the modal. Escape always closes the
/// topmost modal: an [NdsModal] calls its `onClose`, anything else is popped
/// with null. A tap on the scrim closes it only when [dismissible], which is
/// off by default as NDS asks, so a stray tap cannot lose someone's work.
Future<T?> showNdsModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = false,
  String barrierLabel = 'Close',
}) {
  final theme = NdsTheme.of(context);
  return showGeneralDialog<T>(
    context: context,
    // Flutter ties the route's own Escape to this; _ModalFocus handles Escape.
    barrierDismissible: dismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.colors.scrim,
    transitionDuration: ndsDuration(context, NdsMotion.normal),
    pageBuilder: (context, animation, secondary) => _ModalFocus(
      child: SafeArea(
        child: Center(
          child: Padding(padding: const .all(NdsSpacing.s200), child: builder(context)),
        ),
      ),
    ),
    transitionBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: Tween(begin: 0.97, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

/// Moves focus into a modal route as it opens and closes it on Escape.
class _ModalFocus extends StatefulWidget {
  const _ModalFocus({required this.child});

  final Widget child;

  @override
  State<_ModalFocus> createState() => _ModalFocusState();
}

class _ModalFocusState extends State<_ModalFocus> {
  final _node = FocusNode(debugLabel: 'NdsModal', skipTraversal: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = FocusTraversalGroup.maybeOf(context)?.findFirstFocus(_node, ignoreCurrentFocus: true);
      final target = switch (first) {
        final first? when first != _node && first.ancestors.contains(_node) => first,
        _ => _node,
      };
      target.requestFocus();
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: _escape,
    child: Actions(
      actions: {DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => Navigator.of(context).pop())},
      child: Focus(focusNode: _node, child: widget.child),
    ),
  );
}
