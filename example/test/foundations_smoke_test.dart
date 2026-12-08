import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/docs.dart';
import 'package:example/docs/foundations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nds_flutter/nds_flutter.dart';

void main() {
  for (final size in [const Size(375, 800), const Size(1440, 1000)]) {
    for (final ComponentDoc(:slug, :body) in foundationGroups.expand((g) => g.pages)) {
      if (body == null) continue;
      testWidgets('$slug at ${size.width}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final editor = EditorController();
        await tester.pumpWidget(
          EditorScope(
            controller: editor,
            child: NdsApp(
              theme: editor.theme,
              home: Builder(builder: (context) => SingleChildScrollView(child: body(context))),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
