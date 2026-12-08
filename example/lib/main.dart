import 'package:example/common/app_shell.dart';
import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/docs.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nds_flutter/nds_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.jetBrainsMono();
  await Future.wait([
    CodeHighlighter.ensureInitialized(),
    const EditorConfig().font.load(),
    if (kIsWeb) BrowserContextMenu.disableContextMenu(),
  ]);
  runApp(DocsApp(editor: EditorController()));
}

/// The docs site and component browser. The theme editor's configuration
/// builds the app's theme, so every page restyles together.
class DocsApp extends StatelessWidget {
  const DocsApp({super.key, required this.editor});

  final EditorController editor;

  @override
  Widget build(BuildContext context) {
    return EditorScope(
      controller: editor,
      child: ListenableBuilder(
        listenable: editor,
        builder: (context, _) {
          final config = editor.config;
          return NdsApp(
            title: 'Nigerian Design System for Flutter',
            debugShowCheckedModeBanner: false,
            theme: editor.theme,
            device: config.device,
            onGenerateRoute: docsRoute,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(config.textScale),
                disableAnimations: config.reduceMotion || MediaQuery.of(context).disableAnimations,
              ),
              child: child!,
            ),
          );
        },
      ),
    );
  }
}
