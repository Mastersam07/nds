# Video embed

A 16:9 video with a title and an optional one-line description.

NDS spec: `video-embed`. Category: Content.

Design guidance: https://www.design.gov.ng/components/video-embed/

## Guidance

- Use video for processes people need to see, short public addresses, or showing a place.
- Don't use it for simple instructions, decoration or live streams. Think of data costs on slow connections.
- Title it with what the video shows, not "Video 1". The title also names the player.
- Caption speech, and offer a transcript when captions don't cover everything.
- Load the player only when people press play. Don't autoplay.
- Keep the description to one line.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `String` | – | Names the video and the player. |
| `description` | `String?` | – | One line on what the video shows. |
| `poster / onPlay` | `Widget? / VoidCallback?` | – | The poster with a play button over it. |
| `player` | `Widget?` | – | Your player, such as `package:video_player`, with captions. |
| `onTranscript` | `VoidCallback?` | – | Shows a transcript link, for videos with speech. |

## Default

Only the poster loads with the screen. Press play to swap in the player.

```dart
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
```
