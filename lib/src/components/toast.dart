import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../forms/groups.dart';
import '../foundation/colors.dart';
import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';

/// The hidden word a status message starts with, unless [title] already
/// starts with it.
String? _statusWord(NdsStatus status, String? title, String? override) {
  final word =
      override ??
      switch (status) {
        .error => 'Error:',
        .warning => 'Warning:',
        .success => 'Success:',
        .info => 'Information:',
      };
  final bare = word.replaceAll(RegExp(r'[:\s]+$'), '').toLowerCase();
  final starts = title?.trimLeft().toLowerCase().startsWith(bare) ?? false;
  return starts ? null : word;
}

/// A short, temporary message that confirms an action or reports a change.
///
/// Screen readers hear a status word first ("Error:", "Warning:",
/// "Success:", "Information:") unless the title already starts with it.
///
/// Design guidance: https://www.design.gov.ng/components/toast/
class NdsToast extends StatelessWidget {
  const NdsToast({
    super.key,
    this.status = .info,
    this.title,
    required this.message,
    this.onClose,
    this.closeLabel = 'Close notification',
    this.statusLabel,
  });

  final NdsStatus status;
  final String? title;
  final String message;
  final VoidCallback? onClose;
  final String closeLabel;

  /// Replaces the hidden status word, such as "Error:", for other languages.
  final String? statusLabel;

  /// What a screen reader hears: status word, title, then message.
  String get semanticText => [?_statusWord(status, title, statusLabel), ?title, message].join(' ');

  /// Shows a toast from the nearest [NdsToastHost] (provided by [NdsApp]),
  /// replacing any toast already showing.
  ///
  /// Info and success toasts close after [duration]. Warnings and errors stay
  /// until closed, so people have time to read and act on them.
  static void show(
    BuildContext context, {
    NdsStatus status = .info,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 5),
    String closeLabel = 'Close notification',
    String? statusLabel,
  }) => NdsToastHost.of(context).show(
    status: status,
    title: title,
    message: message,
    duration: duration,
    closeLabel: closeLabel,
    statusLabel: statusLabel,
  );

  @override
  Widget build(BuildContext context) => _build(context, liveRegion: true);

  Widget _build(BuildContext context, {required bool liveRegion}) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final Widget leading = switch (status) {
      .error => const Padding(
        padding: .only(top: NdsSpacing.s050),
        child: NdsErrorDisc(size: NdsIconSize.sm),
      ),
      .info => NdsIcon(NdsIcons.info, color: c.info.surface),
      .success => NdsIcon(NdsIcons.success, color: c.success.surface),
      .warning => NdsIcon(NdsIcons.warning, color: c.warning.surface),
    };
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const .symmetric(vertical: NdsSpacing.s300, horizontal: NdsSpacing.s150),
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            borderRadius: const .all(.circular(NdsRadius.r050)),
            border: .all(color: c.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: c.staticBlack.withValues(alpha: 0.02),
                offset: const Offset(0, 2),
                blurRadius: 4,
                spreadRadius: -1,
              ),
              BoxShadow(
                color: c.staticBlack.withValues(alpha: 0.05),
                offset: const Offset(0, 5),
                blurRadius: 13,
                spreadRadius: -5,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              SizedBox(
                width: NdsSpacing.s300,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: NdsSpacing.s025, top: NdsSpacing.s025),
                  child: Align(alignment: .topStart, child: leading),
                ),
              ),
              const SizedBox(width: NdsSpacing.s150),
              Expanded(
                child: Semantics(
                  label: semanticText,
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisSize: .min,
                    children: [
                      if (title case final title?) ...[
                        Text(title, style: t.labelMedium.copyWith(color: c.textPrimary)),
                        const SizedBox(height: NdsSpacing.s050),
                      ],
                      Text(message, style: t.bodySmall.copyWith(color: c.textSecondary)),
                    ],
                  ),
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
                    borderRadius: const .all(.circular(NdsRadius.r025)),
                    child: Container(
                      width: NdsSpacing.s300,
                      height: NdsSpacing.s300,
                      decoration: BoxDecoration(
                        color: s.hovered ? c.surfaceMuted : null,
                        borderRadius: const .all(.circular(NdsRadius.r025)),
                      ),
                      alignment: .center,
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

/// A toast the host announces itself, so it is not also a live region.
class _AnnouncedToast extends NdsToast {
  const _AnnouncedToast({
    super.status,
    super.title,
    required super.message,
    super.onClose,
    super.closeLabel,
    super.statusLabel,
  });

  @override
  Widget build(BuildContext context) => _build(context, liveRegion: false);
}

typedef _ToastEntry = ({
  int id,
  NdsStatus status,
  String? title,
  String message,
  String closeLabel,
  String? statusLabel,
});

/// Shows one toast at a time above the app: top right, 16px in, on wider
/// screens; across the top between 16px margins on phones. A new toast
/// replaces the one showing.
///
/// Errors and warnings are announced assertively and stay until closed; info
/// and success are announced politely and close after their duration.
class NdsToastHost extends StatefulWidget {
  const NdsToastHost({super.key, required this.child});

  final Widget child;

  static NdsToastHostState of(BuildContext context) =>
      context.findAncestorStateOfType<NdsToastHostState>() ??
      (throw FlutterError('No NdsToastHost found. NdsApp adds one for you.'));

  @override
  State<NdsToastHost> createState() => NdsToastHostState();
}

class NdsToastHostState extends State<NdsToastHost> {
  _ToastEntry? _toast;
  Timer? _timer;
  int _next = 0;

  void show({
    NdsStatus status = .info,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 5),
    String closeLabel = 'Close notification',
    String? statusLabel,
  }) {
    final id = _next++;
    _timer?.cancel();
    final urgent = status == .error || status == .warning;
    _timer = urgent ? null : Timer(duration, () => dismiss(id));
    setState(
      () => _toast = (
        id: id,
        status: status,
        title: title,
        message: message,
        closeLabel: closeLabel,
        statusLabel: statusLabel,
      ),
    );
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      final text = NdsToast(status: status, title: title, message: message, statusLabel: statusLabel).semanticText;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          text,
          Directionality.of(context),
          assertiveness: urgent ? .assertive : .polite,
        ),
      );
    }
  }

  void dismiss(int id) {
    if (!mounted || _toast?.id != id) return;
    _timer?.cancel();
    _timer = null;
    setState(() => _toast = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final mobile = theme.layout.isMobile;
    final duration = ndsDuration(context, NdsMotion.normal);
    final announced = MediaQuery.maybeSupportsAnnounceOf(context) ?? false;
    return Stack(
      children: [
        widget.child,
        if (_toast case (:final id, :final status, :final title, :final message, :final closeLabel, :final statusLabel))
          Positioned(
            top: 0,
            left: mobile ? 0 : null,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const .all(NdsSpacing.s200),
                child: Align(
                  alignment: mobile ? .topCenter : .topRight,
                  widthFactor: mobile ? null : 1,
                  heightFactor: 1,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(id),
                    tween: Tween(begin: 0, end: 1),
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    builder: (context, v, child) => Opacity(
                      opacity: v,
                      child: Transform.translate(offset: Offset(0, (v - 1) * 12), child: child),
                    ),
                    child: announced
                        ? _AnnouncedToast(
                            status: status,
                            title: title,
                            message: message,
                            closeLabel: closeLabel,
                            statusLabel: statusLabel,
                            onClose: () => dismiss(id),
                          )
                        : NdsToast(
                            status: status,
                            title: title,
                            message: message,
                            closeLabel: closeLabel,
                            statusLabel: statusLabel,
                            onClose: () => dismiss(id),
                          ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
