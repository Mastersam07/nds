import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/components.dart';
import 'package:example/docs/docs.dart';
import 'package:example/docs/guides.dart';
import 'package:example/docs/playground.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

const _install = '''dependencies:
  nds_flutter:
    git:
      url: https://github.com/mastersam07/nds.git''';

const _app = '''import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

void main() => runApp(
      NdsApp(
        title: 'Renew your passport',
        theme: NdsThemeData(fontFamily: 'Inter'),
        home: const StartPage(),
      ),
    );

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return SafeArea(
      child: Column(
        children: [
          const NdsBanner.official(),
          Expanded(
            child: NdsContainer(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text('Renew your passport', style: theme.typography.headlineLarge),
                  const SizedBox(height: NdsSpacing.s300),
                  NdsButton(label: 'Start now', onPressed: () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}''';

const _tokens = '''final theme = NdsTheme.of(context);

Container(
  padding: .all(theme.layout.cardPadding),
  decoration: BoxDecoration(
    color: theme.colors.surfaceSubtle,
    border: Border.all(color: theme.colors.borderDefault),
    borderRadius: .circular(NdsRadius.r050),
  ),
  child: Text('Panel', style: theme.typography.titleMedium),
);''';

const _custom = '''NdsApp(
  theme: NdsThemeData(
    fontFamily: 'Inter',
    // Naija Red brand mode: action colours, links and the focus ring follow it.
    colors: NdsColors.naijaGreen.withBrand(.naijaRed),
  ),
  home: const StartPage(),
);''';

final introductionDoc = ComponentDoc(
  slug: 'introduction',
  designUrl: 'https://www.design.gov.ng/getting-started/introduction/',
  title: 'Nigerian Design System for Flutter',
  description:
      'An unofficial Flutter port of the NDS foundations and components: the same tokens, colour roles and '
      'component rules as design.gov.ng, built on the widgets layer only. No Material, no Cupertino.',
  body: (context) => const _IntroductionBody(),
);

class _IntroductionBody extends StatelessWidget {
  const _IntroductionBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        NdsKeyFigures(
          alignStart: true,
          countUp: false,
          figures: [
            NdsKeyFigure(
              value: '${componentGroups.where((g) => g.title != 'Patterns').expand((g) => g.pages).length}',
              label: 'Components',
            ),
            NdsKeyFigure(
              value: '${componentGroups.where((g) => g.title == 'Patterns').expand((g) => g.pages).length}',
              label: 'Patterns',
            ),
            const NdsKeyFigure(value: '29', label: 'Text styles'),
            NdsKeyFigure(value: '${NdsIcons.all.length}', label: 'Icons'),
            const NdsKeyFigure(value: '0', label: 'Material imports'),
          ],
        ),
        const SizedBox(height: NdsSpacing.s600),
        const DocSection(
          title: 'What it is',
          children: [
            DocParagraph(
              'Every value comes from the published NDS packages: `@nigerian-design-system/tokens` for colour, '
              'type, spacing, radius, motion and layout; `component-spec` for each component\'s options; '
              '`styles` for the exact states; and `icons` for the icon set, converted to Flutter paths.',
            ),
            DocBullets(
              items: [
                'Colour roles, never raw values: `theme.colors.primary.base`, `theme.colors.error.surface`.',
                'Type, grid and spacing switch between mobile, tablet and desktop at 768px and 1280px, as the NDS CSS does.',
                'Keyboard focus shows the NDS ring: a 1px canvas gap and a 2px `border/focus` stroke.',
                'Reduced motion turns transitions into cuts.',
              ],
            ),
          ],
        ),
        const SizedBox(height: NdsSpacing.s600),
        const DocSection(
          title: 'Install',
          children: [
            DocParagraph('Add the package to `pubspec.yaml`:'),
            CodeBlock(code: _install),
            DocParagraph(
              'Wrap your app in `NdsApp`. It is a `WidgetsApp` with the NDS theme, page transitions and a toast host. '
              'A government service shows the official banner at the very top of every screen:',
            ),
            CodeBlock(code: _app),
          ],
        ),
        const SizedBox(height: NdsSpacing.s600),
        const DocSection(
          title: 'How it fits together',
          children: [
            DocParagraph('Each layer builds on the one before it. Change a foundation and every component follows.'),
            NdsStepper(
              layout: .vertical,
              semanticLabel: 'Layers of the system',
              steps: [
                NdsStep(label: 'Principles', description: 'Why we make the choices we make.'),
                NdsStep(label: 'Foundations', description: 'Colour, type, spacing, icons and the coat of arms.'),
                NdsStep(label: 'Components', description: 'Button, text input, alert, modal and the rest.'),
                NdsStep(
                  label: 'Patterns',
                  description: 'Components working together for a common task, such as an FAQ.',
                ),
                NdsStep(label: 'Services', description: 'Whole services for ministries, departments and agencies.'),
              ],
            ),
          ],
        ),
        const SizedBox(height: NdsSpacing.s600),
        const DocSection(
          title: 'Check before you publish',
          children: [
            DocParagraph('NDS sets four rules for every federal site. In an app they become:'),
            DocTable(
              columns: ['Rule', 'On the web', 'In a Flutter app'],
              rows: [
                [
                  'Accessibility',
                  'Meets WCAG 2.2 Level AA.',
                  'Every control has a semantics label; contrast, focus order and target sizes meet AA.',
                ],
                [
                  'Page weight',
                  'Each page is under 700 KB.',
                  'The components ship no images, icon fonts or extra packages. Keep your own assets small.',
                ],
                [
                  'Speed',
                  'Essential content loads in 3 seconds on 3G.',
                  'Show the first screen without waiting on the network; load the rest after.',
                ],
                [
                  'Masthead',
                  'The official masthead shows at the top of every page.',
                  '`NdsBanner.official` at the top of every screen of a government service.',
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

final principlesDoc = ComponentDoc(
  slug: 'principles',
  designUrl: 'https://www.design.gov.ng/getting-started/principles/',
  title: 'Principles',
  description:
      'Seven principles behind every decision in the system. Start with the two foundations, '
      'then use the five enablers as checks while you build.',
  body: (context) => const _PrinciplesBody(),
);

class _PrinciplesBody extends StatelessWidget {
  const _PrinciplesBody();

  static const _foundations = [
    (
      'Start with people',
      'Understand who will use the service, what they need and what limits them, before choosing any tool or technology.',
    ),
    (
      'Make it for everyone',
      'Every Nigerian can use it, whatever their ability, age, literacy, language or device. WCAG 2.2 AA is the floor.',
    ),
  ];

  static const _enablers = [
    (
      'Build for low connectivity',
      'Work on slow networks and low-cost phones. Load essential content in 3 seconds on 3G and keep pages under 700 KB.',
    ),
    (
      'Keep it simple',
      'Plain language, clear layouts and one task per page, so people finish quickly and with confidence.',
    ),
    (
      'Create familiar experiences',
      'Use shared patterns from the design system so every government service is recognisable. Consistent, not uniform.',
    ),
    (
      'Secure by design',
      'Build in security and privacy from the start: .gov.ng domains, HTTPS, and only the data the service needs.',
    ),
    ('Earn trust', 'Be open about status, progress and how data is used, and act on feedback, in every interaction.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        DocSection(
          title: 'Foundations',
          children: [
            const DocParagraph(
              'Understand the context first. Ground every design, technical or buying decision in these two.',
            ),
            for (var i = 0; i < _foundations.length; i++)
              _Principle(number: i + 1, title: _foundations[i].$1, body: _foundations[i].$2),
          ],
        ),
        const SizedBox(height: NdsSpacing.s600),
        DocSection(
          title: 'Enablers',
          children: [
            const DocParagraph('How we build. Use them as checks throughout design, development and improvement.'),
            for (var i = 0; i < _enablers.length; i++)
              _Principle(number: i + 3, title: _enablers[i].$1, body: _enablers[i].$2),
          ],
        ),
      ],
    );
  }
}

class _Principle extends StatelessWidget {
  const _Principle({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: .all(theme.layout.cardPadding),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        border: .all(color: c.borderDefault),
        borderRadius: const .all(.circular(NdsRadius.r050)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(number.toString().padLeft(2, '0'), style: theme.typography.utilityOverline.copyWith(color: c.textLink)),
          const SizedBox(height: NdsSpacing.s050),
          Semantics(header: true, child: Text(title, style: theme.typography.titleMedium)),
          const SizedBox(height: NdsSpacing.s100),
          Text(body, style: theme.typography.bodyMedium.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

String _hex(Color color) => '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _ratio(Color fg, Color bg) => '${ndsContrast(fg, bg).toStringAsFixed(1)}:1';

final colourDoc = ComponentDoc(
  slug: 'colour',
  designUrl: 'https://www.design.gov.ng/foundations/color/',
  title: 'Colour',
  description:
      'Colour shows what is official, what people can act on and what needs attention. '
      'Use the roles, never raw values, so every app stays accessible and can change theme. '
      'Contrast on this page is worked out live, so it follows the theme editor.',
  body: (context) => const _ColourBody(),
);

class _Swatch {
  const _Swatch(this.name, this.color, this.note);

  final String name;
  final Color color;
  final String note;
}

class _ColourBody extends StatelessWidget {
  const _ColourBody();

  @override
  Widget build(BuildContext context) {
    final c = NdsTheme.of(context).colors;
    final canvas = c.surfaceCanvas;
    final scale = EditorScope.of(context).config.scale;
    Widget swatches(List<_Swatch> list) => Wrap(
      spacing: NdsSpacing.s200,
      runSpacing: NdsSpacing.s200,
      children: [for (final s in list) _SwatchTile(swatch: s)],
    );
    const gap = SizedBox(height: NdsSpacing.s600);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const DocSection(
          title: 'How colour works',
          children: [
            DocParagraph(
              'NDS colours come in three layers. Designers and developers only use the top one, the colour roles.',
            ),
            DocTable(
              columns: ['Layer', 'What it is', 'In Flutter'],
              rows: [
                [
                  '1 · Primitives',
                  'The raw palettes: green, yellow, red, blue and neutral, from 50 to 950. Never used directly.',
                  '`NdsPalette`',
                ],
                [
                  '2 · Brand',
                  'A 50–950 scale that follows the brand: Naija Green, Naija Red or Naija Yellow.',
                  '`NdsBrandScale`',
                ],
                [
                  '3 · Colour roles',
                  'Named for what they do: text, surface, border, action and status. These are the ones you use.',
                  '`theme.colors`',
                ],
              ],
            ),
            DocParagraph('Every role has a Light and a Dark value. Values on this page are for the current theme.'),
          ],
        ),
        gap,
        DocSection(
          title: 'Naija colours',
          children: [
            const DocParagraph(
              'The national colours. They are static, so they don\'t change with theme or brand. '
              'Use them for brand moments and the coat of arms, not for text.',
            ),
            swatches([
              _Swatch(
                'static/naija-green',
                c.staticNaijaGreen,
                '${_ratio(c.staticWhite, c.staticNaijaGreen)} with white text',
              ),
              _Swatch(
                'static/naija-red',
                c.staticNaijaRed,
                '${_ratio(c.staticWhite, c.staticNaijaRed)} with white text',
              ),
              _Swatch(
                'static/naija-yellow',
                c.staticNaijaYellow,
                'Use dark text on it (${_ratio(c.staticBlack, c.staticNaijaYellow)})',
              ),
              _Swatch('static/white', c.staticWhite, 'Same in every theme'),
              _Swatch('static/black', c.staticBlack, 'Same in every theme'),
            ]),
            const DocParagraph('Read them as `theme.colors.staticNaijaGreen`, `staticWhite` and so on.'),
          ],
        ),
        gap,
        DocSection(
          title: 'Text',
          children: [
            const DocParagraph('Contrast is on the page background, `surface/canvas`. Body text needs at least 4.5:1.'),
            swatches([
              _Swatch(
                'text/primary',
                c.textPrimary,
                'Headings, body text and icons · ${_ratio(c.textPrimary, canvas)}',
              ),
              _Swatch('text/secondary', c.textSecondary, 'Descriptions and hints · ${_ratio(c.textSecondary, canvas)}'),
              _Swatch('text/muted', c.textMuted, 'Captions and placeholders · ${_ratio(c.textMuted, canvas)}'),
              _Swatch('text/disabled', c.textDisabled, 'Disabled controls only · exempt'),
              _Swatch('text/white', c.textWhite, 'On solid fills · ${_ratio(c.textWhite, c.primary.base)} on primary'),
              _Swatch('text/link', c.textLink, 'Links · ${_ratio(c.textLink, canvas)}'),
            ]),
          ],
        ),
        gap,
        DocSection(
          title: 'Surface',
          children: [
            swatches([
              _Swatch('surface/canvas', c.surfaceCanvas, 'The page background'),
              _Swatch('surface/subtle', c.surfaceSubtle, 'Panels; hover or selected rows'),
              _Swatch('surface/muted', c.surfaceMuted, 'Table headers; adjacent sections'),
              _Swatch('surface/container', c.surfaceContainer, 'A defined edge without a border'),
            ]),
          ],
        ),
        gap,
        DocSection(
          title: 'Border',
          children: [
            const DocParagraph(
              'Pick a border by what the line does. Lines inside something are lightest, outer edges are darker, '
              'and control outlines must reach 3:1.',
            ),
            swatches([
              _Swatch('border/divider', c.borderDivider, 'Rows, list items, menu sections · decorative'),
              _Swatch('border/subtle', c.borderSubtle, 'Disabled controls, quiet containers · decorative'),
              _Swatch('border/default', c.borderDefault, 'Cards, tables and tiles · decorative'),
              _Swatch('border/strong', c.borderStrong, 'Form fields and controls · ${_ratio(c.borderStrong, canvas)}'),
              _Swatch('border/dark', c.borderDark, 'High-contrast edges · ${_ratio(c.borderDark, canvas)}'),
              _Swatch('border/focus', c.borderFocus, 'Keyboard focus ring · ${_ratio(c.borderFocus, canvas)}'),
            ]),
          ],
        ),
        gap,
        DocSection(
          title: 'Action',
          children: [
            const DocParagraph(
              'Colours for buttons and other things people press, as `action/<role>/<state>`. '
              'Use the component, not the colours, wherever you can.',
            ),
            _ColourTable(
              columns: const ['Default', 'Hover', 'Pressed', 'Disabled', 'Text', 'Border', 'Subtle'],
              rows: [
                for (final (name, a) in [('Primary', c.primary), ('Secondary', c.secondary), ('Tertiary', c.tertiary)])
                  (name, [a.base, a.hover, a.pressed, a.disabled, a.text, a.border, a.subtle]),
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Status',
          children: [
            const DocParagraph(
              'For messages that say something went well, needs attention, is information or went wrong. '
              'Always pair the colour with an icon and words.',
            ),
            _ColourTable(
              columns: const ['Surface (solid)', 'Background (panel)', 'Border'],
              rows: [
                for (final (name, s) in [
                  ('Success', c.success),
                  ('Warning', c.warning),
                  ('Info', c.info),
                  ('Error', c.error),
                ])
                  (name, [s.surface, s.background, s.border]),
              ],
            ),
            DocParagraph(
              'Warning surface is Naija Yellow\'s darker step. Put dark text on it '
              '(${_ratio(c.textPrimary, c.warning.surface)}); white text is only ${_ratio(c.textWhite, c.warning.surface)}.',
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Brand scale',
          children: [
            const DocParagraph(
              'The brand scale follows the brand mode. It is applied through the action roles, links and the focus ring, '
              'so you rarely use it directly. Naija Green is published by NDS; the red and yellow scales are derived '
              'from the seed with `NdsBrandScale.fromSeed`. Change the brand in the theme editor to see the current one.',
            ),
            _BrandRow(label: 'Current (theme editor)', scale: scale),
            const _BrandRow(label: 'Naija Green', scale: .naijaGreen),
            _BrandRow(label: 'Naija Red (derived)', scale: .naijaRed),
            _BrandRow(label: 'Naija Yellow (derived)', scale: .naijaYellow),
          ],
        ),
        gap,
        const DocSection(
          title: 'Accessibility',
          children: [
            DocParagraph('Colour helps people, but it must never be the only way something is shown.'),
            DocBullets(
              items: [
                'Body text uses `text/primary` or `text/secondary`. Both pass 4.5:1 on every surface.',
                'Status colours always come with an icon and words, so they work without colour and in high-contrast mode.',
                'Control outlines reach 3:1. Use `border/strong` or `border/dark`, never `border/default` or `border/subtle`.',
                'Focus rings reach 3:1. `border/focus` is 4.5:1 in the Light theme.',
                'Check every screen in each brand mode you ship.',
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Using colour roles',
          children: [
            DocParagraph('Read roles from the theme. A rebrand or a new mode is then a data change:'),
            CodeBlock(code: _tokens),
            DocParagraph('Switch brand mode with `withBrand`, or override single roles with `copyWith`:'),
            CodeBlock(code: _custom),
            DocParagraph(
              'Don\'t add colours in a project. If nothing fits, ask the NDS team so it is checked for contrast in every theme.',
            ),
          ],
        ),
      ],
    );
  }
}

class _SwatchTile extends StatelessWidget {
  const _SwatchTile({required this.swatch});

  final _Swatch swatch;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return SizedBox(
      width: 196,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: swatch.color,
              borderRadius: const .all(.circular(NdsRadius.r050)),
              border: .all(color: c.borderDefault),
            ),
          ),
          const SizedBox(height: NdsSpacing.s100),
          Text(swatch.name, style: theme.typography.labelMediumEmphasized),
          Text(_hex(swatch.color), style: theme.typography.bodySmall.copyWith(color: c.textSecondary)),
          if (swatch.note.isNotEmpty)
            Text(swatch.note, style: theme.typography.utilityCaption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

/// A role-by-state grid of colour chips, each with its hex.
class _ColourTable extends StatelessWidget {
  const _ColourTable({required this.columns, required this.rows});

  final List<String> columns;
  final List<(String, List<Color>)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final border = BorderSide(color: c.borderDefault);
    Widget pad(Widget child) => Padding(padding: const .all(NdsSpacing.s150), child: child);
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Container(
        decoration: BoxDecoration(border: .fromBorderSide(border), borderRadius: const .all(.circular(NdsRadius.r050))),
        clipBehavior: .antiAlias,
        child: Table(
          defaultColumnWidth: const FixedColumnWidth(112),
          columnWidths: const {0: FixedColumnWidth(120)},
          border: TableBorder(horizontalInside: border),
          defaultVerticalAlignment: .middle,
          children: [
            TableRow(
              decoration: BoxDecoration(color: c.surfaceMuted),
              children: [
                pad(Text('Role', style: t.labelMediumEmphasized)),
                for (final col in columns) pad(Text(col, style: t.labelMediumEmphasized)),
              ],
            ),
            for (final (name, colors) in rows)
              TableRow(
                children: [
                  pad(Text(name, style: t.bodySmallEmphasized)),
                  for (final color in colors)
                    pad(
                      Column(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              border: .all(color: c.borderDefault),
                              borderRadius: const .all(.circular(NdsRadius.r025)),
                            ),
                          ),
                          const SizedBox(height: NdsSpacing.s050),
                          Text(_hex(color), style: t.utilityCaption.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.label, required this.scale});

  final String label;
  final NdsBrandScale scale;

  static const _steps = ['50', '100', '200', '300', '400', '500', '600', '700', '800', '900', '950'];

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final colors = scale.steps;
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(label, style: t.labelMediumEmphasized),
        const SizedBox(height: NdsSpacing.s100),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Row(
            children: [
              for (var i = 0; i < colors.length; i++)
                Container(
                  width: 72,
                  height: 64,
                  padding: const .all(NdsSpacing.s075),
                  color: colors[i],
                  alignment: .bottomLeft,
                  child: Text(
                    '${_steps[i]}\n${_hex(colors[i])}',
                    style: t.utilityCaption.copyWith(
                      color: ndsContrast(c.staticWhite, colors[i]) >= 4.5 ? c.staticWhite : c.staticBlack,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

final typographyDoc = ComponentDoc(
  slug: 'typography',
  designUrl: 'https://www.design.gov.ng/foundations/typography/',
  title: 'Typography',
  description:
      'One typeface, Inter, in a fixed set of 29 styles. Display, headline and the larger title sizes '
      'change between mobile, tablet and desktop on their own. Resize the window to see them change.',
  body: (context) => const _TypographyBody(),
);

const _sample = 'Apply for a passport in Hausa, Yorùbá or Igbo';

String _weightName(FontWeight? w) => switch (w) {
  .w400 => 'Regular',
  .w500 => 'Medium',
  .w600 => 'Semi Bold',
  _ => 'w${w?.value}',
};

class _TypographyBody extends StatelessWidget {
  const _TypographyBody();

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final t = theme.typography;
    final c = theme.colors;
    final groups = <(String, String), List<(String, TextStyle, String)>>{
      ('Display', 'For campaign and landing page headlines. Rarely needed on service pages.'): [
        ('displayLarge', t.displayLarge, ''),
        ('displayMedium', t.displayMedium, ''),
        ('displaySmall', t.displaySmall, ''),
      ],
      ('Headline', 'Page titles and the main headings on long pages.'): [
        ('headlineLarge', t.headlineLarge, 'Page titles (H1)'),
        ('headlineMedium', t.headlineMedium, ''),
        ('headlineSmall', t.headlineSmall, ''),
      ],
      ('Title', 'Section, sub-section and card headings.'): [
        ('titleLarge', t.titleLarge, 'Section headings (H2)'),
        ('titleMedium', t.titleMedium, 'Sub-sections (H3), card titles'),
        ('titleSmall', t.titleSmall, 'Small headings (H4)'),
        ('titleLargeRegular', t.titleLargeRegular, 'Quieter headings'),
        ('titleMediumRegular', t.titleMediumRegular, ''),
        ('titleSmallRegular', t.titleSmallRegular, ''),
      ],
      ('Body', 'Running text. bodyMedium is the default for content.'): [
        ('bodyLarge', t.bodyLarge, 'Lead paragraph under a title'),
        ('bodyMedium', t.bodyMedium, 'Default body text'),
        ('bodySmall', t.bodySmall, 'Hints, table cells, metadata'),
        ('bodyLargeEmphasized', t.bodyLargeEmphasized, 'Emphasis in bodyLarge'),
        ('bodyMediumEmphasized', t.bodyMediumEmphasized, 'Emphasis in bodyMedium'),
        ('bodySmallEmphasized', t.bodySmallEmphasized, 'Emphasis in bodySmall'),
      ],
      ('Label', 'Buttons, form labels, tabs and navigation.'): [
        ('labelLarge', t.labelLarge, ''),
        ('labelMedium', t.labelMedium, ''),
        ('labelSmall', t.labelSmall, ''),
        ('labelLargeRegular', t.labelLargeRegular, 'Quiet labels'),
        ('labelMediumRegular', t.labelMediumRegular, 'Quiet labels'),
        ('labelSmallRegular', t.labelSmallRegular, 'Quiet small labels'),
        ('labelLargeEmphasized', t.labelLargeEmphasized, 'Stronger labels'),
        ('labelMediumEmphasized', t.labelMediumEmphasized, 'Table headers and contact labels'),
        ('labelSmallEmphasized', t.labelSmallEmphasized, 'Stronger small labels'),
      ],
      ('Utility', 'Captions, timestamps and small category labels.'): [
        ('utilityCaption', t.utilityCaption, 'Captions, timestamps'),
        ('utilityOverline', t.utilityOverline, 'Category labels above headings'),
      ],
    };
    String now(TextStyle s) => '${s.fontSize!.round()}/${(s.fontSize! * s.height!).round()}';
    const gap = SizedBox(height: NdsSpacing.s600);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        DocSection(
          title: 'Typeface',
          children: [
            const DocParagraph(
              'Inter, an open-source typeface made for screens, in Regular, Medium and Semi Bold. Bundle it with your app '
              '(or load it with `NdsThemeData.fontBuilder`); without it the platform font is used. Every style supports '
              'Hausa, Yorùbá, Igbo and the naira sign.',
            ),
            Wrap(
              spacing: NdsSpacing.s300,
              runSpacing: NdsSpacing.s200,
              children: [
                for (final (lang, glyphs) in [
                  ('Hausa', 'Ɓ ɓ Ɗ ɗ Ƙ ƙ Ƴ ƴ'),
                  ('Yorùbá', 'Ẹ ẹ Ọ ọ Ṣ ṣ à á è é ò ó'),
                  ('Igbo', 'Ị ị Ụ ụ Ṅ ṅ'),
                  ('Naira', '₦5,000  ₦1,250.50'),
                ])
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(lang.toUpperCase(), style: t.utilityOverline.copyWith(color: c.textSecondary)),
                      const SizedBox(height: NdsSpacing.s050),
                      Text(glyphs, style: t.titleLargeRegular),
                    ],
                  ),
              ],
            ),
          ],
        ),
        gap,
        NdsBadge(label: 'Current device: ${theme.device.name}', variant: .info),
        const SizedBox(height: NdsSpacing.s300),
        for (final group in groups.entries) ...[
          DocSection(
            title: group.key.$1,
            children: [
              DocParagraph(group.key.$2),
              for (final (name, style, use) in group.value)
                Container(
                  padding: const .symmetric(vertical: NdsSpacing.s200),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.borderDivider)),
                  ),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        ['t.$name', now(style), _weightName(style.fontWeight), if (use.isNotEmpty) use].join('  ·  '),
                        style: t.utilityCaption.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: NdsSpacing.s050),
                      Text(
                        name == 'utilityOverline' ? _sample.toUpperCase() : _sample,
                        style: style,
                        maxLines: 2,
                        overflow: .ellipsis,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: NdsSpacing.s500),
        ],
        DocSection(
          title: 'Sizes by screen',
          children: [
            const DocParagraph(
              'Each style has a size for mobile, tablet and desktop, switching at 768px and 1280px. You pick the style, '
              'not the size. Regular and emphasized variants use the same sizes as their base style.',
            ),
            DocTable(
              columns: const ['Style', 'Mobile', 'Tablet', 'Desktop', 'Weight', 'Now'],
              rows: [
                ['displayLarge', '36/44', '60/68', '72/80', 'Semi Bold', now(t.displayLarge)],
                ['displayMedium', '32/40', '48/56', '60/68', 'Semi Bold', now(t.displayMedium)],
                ['displaySmall', '28/36', '40/48', '48/56', 'Semi Bold', now(t.displaySmall)],
                ['headlineLarge', '26/32', '36/44', '40/48', 'Semi Bold', now(t.headlineLarge)],
                ['headlineMedium', '24/32', '30/36', '32/40', 'Semi Bold', now(t.headlineMedium)],
                ['headlineSmall', '22/28', '26/32', '28/36', 'Semi Bold', now(t.headlineSmall)],
                ['titleLarge', '20/28', '24/32', '24/32', 'Semi Bold', now(t.titleLarge)],
                ['titleMedium', '18/24', '20/28', '20/28', 'Semi Bold', now(t.titleMedium)],
                ['titleSmall', '18/24', '18/24', '18/24', 'Semi Bold', now(t.titleSmall)],
                ['bodyLarge', '18/28', '18/28', '18/28', 'Regular', now(t.bodyLarge)],
                ['bodyMedium', '16/24', '16/24', '16/24', 'Regular', now(t.bodyMedium)],
                ['bodySmall', '14/20', '14/20', '14/20', 'Regular', now(t.bodySmall)],
                ['labelLarge', '16/20', '16/20', '16/20', 'Medium', now(t.labelLarge)],
                ['labelMedium', '14/20', '14/20', '14/20', 'Medium', now(t.labelMedium)],
                ['labelSmall', '12/16', '12/16', '12/16', 'Medium', now(t.labelSmall)],
                ['utilityCaption', '12/16', '12/16', '12/16', 'Regular', now(t.utilityCaption)],
                ['utilityOverline', '12/16', '12/16', '12/16', 'Semi Bold', now(t.utilityOverline)],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Nigerian languages',
          children: [
            DocParagraph(
              'Inter covers every letter in Hausa, Yorùbá and Igbo, and the naira sign. Keep these rules so text stays correct in every language.',
            ),
            DocTable(
              columns: ['Rule', 'How'],
              rows: [
                [
                  'Type the real letters',
                  'Use ɓ, ɗ, ƙ, ƴ, ẹ, ọ, ṣ, ị, ụ and ṅ. Never fake them with a full stop or apostrophe.',
                ],
                ['Keep tone marks', 'Yorùbá tone marks change meaning. Don\'t strip them to save space.'],
                [
                  'Leave room',
                  'Translations can be about a third longer than English. Don\'t fix the width of buttons, tabs or labels.',
                ],
                ['Write naira as ₦', '“₦5,000”, with no space. Use tabular figures in tables so amounts line up.'],
                ['Get a native check', 'Ask a native speaker to read new content before it goes live.'],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Readable text',
          children: [
            DocTable(
              columns: ['Rule', 'How'],
              rows: [
                ['Body text is 16px', 'Use `bodyMedium` for content. `bodySmall` (14px) is for supporting text only.'],
                ['Keep lines short', 'About 60 to 75 characters a line. Cap text columns at about 640px.'],
                [
                  'Use sentence case',
                  'Capitalise only the first word and names. Overline is the only uppercase style.',
                ],
                [
                  'Emphasise with weight',
                  'Use the emphasized body styles. Don\'t use italics or underline; underline means a link.',
                ],
                [
                  'Align left',
                  'Don\'t centre or justify running text. It is harder to read, especially with dyslexia.',
                ],
                [
                  'One H1 per screen',
                  'Use `headlineLarge` for the title, then `titleLarge`, `titleMedium` and `titleSmall` in order.',
                ],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Accessibility',
          children: [
            DocBullets(
              items: [
                'Screens work at 200% text scale, with nothing cut off or overlapping (WCAG 1.4.4). Try it with the text size control in the theme editor.',
                'Nothing breaks when people increase line height or spacing (WCAG 1.4.12). Containers grow with their text.',
                'Styles respect the system text scale, so people\'s own settings apply.',
                'Headings are marked with `Semantics(header: true)`, in order, not just big bold text.',
                'No text inside images. Use live text so it can be read aloud, translated and zoomed.',
              ],
            ),
          ],
        ),
      ],
    );
  }
}

final spacingDoc = ComponentDoc(
  slug: 'spacing',
  designUrl: 'https://www.design.gov.ng/foundations/spacing/',
  title: 'Spacing and layout',
  description:
      'A shared spacing scale, grid and set of breakpoints, so every screen lines up the same way on mobile, '
      'tablet and desktop. Content never grows wider than 1200px.',
  body: (context) => const _SpacingBody(),
);

class _SpacingBody extends StatelessWidget {
  const _SpacingBody();

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final l = theme.layout;
    const scale = [
      ('s0', NdsSpacing.s0, 'Flush edges and resets.'),
      ('s025', NdsSpacing.s025, 'Optical nudges only.'),
      ('s050', NdsSpacing.s050, 'Tight gaps, such as icon to label.'),
      ('s075', NdsSpacing.s075, 'Optical padding only.'),
      ('s100', NdsSpacing.s100, 'Small gaps between related items.'),
      ('s150', NdsSpacing.s150, 'Control padding and list row gaps.'),
      ('s200', NdsSpacing.s200, 'Default component padding and gap.'),
      ('s250', NdsSpacing.s250, 'Comfortable control padding.'),
      ('s300', NdsSpacing.s300, 'Card internals and stacked fields.'),
      ('s400', NdsSpacing.s400, 'Gaps between groups inside a component.'),
      ('s500', NdsSpacing.s500, 'Large separations inside a component.'),
      ('s600', NdsSpacing.s600, 'Feature blocks within a section.'),
      ('s800', NdsSpacing.s800, 'Large feature spacing.'),
      ('s1000', NdsSpacing.s1000, 'Hero and campaign separation.'),
    ];
    const gap = SizedBox(height: NdsSpacing.s600);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        DocSection(
          title: 'Spacing scale',
          children: [
            const DocParagraph(
              'Fourteen steps for padding and gaps inside components. They stay the same on every device. '
              'Most layouts only need 8, 16, 24 and 32.',
            ),
            for (final (name, value, use) in scale)
              Padding(
                padding: const .only(bottom: NdsSpacing.s100),
                child: Row(
                  children: [
                    SizedBox(width: 136, child: Text('NdsSpacing.$name', style: t.utilityCaption)),
                    SizedBox(width: 40, child: Text('${value.round()}px', style: t.bodySmall)),
                    SizedBox(
                      width: 88,
                      child: Align(
                        alignment: .centerLeft,
                        child: Container(width: value, height: NdsSpacing.s200, color: c.primary.base),
                      ),
                    ),
                    Expanded(
                      child: Text(use, style: t.bodySmall.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        gap,
        DocSection(
          title: 'Layout spacing',
          children: [
            const DocParagraph(
              'Bigger spaces between parts of a screen. They change with the screen size, so screens breathe more on desktop.',
            ),
            DocTable(
              columns: const ['Token', 'Mobile', 'Tablet', 'Desktop', 'Now', 'Use'],
              rows: [
                ['`layout.sectionGap`', '48', '64', '96', '${l.sectionGap.round()}', 'Between page sections.'],
                ['`layout.blockGap`', '24', '32', '48', '${l.blockGap.round()}', 'Between groups inside a section.'],
                [
                  '`layout.cardPadding`',
                  '16',
                  '24',
                  '24',
                  '${l.cardPadding.round()}',
                  'Inside cards, panels and modals.',
                ],
                ['`layout.navHeight`', '56', '64', '72', '${l.navHeight.round()}', 'Height of the top navigation bar.'],
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Grid',
          children: [
            const DocParagraph(
              'A 4, 8 and 12 column grid. Content never goes wider than 1200px and centres on wider screens; '
              '`NdsContainer` applies the margin and the maximum width. This is the grid for the current device:',
            ),
            _GridDemo(columns: l.gridColumns, gutter: l.gridGutter),
            DocTable(
              columns: const ['Token', 'Mobile', 'Tablet', 'Desktop', 'Now'],
              rows: [
                ['`layout.gridColumns`', '4', '8', '12', '${l.gridColumns}'],
                ['`layout.gridGutter`', '16', '24', '24', '${l.gridGutter.round()}'],
                ['`layout.gridMargin`', '16', '32', '64', '${l.gridMargin.round()}'],
                ['`layout.containerMax`', '1200', '1200', '1200', '${l.containerMax.round()}'],
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Breakpoints',
          children: [
            const DocParagraph(
              'Three screen sizes. Design at the reference size for each, and check the edges of every range.',
            ),
            DocTable(
              columns: const ['Screen', 'Range', 'Reference size', 'Typical devices'],
              rows: [
                ['Mobile', '0–767px', '375 × 812', 'Low-cost Android phones. Design here first.'],
                ['Tablet', '${NdsBreakpoints.tablet.round()}–1279px', '768 × 1024', 'Tablets and small laptops.'],
                ['Desktop', '${NdsBreakpoints.desktop.round()}px and up', '1440 × 1024', 'Laptops and desktops.'],
              ],
            ),
            DocParagraph('`NdsTheme` picks the device from the window width: this window is ${theme.device.name}.'),
          ],
        ),
        gap,
        DocSection(
          title: 'Corner radius',
          children: [
            Wrap(
              spacing: NdsSpacing.s200,
              runSpacing: NdsSpacing.s200,
              children: [
                for (final (name, value, use) in const [
                  ('r025', NdsRadius.r025, 'Panels inside a card. Hairline rounding.'),
                  ('r050', NdsRadius.r050, 'Cards, tables, tiles, tags, fields and buttons.'),
                  ('r100', NdsRadius.r100, 'Controls such as menus, and media.'),
                  ('r200', NdsRadius.r200, 'Large containers.'),
                ])
                  SizedBox(
                    width: 196,
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Container(
                          height: 72,
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            border: .all(color: c.borderStrong),
                            borderRadius: .all(.circular(value)),
                          ),
                        ),
                        const SizedBox(height: NdsSpacing.s100),
                        Text('NdsRadius.$name · ${value.round()}px', style: t.labelMediumEmphasized),
                        Text(use, style: t.utilityCaption.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Border width',
          children: [
            const DocTable(
              columns: ['Token', 'Value', 'Use'],
              rows: [
                [
                  '`NdsBorderWidth.thin`',
                  '1px',
                  'Default stroke for borders and dividers. Use it for nearly everything.',
                ],
                ['`NdsBorderWidth.thick`', '2px', 'Emphasis strokes. Show state by changing width, never opacity.'],
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Icon sizes',
          children: [
            const DocParagraph(
              'Pick the icon size from the text next to it. Tap targets come from padding in the component, not from the icon.',
            ),
            const DocTable(
              columns: ['Token', 'Value', 'Use'],
              rows: [
                ['`NdsIconSize.sm`', '16px', 'Next to 14px text: tags, badges and table cells.'],
                ['`NdsIconSize.md`', '20px', 'Next to 16px text. The default.'],
                ['(lg, not yet a token)', '24px', 'Standalone icons, such as menu, close and search in a header.'],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Accessibility',
          children: [
            DocBullets(
              items: [
                'Screens reflow to a single column at 320px wide, with no sideways scrolling (WCAG 1.4.10).',
                'Tap targets are at least 24 × 24px, and 44 × 44px for main actions on mobile like menu and close (WCAG 2.5.8).',
                'Spacing between targets is at least 8px (`NdsSpacing.s100`), so people don\'t press the wrong thing.',
                'Layouts still work at 200% text scale. Containers grow; nothing is clipped.',
                'Reading and focus order match the visual order on every screen size.',
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _GridDemo extends StatelessWidget {
  const _GridDemo({required this.columns, required this.gutter});

  final int columns;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text('$columns columns · ${gutter.round()}px gutter', style: theme.typography.labelMedium),
        const SizedBox(height: NdsSpacing.s100),
        SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) SizedBox(width: gutter),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.primary.subtle,
                      border: .all(color: c.primary.border),
                    ),
                    alignment: .center,
                    child: Text('${i + 1}', style: theme.typography.labelSmall.copyWith(color: c.textLink)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final iconsDoc = ComponentDoc(
  slug: 'icons',
  designUrl: 'https://www.design.gov.ng/foundations/icons/',
  title: 'Icons',
  description:
      'One icon set, Phosphor, drawn mostly in Fill, converted from `@nigerian-design-system/icons` to Flutter paths '
      'and checked pixel for pixel against the SVG sprite. Icons support words; they never replace them, '
      'except for search, menu, close and phone.',
  body: (context) => const _IconsBody(),
);

class _IconsBody extends StatelessWidget {
  const _IconsBody();

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final groups = <String, List<(String, NdsIconData)>>{
      'Navigation and actions': [
        ('search', NdsIcons.search),
        ('menu', NdsIcons.menu),
        ('close', NdsIcons.close),
        ('caret', NdsIcons.caret),
        ('arrowRight', NdsIcons.arrowRight),
        ('arrowLeft', NdsIcons.arrowLeft),
        ('externalLink', NdsIcons.externalLink),
        ('plusSmall', NdsIcons.plusSmall),
        ('minusSmall', NdsIcons.minusSmall),
        ('check', NdsIcons.check),
      ],
      'Status': [
        ('info', NdsIcons.info),
        ('success', NdsIcons.success),
        ('warning', NdsIcons.warning),
        ('error', NdsIcons.error),
        ('exclamation', NdsIcons.exclamation),
        ('spinner', NdsIcons.spinner),
      ],
      'Content and contact': [
        ('phone', NdsIcons.phone),
        ('mail', NdsIcons.mail),
        ('mapPin', NdsIcons.mapPin),
        ('clock', NdsIcons.clock),
        ('calendar', NdsIcons.calendar),
        ('file', NdsIcons.file),
        ('download', NdsIcons.download),
        ('upload', NdsIcons.upload),
        ('copy', NdsIcons.copy),
        ('globe', NdsIcons.globe),
        ('shieldCheck', NdsIcons.shieldCheck),
      ],
      'Data': [('sortBoth', NdsIcons.sortBoth), ('sortAsc', NdsIcons.sortAsc), ('sortDesc', NdsIcons.sortDesc)],
      'Theme': [('sun', NdsIcons.sun), ('moon', NdsIcons.moon)],
      'Social (brand marks)': [
        ('socialFacebook', NdsIcons.socialFacebook),
        ('socialInstagram', NdsIcons.socialInstagram),
        ('socialLinkedin', NdsIcons.socialLinkedin),
        ('socialX', NdsIcons.socialX),
        ('socialYoutube', NdsIcons.socialYoutube),
      ],
    };
    const gap = SizedBox(height: NdsSpacing.s600);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final group in groups.entries) ...[
          DocSection(
            title: group.key,
            children: [
              Wrap(
                spacing: NdsSpacing.s200,
                runSpacing: NdsSpacing.s200,
                children: [
                  for (final (name, icon) in group.value)
                    Container(
                      width: 124,
                      padding: const .all(NdsSpacing.s200),
                      decoration: BoxDecoration(
                        border: .all(color: c.borderDefault),
                        borderRadius: const .all(.circular(NdsRadius.r050)),
                      ),
                      child: Column(
                        children: [
                          NdsIcon(icon, size: 24),
                          const SizedBox(height: NdsSpacing.s100),
                          Text(
                            'NdsIcons.\n$name',
                            textAlign: .center,
                            style: t.utilityCaption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: NdsSpacing.s500),
        ],
        const DocSection(
          title: 'Weights',
          children: [
            DocParagraph(
              'Fill is the default, because solid shapes stay clear on small, low-resolution screens and in bright light.',
            ),
            DocTable(
              columns: ['Weight', 'Used for'],
              rows: [
                ['Fill', 'Every icon by default.'],
                [
                  'Bold',
                  'Line-only icons whose Fill version changes shape: caret, close, menu, plus, minus, check and search.',
                ],
                ['Regular', 'Only the arrow and the spinner, which look too heavy in Fill.'],
              ],
            ),
            DocParagraph('Selected or active states use colour or a background, never a different weight.'),
          ],
        ),
        gap,
        DocSection(
          title: 'Sizes',
          children: [
            const DocParagraph('Icons are drawn at 24px. Size them to match the text beside them.'),
            Wrap(
              spacing: NdsSpacing.s400,
              runSpacing: NdsSpacing.s200,
              crossAxisAlignment: .center,
              children: [
                for (final (size, label, style) in [
                  (24.0, '24px · standalone', t.bodyLarge),
                  (NdsIconSize.md, '20px · NdsIconSize.md', t.bodyMedium),
                  (NdsIconSize.sm, '16px · NdsIconSize.sm', t.bodySmall),
                ])
                  Row(
                    mainAxisSize: .min,
                    children: [
                      NdsIcon(NdsIcons.calendar, size: size),
                      const SizedBox(width: NdsSpacing.s100),
                      Text(label, style: style),
                    ],
                  ),
              ],
            ),
          ],
        ),
        gap,
        DocSection(
          title: 'Status icons',
          children: [
            const DocParagraph(
              'Each status has its own shape, so it still works without colour, in high-contrast mode and in print. '
              'Always start the message with words that say which it is.',
            ),
            Wrap(
              spacing: NdsSpacing.s400,
              runSpacing: NdsSpacing.s200,
              children: [
                for (final (label, shape, icon, color) in [
                  ('Information', 'Circle with i', NdsIcons.info, c.info.surface),
                  ('Success', 'Circle with a tick', NdsIcons.success, c.success.surface),
                  ('Warning', 'Triangle, like road signs', NdsIcons.warning, c.warning.surface),
                  ('Error', 'Circle with !', NdsIcons.error, c.error.surface),
                ])
                  Row(
                    mainAxisSize: .min,
                    children: [
                      NdsIcon(icon, size: 24, color: color),
                      const SizedBox(width: NdsSpacing.s100),
                      Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(label, style: t.labelMediumEmphasized),
                          Text(shape, style: t.utilityCaption.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Using icons',
          children: [
            DocTable(
              columns: ['Rule', 'How'],
              rows: [
                ['Put words next to icons', 'Every icon sits next to text that says the same thing.'],
                [
                  'Only four stand alone',
                  'Search, menu, close and phone may appear without visible text. Each needs a `semanticLabel`.',
                ],
                [
                  'Use text colour or brand green',
                  'Icons take the colour of the text beside them, or brand green. Status icons use their status colour.',
                ],
                ['One meaning per icon', 'Don\'t use the shield for privacy or the warning triangle for errors.'],
                ['Nigerian context only', 'No foreign currency symbols or culture-specific images. Use ₦ for money.'],
                ['Don\'t mix sets', 'Only icons from `NdsIcons`. Don\'t draw or import others.'],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Brand marks',
          children: [
            DocParagraph(
              'Facebook, Instagram, LinkedIn, X and YouTube are the only icons not from Phosphor. They are the official '
              'marks, one colour, used only to link to an organisation\'s own accounts.',
            ),
            DocBullets(
              items: [
                'Use as supplied: don\'t redraw, crop, recolour or restyle a brand mark.',
                'Black on light backgrounds, white on dark. Full brand colour only in share buttons.',
                'Name the link with the brand, for example “NITDA on LinkedIn”.',
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Accessibility',
          children: [
            DocBullets(
              items: [
                'Icons next to text are decorative: leave `semanticLabel` empty so nothing is read twice.',
                'Icon-only buttons have an accessible name, such as “Close” or “Open menu” (WCAG 1.1.1, 4.1.2).',
                'Tap targets are at least 24 × 24px, and 44 × 44px for menu and close on mobile. Padding makes up the size (WCAG 2.5.8).',
                'Icons that carry meaning reach 3:1 against their background (WCAG 1.4.11).',
                '`NdsSpinner` stops rotating when reduced motion is on, and “Loading…” is announced in text.',
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Usage',
          children: [
            CodeBlock(
              code:
                  "NdsIcon(NdsIcons.calendar, size: NdsIconSize.md)\n\n"
                  "NdsIcon(NdsIcons.warning, semanticLabel: 'Warning', color: theme.colors.warning.surface)",
            ),
          ],
        ),
      ],
    );
  }
}

const _arms = '''// Bundle the approved artwork from design.gov.ng; this package doesn't ship it.
Image.asset(
  'assets/coat_of_arms/full_colour.png',
  height: 56, // Set the height; the width follows.
  semanticLabel: 'Coat of arms of Nigeria',
  // Inside a home link that also shows the organisation name, hide it
  // from screen readers so the name isn't read twice:
  // excludeFromSemantics: true,
)''';

final coatOfArmsDoc = ComponentDoc(
  slug: 'coat_of_arms',
  designUrl: 'https://www.design.gov.ng/foundations/coat-of-arms/',
  title: 'Coat of arms',
  description:
      'The National Coat of Arms marks a service as official, so it appears the same way everywhere. '
      'Use the approved artwork, pick the version for the background, and never alter it.',
  body: (context) => const _CoatOfArmsBody(),
);

class _CoatOfArmsBody extends StatelessWidget {
  const _CoatOfArmsBody();

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: NdsSpacing.s600);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const NdsAlert(
          status: .info,
          title: 'This package doesn\'t include the artwork',
          message:
              'The arms are protected by the Flags and Coat of Arms Act. Download the approved PNG or SVG files '
              'from the Coat of arms page on design.gov.ng and bundle them as assets in your own app.',
        ),
        gap,
        const DocSection(
          title: 'Versions',
          children: [
            DocParagraph('Six approved versions. Full colour is the default.'),
            DocTable(
              columns: ['Version', 'On', 'Use'],
              rows: [
                [
                  'Full colour',
                  'White or very light backgrounds',
                  'The default everywhere. The only version allowed in the masthead.',
                ],
                ['Greyscale', 'White or light grey backgrounds', 'Greyscale print, such as newspapers.'],
                ['Mono black', 'White or light backgrounds', 'One-colour print, stamps, engraving and embossing.'],
                ['Mono green', 'White or light backgrounds', 'One-colour print with green ink only.'],
                [
                  'Reversed on green',
                  'Naija Green',
                  'White only, with see-through gaps. Report covers, banners and slides. Never the masthead.',
                ],
                [
                  'Reversed on dark',
                  'Black or very dark backgrounds',
                  'White only, with see-through gaps. Dark footers, video end cards and dark slides.',
                ],
              ],
            ),
            DocParagraph(
              'The three Outline versions are still a work in progress. Use Mono black, Mono green or Reversed on green '
              'until they are approved.',
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Choosing a version',
          children: [
            DocParagraph(
              'Match the version to what sits behind it. If nothing reads clearly, put Full colour on a white panel.',
            ),
            DocTable(
              columns: ['Background', 'Use', 'Avoid'],
              rows: [
                [
                  'White or light neutral',
                  'Full colour',
                  'Reversed versions: they are white only and disappear on white',
                ],
                ['Naija Green', 'Reversed on green', 'Full colour: the green parts disappear'],
                ['Black or very dark', 'Reversed on dark', 'Full colour and Mono black'],
                [
                  'Photos, patterns or gradients',
                  'Full colour on a white panel, with clear space inside the panel',
                  'Any version placed straight on the image',
                ],
                ['One-colour print', 'Mono black, or Mono green with green ink', 'Greyscale and Full colour'],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Clear space and minimum size',
          children: [
            DocParagraph(
              'Keep X clear on every side, where X is a quarter of the arms\' height. No text, edges or other logos go '
              'inside it. At 56px tall (the desktop masthead), X is 14px. These values are proposed and waiting for sign-off.',
            ),
            _ClearSpaceDiagram(),
            DocTable(
              columns: ['Where', 'Minimum height', 'Note'],
              rows: [
                ['Screens', '32px', 'The smallest the full arms may appear anywhere.'],
                ['Masthead', '40px mobile, 56px desktop', 'Follows the masthead work.'],
                ['Print', '15mm', 'Letterheads, forms and certificates.'],
                [
                  'Favicons and app icons',
                  'Don\'t use the full arms',
                  'At 16–32px the arms can\'t be read. A simplified mark needs approval first.',
                ],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Placement',
          children: [
            DocTable(
              columns: ['Where', 'Version', 'Position and size'],
              rows: [
                [
                  'Masthead',
                  'Full colour, always',
                  'Top left, before the organisation name, vertically centred with it.',
                ],
                [
                  'Footer',
                  'Full colour on light, Reversed on dark on dark',
                  'Beside the ownership line, smaller than in the masthead.',
                ],
                [
                  'Documents and letterheads',
                  'Full colour, or Mono black for one-colour print',
                  'Top centre, at least 15mm tall.',
                ],
                [
                  'Social profile images',
                  'Full colour on white',
                  'Centred, with the clear space inside the circular crop.',
                ],
                ['Partner logo rows', 'Full colour', 'First in the row, never smaller than the partner logos.'],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Don\'t',
          children: [
            DocTable(
              columns: ['Rule', 'Why'],
              rows: [
                [
                  'Don\'t alter it',
                  'Never recolour, stretch, crop, rotate, outline or redraw the arms. Keep the aspect ratio.',
                ],
                ['Don\'t add effects', 'No shadows, glows, gradients or lowered opacity.'],
                ['Don\'t animate it', 'Not as a loading spinner or in motion. Use `NdsSpinner` for loading.'],
                ['Don\'t place it on images', 'Put it on a solid background, or Full colour on a white panel.'],
                [
                  'Don\'t use unofficial artwork',
                  'Only the approved files. No downloads from elsewhere on the internet.',
                ],
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'Accessibility',
          children: [
            DocBullets(
              items: [
                'The label is “Coat of arms of Nigeria”. When the arms and the organisation name share one home link, exclude the arms from semantics so the name isn\'t read twice.',
                'The arms stand out from their background by at least 3:1 (WCAG 1.4.11). Choose the version by background.',
                'The masthead stays light in dark mode, so Full colour always shows. Elsewhere, use Reversed on dark on dark surfaces.',
                'Set the height and let the width follow, so the arms never stretch when text is scaled.',
                'The arms are never the only sign a service is official; the banner text says so too.',
              ],
            ),
          ],
        ),
        gap,
        const DocSection(
          title: 'In Flutter',
          children: [CodeBlock(code: _arms)],
        ),
      ],
    );
  }
}

/// Shows the clear-space rule with a placeholder in place of the artwork.
class _ClearSpaceDiagram extends StatelessWidget {
  const _ClearSpaceDiagram();

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    const height = 112.0;
    const x = height / 4;
    return Align(
      alignment: .centerLeft,
      child: Container(
        padding: const .all(x),
        decoration: BoxDecoration(
          color: c.info.background,
          border: .all(color: c.info.border),
        ),
        child: Container(
          width: height * 0.9,
          height: height,
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            border: .all(color: c.borderStrong),
          ),
          alignment: .center,
          child: Text(
            'Arms\n(height H)\nX = H ÷ 4',
            textAlign: .center,
            style: theme.typography.utilityCaption.copyWith(color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}

final List<DocGroup> foundationGroups = [
  DocGroup(title: 'Get started', pages: [introductionDoc, principlesDoc, playgroundDoc, themingDoc, materialDoc]),
  DocGroup(title: 'Foundations', pages: [colourDoc, typographyDoc, spacingDoc, iconsDoc, coatOfArmsDoc]),
];
