import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/material/material_interop.dart';
import 'package:flutter/widgets.dart';

const _theme = '''NdsApp(
  theme: NdsThemeData(
    colors: .naijaGreen,
    fontFamily: 'Inter',
  ),
  home: const HomePage(),
);''';

const _brand = '''// Published NDS scale: the default.
NdsColors.naijaGreen

// Derived scales for the Naija Red and Naija Yellow brand modes.
NdsColors.naijaGreen.withBrand(.naijaRed)
NdsColors.naijaGreen.withBrand(.fromSeed(const Color(0xFF0B5CAD)))''';

const _fonts = '''// Bundled Inter with real weights, declared in pubspec.yaml:
NdsThemeData(fontFamily: 'Inter')

// google_fonts names each weight as its own family, so set it per style:
NdsThemeData(fontBuilder: (style) => GoogleFonts.inter(textStyle: style))''';

const _device = '''// Follow the window (default): mobile below 768, tablet below 1280.
NdsApp(home: const HomePage())

// Pin a device, for a kiosk or a fixed-size frame.
NdsApp(device: .tablet, home: const HomePage())

// Read the current values anywhere.
final layout = NdsTheme.of(context).layout;
Padding(padding: .symmetric(horizontal: layout.gridMargin));''';

const _material = '''import 'package:nds_flutter/material.dart';
import 'package:nds_flutter/nds_flutter.dart';

NdsApp(
  localizationsDelegates: ndsMaterialLocalizationsDelegates,
  builder: (context, child) => NdsMaterial(child: child ?? const SizedBox.shrink()),
  home: const HomePage(),
);''';

const _materialApp = '''final nds = NdsThemeData();

MaterialApp(
  theme: ndsMaterialThemeFrom(nds),
  builder: (context, child) => NdsTheme(data: nds, child: child ?? const SizedBox.shrink()),
  home: const HomePage(),
);''';

final themingDoc = ComponentDoc(
  slug: 'theming',
  title: 'Theming',
  description:
      'One `NdsThemeData` holds the colour roles, type scale and layout. '
      'Components read it from `NdsTheme.of(context)`, so a change in one place restyles every screen.',
  body: (context) => const DocProse(
    children: [
      DocSection(
        title: 'The theme',
        children: [
          DocParagraph('`NdsApp` installs the theme. Leave it out for the NDS defaults.'),
          CodeBlock(code: _theme),
        ],
      ),
      DocSection(
        title: 'Brand modes',
        children: [
          DocParagraph(
            'NDS names three brand modes: Naija Green, Naija Red and Naija Yellow. Only the green scale is published, '
            'so the other two are derived on its ladder of lightness. `withBrand` moves the main action, links, '
            'the focus ring and selected states onto a scale. It puts dark text on fills where white text would fail '
            'contrast, as on Naija Yellow, and darkens links until they reach 4.5:1.',
          ),
          CodeBlock(code: _brand),
          DocParagraph('Status colours and the static Naija colours never change with the brand.'),
        ],
      ),
      DocSection(
        title: 'Fonts',
        children: [
          DocParagraph(
            'NDS uses Inter when it is available and the system font otherwise. The package bundles no fonts.',
          ),
          CodeBlock(code: _fonts),
        ],
      ),
      DocSection(
        title: 'Device and layout',
        children: [
          DocParagraph(
            'Display, headline and the larger title styles, grid columns, margins and gaps change at 768px and 1280px, '
            'as the NDS CSS does.',
          ),
          CodeBlock(code: _device),
        ],
      ),
      DocSection(
        title: 'Try it',
        children: [
          DocParagraph(
            'Open Customise in the header. The editor restyles this whole site and exports the Dart for your app.',
          ),
        ],
      ),
    ],
  ),
);

final materialDoc = ComponentDoc(
  slug: 'material',
  title: 'Material and Cupertino',
  description:
      '`package:nds_flutter/nds_flutter.dart` does not import Material or Cupertino, which Flutter is moving out of '
      'the SDK into the `material_ui` and `cupertino_ui` packages. To use Material or Cupertino widgets in an NDS app, opt in.',
  examples: [
    ComponentExample(
      id: 'material_interop',
      title: 'Material widgets on the NDS theme',
      description:
          'A Material `TextField`, `Switch`, `Slider` and `FilledButton` beside an `NdsButton`, all inside `NdsMaterial`.',
      minPreviewHeight: 320,
      builder: (_) => const MaterialInteropExample(),
    ),
  ],
  body: (context) => const DocProse(
    children: [
      DocSection(
        title: 'Opt in',
        children: [
          DocParagraph('Also import `package:nds_flutter/material.dart` and wrap the app in `NdsMaterial`:'),
          CodeBlock(code: _material),
          DocParagraph(
            '`NdsMaterial` derives a Material theme from the NDS theme: the colour scheme, the 29 text styles mapped to '
            'Material\'s slots, fields with the NDS borders, 40px buttons with 4px corners, checkboxes, radios and switches '
            'in the action colour, and no ink splash. It also adds the Material and Cupertino localizations and a '
            'transparent `Material`, which widgets such as `TextField` and `Slider` need.',
          ),
        ],
      ),
      DocSection(
        title: 'Inside your own MaterialApp',
        children: [
          DocParagraph(
            'Keep your `MaterialApp`, theme it from NDS, and put an `NdsTheme` under it for the NDS widgets:',
          ),
          CodeBlock(code: _materialApp),
          DocParagraph(
            '`package:nds_flutter/material.dart` uses the Material and Cupertino libraries that ship in the Flutter SDK.',
          ),
        ],
      ),
    ],
  ),
);

class DocProse extends StatelessWidget {
  const DocProse({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    children: [
      for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: 40), child],
    ],
  );
}
