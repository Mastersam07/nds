import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'button.dart';
import 'link.dart';

/// The corner the cookie banner sits in on tablets and desktops. On phones it
/// spans the width between the page margins.
enum NdsCookieBannerPlacement { bottomRight, bottomLeft }

/// Asks people to accept or reject non-essential cookies before anything is
/// stored.
///
/// Show it with [NdsCookieBannerLayer], which pins it to a corner of the
/// screen. Keep it up until people choose; don't store anything before.
///
/// Design guidance: https://www.design.gov.ng/components/cookie/
class NdsCookieBanner extends StatefulWidget {
  const NdsCookieBanner({
    super.key,
    required this.onAccept,
    required this.onReject,
    required this.onPrivacy,
    this.title = 'We use cookies to improve this website',
    this.messageLead =
        'We use essential cookies to make this service work, and optional cookies to understand how '
        'people use it. Read more in our ',
    this.privacyLinkText = 'Privacy Policy',
    this.messageTail = '.',
    this.acceptLabel = 'Accept',
    this.rejectLabel = 'Reject',
  });

  final VoidCallback onAccept;
  final VoidCallback onReject;

  /// Opens the privacy policy.
  final VoidCallback onPrivacy;
  final String title;

  /// Text before the privacy link.
  final String messageLead;
  final String privacyLinkText;

  /// Text after the privacy link, usually a full stop.
  final String messageTail;
  final String acceptLabel;
  final String rejectLabel;

  @override
  State<NdsCookieBanner> createState() => _NdsCookieBannerState();
}

class _NdsCookieBannerState extends State<NdsCookieBanner> {
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()..onTap = () => widget.onPrivacy();

  @override
  void dispose() {
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    const radius = Radius.circular(NdsRadius.r050);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.title,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The 6px Naija Green strip.
            Container(height: NdsSpacing.s075, color: c.primary.base),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s300, vertical: NdsSpacing.s200),
              decoration: BoxDecoration(
                color: c.surfaceCanvas,
                border: Border(
                  left: BorderSide(color: c.borderSubtle),
                  right: BorderSide(color: c.borderSubtle),
                  bottom: BorderSide(color: c.borderSubtle),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(widget.title, style: t.labelLarge.copyWith(color: c.textPrimary)),
                  ),
                  const SizedBox(height: NdsSpacing.s150),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: widget.messageLead),
                        ndsLinkSpan(context, text: widget.privacyLinkText, recognizer: _privacy, size: NdsLinkSize.md),
                        TextSpan(text: widget.messageTail),
                      ],
                    ),
                    style: t.bodySmall.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: NdsSpacing.s300),
                  Wrap(
                    spacing: NdsSpacing.s150,
                    runSpacing: NdsSpacing.s150,
                    children: [
                      NdsButton(
                        label: widget.acceptLabel,
                        variant: NdsButtonVariant.secondary,
                        onPressed: widget.onAccept,
                      ),
                      NdsButton(
                        label: widget.rejectLabel,
                        variant: NdsButtonVariant.tertiary,
                        onPressed: widget.onReject,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pins a [banner] over [child], 16px from the bottom corner: 360px wide on
/// tablets and desktops, the full width between 16px margins on phones.
class NdsCookieBannerLayer extends StatelessWidget {
  const NdsCookieBannerLayer({
    super.key,
    required this.child,
    required this.banner,
    this.placement = NdsCookieBannerPlacement.bottomRight,
  });

  final Widget child;

  /// Null hides the banner, once people have chosen.
  final Widget? banner;
  final NdsCookieBannerPlacement placement;

  @override
  Widget build(BuildContext context) {
    final mobile = NdsTheme.of(context).layout.isMobile;
    const inset = NdsSpacing.s200;
    final left = placement == NdsCookieBannerPlacement.bottomLeft || mobile;
    final right = placement == NdsCookieBannerPlacement.bottomRight || mobile;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (banner != null)
          Positioned(
            left: left ? inset : null,
            right: right ? inset : null,
            bottom: inset,
            width: mobile ? null : 360,
            child: SafeArea(top: false, child: banner!),
          ),
      ],
    );
  }
}
