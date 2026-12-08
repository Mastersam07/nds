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
/// Design guidance: https://www.design.gov.ng/components/modal/
class NdsModal extends StatelessWidget {
  const NdsModal({
    super.key,
    this.type = NdsModalType.dialog,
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
    final isDialog = type == NdsModalType.dialog;

    final close = onClose == null
        ? null
        : NdsPressable(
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
          );

    final buttons = <Widget>[
      if (isDialog && showCancel)
        NdsButton(
          label: cancelLabel,
          variant: NdsButtonVariant.tertiary,
          fullWidth: mobile,
          onPressed: onCancel ?? onClose,
        ),
      if (isDialog || onConfirm != null) NdsButton(label: confirmLabel, fullWidth: mobile, onPressed: onConfirm),
    ];

    final body = SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    NdsSpacing.s200,
                    0,
                    NdsSpacing.s200,
                    buttons.isEmpty ? NdsSpacing.s200 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message != null) Text(message!, style: t.bodySmall.copyWith(color: c.textSecondary)),
                      if (message != null && content != null) const SizedBox(height: 10),
                      if (content != null) content!,
                    ],
                  ),
                );

    return LayoutBuilder(builder: (context, constraints) {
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
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r100)),
            border: Border.all(color: c.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  NdsSpacing.s200,
                  NdsSpacing.s200,
                  NdsSpacing.s100,
                  title == null ? NdsSpacing.s100 : NdsSpacing.s150,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              header: true,
                              child: Text(title!, style: t.titleMedium.copyWith(color: c.textPrimary)),
                            ),
                    ),
                    if (close != null) ...[const SizedBox(width: NdsSpacing.s300), close],
                  ],
                ),
              ),
              if (bounded) Flexible(child: body) else body,
              if (buttons.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(NdsSpacing.s200),
                  child: mobile
                      ? Row(
                          children: [
                            for (var i = 0; i < buttons.length; i++) ...[
                              if (i > 0) const SizedBox(width: NdsSpacing.s200),
                              Expanded(child: buttons[i]),
                            ],
                          ],
                        )
                      : Wrap(
                          alignment: WrapAlignment.end,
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
    });
  }
}

/// Shows [builder]'s modal over a 50% black scrim. Escape and a tap on the
/// scrim close it when [dismissible].
Future<T?> showNdsModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
  String barrierLabel = 'Close',
}) {
  final theme = NdsTheme.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: barrierLabel,
    barrierColor: theme.colors.scrim,
    transitionDuration: ndsDuration(context, NdsMotion.normal),
    pageBuilder: (context, animation, secondary) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(NdsSpacing.s200),
          child: builder(context),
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
