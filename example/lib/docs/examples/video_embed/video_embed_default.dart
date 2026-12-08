import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class VideoEmbedDefaultExample extends StatefulWidget {
  const VideoEmbedDefaultExample({super.key});

  @override
  State<VideoEmbedDefaultExample> createState() => _VideoEmbedDefaultExampleState();
}

class _VideoEmbedDefaultExampleState extends State<VideoEmbedDefaultExample> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return NdsVideoEmbed(
      title: 'How to apply online',
      description: 'A two-minute walkthrough of the application form.',
      // Only the poster loads with the screen. Swap in your player, such as
      // one from package:video_player with captions, when people press play.
      poster: const PosterStandIn(),
      onPlay: () => setState(() => _playing = true),
      player: _playing ? Center(child: Text('Your video player here', style: theme.typography.bodyMedium)) : null,
      onTranscript: () {},
    );
  }
}
