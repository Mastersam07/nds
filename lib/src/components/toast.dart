import 'dart:async';

import 'package:flutter/widgets.dart';

import '../forms/groups.dart';
import '../foundation/colors.dart';
import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

/// A short, temporary message that confirms an action or reports a change.
///
/// Design guidance: https://www.design.gov.ng/components/toast/
class NdsToast extends StatelessWidget {
  const NdsToast({
    super.key,
    this.status = NdsStatus.info,
    this.title,
    required this.message,
    this.onClose,
    this.closeLabel = 'Close',
  });

  final NdsStatus status;
  final String? title;
  final String message;
  final VoidCallback? onClose;
  final String closeLabel;

  /// Shows a toast from the nearest [NdsToastHost] (provided by [NdsApp]).
  static void show(
    BuildContext context, {
    NdsStatus status = NdsStatus.info,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 5),
  }) {
    NdsToastHost.of(context).show(status: status, title: title, message: message, duration: duration);
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final Widget leading = switch (status) {
      NdsStatus.error => const Padding(
          padding: EdgeInsets.only(top: NdsSpacing.s050),
          child: NdsErrorDisc(size: NdsIconSize.sm),
        ),
      NdsStatus.info => NdsIcon(NdsIcons.info, color: c.info.surface),
      NdsStatus.success => NdsIcon(NdsIcons.success, color: c.success.surface),
      NdsStatus.warning => NdsIcon(NdsIcons.warning, color: c.warning.surface),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: NdsSpacing.s300, horizontal: NdsSpacing.s150),
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
            border: Border.all(color: c.borderSubtle),
            boxShadow: [
              BoxShadow(color: c.staticBlack.withValues(alpha: 0.02), offset: const Offset(0, 2), blurRadius: 4, spreadRadius: -1),
              BoxShadow(color: c.staticBlack.withValues(alpha: 0.05), offset: const Offset(0, 5), blurRadius: 13, spreadRadius: -5),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: NdsSpacing.s300,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: NdsSpacing.s025, top: NdsSpacing.s025),
                  child: Align(alignment: AlignmentDirectional.topStart, child: leading),
                ),
              ),
              const SizedBox(width: NdsSpacing.s150),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) ...[
                      Text(title!, style: t.labelMedium.copyWith(color: c.textPrimary)),
                      const SizedBox(height: NdsSpacing.s050),
                    ],
                    Text(message, style: t.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (onClose != null) ...[
                const SizedBox(width: NdsSpacing.s150),
                NdsPressable(
                  onPressed: onClose,
                  semanticLabel: closeLabel,
                  excludeChildSemantics: true,
                  builder: (context, s) => NdsFocusRing(
                    visible: s.focusVisible,
                    borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
                    child: Container(
                      width: NdsSpacing.s300,
                      height: NdsSpacing.s300,
                      decoration: BoxDecoration(
                        color: s.hovered ? c.surfaceMuted : null,
                        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r025)),
                      ),
                      alignment: Alignment.center,
                      child: NdsIcon(NdsIcons.close, color: c.textPrimary),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ToastEntry {
  _ToastEntry(this.id, this.status, this.title, this.message);

  final int id;
  final NdsStatus status;
  final String? title;
  final String message;
  Timer? timer;
}

/// Shows toasts above the app: bottom-centre on phones, bottom-right on
/// wider screens. Newest at the bottom; at most three at once.
class NdsToastHost extends StatefulWidget {
  const NdsToastHost({super.key, required this.child});

  final Widget child;

  static NdsToastHostState of(BuildContext context) {
    final state = context.findAncestorStateOfType<NdsToastHostState>();
    assert(state != null, 'No NdsToastHost found. NdsApp adds one for you.');
    return state!;
  }

  @override
  State<NdsToastHost> createState() => NdsToastHostState();
}

class NdsToastHostState extends State<NdsToastHost> {
  final List<_ToastEntry> _toasts = [];
  int _next = 0;

  void show({
    NdsStatus status = NdsStatus.info,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 5),
  }) {
    final entry = _ToastEntry(_next++, status, title, message);
    entry.timer = Timer(duration, () => dismiss(entry.id));
    setState(() {
      _toasts.add(entry);
      while (_toasts.length > 3) {
        _toasts.removeAt(0).timer?.cancel();
      }
    });
  }

  void dismiss(int id) {
    if (!mounted) return;
    setState(() {
      _toasts.removeWhere((e) {
        if (e.id != id) return false;
        e.timer?.cancel();
        return true;
      });
    });
  }

  @override
  void dispose() {
    for (final e in _toasts) {
      e.timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final wide = theme.layout.isWide;
    final duration = ndsDuration(context, NdsMotion.normal);
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: wide ? null : 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(NdsSpacing.s200),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: wide ? CrossAxisAlignment.end : CrossAxisAlignment.center,
                children: [
                  for (final e in _toasts)
                    Padding(
                      key: ValueKey(e.id),
                      padding: const EdgeInsets.only(top: NdsSpacing.s100),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        builder: (context, v, child) => Opacity(
                          opacity: v,
                          child: Transform.translate(offset: Offset(0, (1 - v) * 12), child: child),
                        ),
                        child: NdsToast(
                          status: e.status,
                          title: e.title,
                          message: e.message,
                          onClose: () => dismiss(e.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
