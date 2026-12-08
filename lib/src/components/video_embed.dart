import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'button.dart';
import 'link.dart';

/// A 16:9 video with a title and an optional one-line description.
///
/// Flutter's widgets layer has no video player, so the player comes from
/// your app (for example `video_player`, with captions). Until people press
/// play, show a [poster] and load nothing else.
///
/// Design guidance: https://www.design.gov.ng/components/video-embed/
class NdsVideoEmbed extends StatelessWidget {
  const NdsVideoEmbed({
    super.key,
    required this.title,
    this.description,
    this.player,
    this.poster,
    this.onPlay,
    this.playLabel = 'Play video',
    this.transcriptLabel = 'Read the transcript',
    this.onTranscript,
    this.mobile,
  });

  /// Names the video. Also the player's accessible name.
  final String title;

  /// One line on what the video shows.
  final String? description;

  /// The playing video, with its own controls and captions.
  final Widget? player;

  /// The image shown before play. Shown when [player] is null.
  final Widget? poster;

  /// Shows a play button over the [poster]. Swap in the [player] when called.
  final VoidCallback? onPlay;
  final String playLabel;

  /// Shows a transcript link, for videos with speech.
  final VoidCallback? onTranscript;
  final String transcriptLabel;

  /// Caps the width at 343px instead of 528px. Null follows the screen size.
  final bool? mobile;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final m = mobile ?? theme.layout.isMobile;
    final media =
        player ??
        Stack(
          fit: StackFit.expand,
          children: [
            if (poster != null) FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: poster),
            if (onPlay != null)
              Center(
                child: Semantics(
                  label: '$playLabel: $title',
                  excludeSemantics: true,
                  button: true,
                  onTap: onPlay,
                  child: NdsButton(label: playLabel, variant: NdsButtonVariant.secondary, onPressed: onPlay),
                ),
              ),
          ],
        );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: m ? 343 : 528),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceCanvas,
          border: Border.all(color: c.borderSubtle),
          borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Semantics(
                label: title,
                child: ColoredBox(color: c.surfaceMuted, child: media),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(NdsSpacing.s200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: t.titleSmall.copyWith(color: c.textPrimary)),
                  if (description != null) ...[
                    const SizedBox(height: NdsSpacing.s100),
                    Text(description!, style: t.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                  if (onTranscript != null) ...[
                    const SizedBox(height: NdsSpacing.s100),
                    NdsLink(label: transcriptLabel, onPressed: onTranscript),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
