import 'package:example/common/code_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';
import 'package:syntax_highlight/syntax_highlight.dart';
import 'package:url_launcher/url_launcher.dart';

/// One documented page: what the sidebar lists and a doc page renders.
class ComponentDoc {
  const ComponentDoc({
    required this.slug,
    required this.title,
    required this.description,
    this.examples = const [],
    this.props = const [],
    this.guidance = const [],
    this.body,
    this.specName,
    this.designUrl,
  });

  /// Stable identifier, the URL path and the examples' directory name.
  final String slug;
  final String title;

  /// One or two sentences under the title. `backticks` render as code.
  final String description;
  final List<ComponentExample> examples;

  final List<PropDoc> props;

  /// When to use it and how to write for it, from the NDS guidance.
  final List<String> guidance;

  final WidgetBuilder? body;

  /// The matching `@nigerian-design-system/component-spec` name.
  final String? specName;

  /// The page's guidance on design.gov.ng.
  final String? designUrl;
}

/// One example: a live preview plus the source file it lives in.
///
/// The code shown is the actual file, `lib/docs/examples/<slug>/<id>.dart`,
/// bundled as an asset, so it cannot drift from what runs.
class ComponentExample {
  const ComponentExample({
    required this.id,
    required this.title,
    this.description,
    required this.builder,
    this.minPreviewHeight = 200,
  });

  final String id;
  final String title;
  final String? description;
  final WidgetBuilder builder;
  final double minPreviewHeight;

  String assetPath(String slug) => 'lib/docs/examples/$slug/$id.dart';
}

class PropDoc {
  const PropDoc(this.name, this.type, this.description, {this.defaultValue});

  final String name;
  final String type;
  final String description;
  final String? defaultValue;
}

class DocGroup {
  const DocGroup({required this.title, required this.pages});

  final String title;
  final List<ComponentDoc> pages;
}

/// Loads the Dart grammar and a dark theme once, before the app runs.
class CodeHighlighter {
  CodeHighlighter._();

  static Highlighter? _dart;
  static final Map<String, TextSpan> _cache = {};

  static Future<void> ensureInitialized() async {
    if (_dart != null) return;
    await Highlighter.initialize(['dart']);
    final theme = await HighlighterTheme.loadDarkTheme();
    _dart = Highlighter(language: 'dart', theme: theme);
  }

  static TextSpan highlight(String code) {
    final highlighter = _dart;
    if (highlighter == null) return TextSpan(text: code);
    return _cache[code] ??= highlighter.highlight(code);
  }
}

/// A dark code block with a copy button. Dark on every page: code is a
/// terminal-like artefact, not part of the themed page.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, this.maxHeight = 480});

  static Widget asset(String assetPath) => _AssetCodeBlock(assetPath: assetPath);

  final String code;
  final double? maxHeight;

  static const Color background = Color(0xFF0F1A14);

  @override
  Widget build(BuildContext context) {
    Widget content = SingleChildScrollView(
      padding: const EdgeInsets.all(NdsSpacing.s200),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text.rich(
          CodeHighlighter.highlight(code.trimRight()),
          style: CodeStyle.block.copyWith(color: const Color(0xFFE4E4E7)),
        ),
      ),
    );
    if (maxHeight != null) {
      content = ConstrainedBox(constraints: BoxConstraints(maxHeight: maxHeight!), child: content);
    }
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: background,
        borderRadius: BorderRadius.all(Radius.circular(NdsRadius.r100)),
      ),
      child: Stack(
        children: [
          content,
          PositionedDirectional(top: NdsSpacing.s100, end: NdsSpacing.s100, child: _CopyButton(code: code)),
        ],
      ),
    );
  }
}

class _AssetCodeBlock extends StatefulWidget {
  const _AssetCodeBlock({required this.assetPath});

  final String assetPath;

  @override
  State<_AssetCodeBlock> createState() => _AssetCodeBlockState();
}

class _AssetCodeBlockState extends State<_AssetCodeBlock> {
  late Future<String> _code = rootBundle.loadString(widget.assetPath);

  @override
  void didUpdateWidget(_AssetCodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) _code = rootBundle.loadString(widget.assetPath);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _code,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CodeBlock(code: '// Missing source asset: ${widget.assetPath}\n// Add its folder to the example pubspec assets.');
        }
        if (!snapshot.hasData) {
          return const SizedBox(height: 120, child: Center(child: NdsSpinner()));
        }
        return CodeBlock(code: snapshot.data!);
      },
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.code});

  final String code;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    return NdsPressable(
      semanticLabel: _copied ? 'Copied' : 'Copy code',
      excludeChildSemantics: true,
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: widget.code));
        if (!mounted) return;
        setState(() => _copied = true);
        Future<void>.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _copied = false);
        });
      },
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        gapColor: CodeBlock.background,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: s.hovered ? const Color(0x1FFFFFFF) : null,
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
          ),
          alignment: Alignment.center,
          child: NdsIcon(
            _copied ? NdsIcons.check : NdsIcons.copy,
            size: NdsIconSize.sm,
            color: const Color(0xFFD4D4D8),
          ),
        ),
      ),
    );
  }
}

/// Splits `backtick` spans out as inline code.
List<InlineSpan> docSpans(BuildContext context, String text) {
  final theme = NdsTheme.of(context);
  final code = CodeStyle.inline.copyWith(
    color: theme.colors.textPrimary,
    backgroundColor: theme.colors.surfaceContainer,
  );
  final parts = text.split('`');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty) TextSpan(text: parts[i], style: i.isOdd ? code : null),
  ];
}

class DocParagraph extends StatelessWidget {
  const DocParagraph(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Text.rich(
      TextSpan(children: docSpans(context, text)),
      style: style ?? theme.typography.bodyMedium.copyWith(color: theme.colors.textPrimary),
    );
  }
}

class DocSection extends StatelessWidget {
  const DocSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: theme.typography.headlineSmall)),
        for (final child in children) ...[const SizedBox(height: NdsSpacing.s150), child],
      ],
    );
  }
}

class DocBullets extends StatelessWidget {
  const DocBullets({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final style = theme.typography.bodyMedium.copyWith(color: theme.colors.textPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: NdsSpacing.s100),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•', style: style),
                const SizedBox(width: NdsSpacing.s150),
                Expanded(child: Text.rich(TextSpan(children: docSpans(context, item)), style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A table of prose. The first column hugs its content.
class DocTable extends StatelessWidget {
  const DocTable({super.key, required this.columns, required this.rows});

  final List<String> columns;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final border = BorderSide(color: c.borderSubtle);
    Widget cell(String text, {required bool header}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: NdsSpacing.s150),
          child: Text.rich(
            TextSpan(children: docSpans(context, text)),
            style: header
                ? t.labelMediumEmphasized.copyWith(color: c.textPrimary)
                : t.bodySmall.copyWith(color: c.textPrimary),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 560, maxWidth: 880),
        child: Container(
          decoration: BoxDecoration(
            border: Border.fromBorderSide(border),
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r100)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Table(
            columnWidths: const {0: IntrinsicColumnWidth()},
            border: TableBorder(horizontalInside: border),
            children: [
              TableRow(
                decoration: BoxDecoration(color: c.surfaceSubtle),
                children: [for (final col in columns) cell(col, header: true)],
              ),
              for (final row in rows) TableRow(children: [for (final v in row) cell(v, header: false)]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The live-preview stage: a bordered canvas the component sits on.
class ExamplePreview extends StatelessWidget {
  const ExamplePreview({super.key, required this.child, this.minHeight = 200});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final padding = theme.layout.isMobile ? NdsSpacing.s200 : NdsSpacing.s400;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: theme.colors.surfaceCanvas,
        border: Border.all(color: theme.colors.borderSubtle),
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r100)),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Heading, description and a Preview / Code tab pair.
class DocExample extends StatefulWidget {
  const DocExample({super.key, required this.slug, required this.example});

  final String slug;
  final ComponentExample example;

  @override
  State<DocExample> createState() => _DocExampleState();
}

class _DocExampleState extends State<DocExample> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final example = widget.example;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(example.title, style: theme.typography.titleLarge)),
        if (example.description != null) ...[
          const SizedBox(height: NdsSpacing.s050),
          DocParagraph(
            example.description!,
            style: theme.typography.bodyMedium.copyWith(color: theme.colors.textSecondary),
          ),
        ],
        const SizedBox(height: NdsSpacing.s100),
        NdsTabs(
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
          semanticLabel: '${example.title} example',
          tabs: [
            NdsTab(
              label: 'Preview',
              showHeading: false,
              content: ExamplePreview(
                minHeight: example.minPreviewHeight,
                child: Builder(builder: example.builder),
              ),
            ),
            NdsTab(
              label: 'Code',
              showHeading: false,
              content: CodeBlock.asset(example.assetPath(widget.slug)),
            ),
          ],
        ),
      ],
    );
  }
}

/// The standard page: title, lead, examples, guidance, props.
class ComponentDocPage extends StatelessWidget {
  const ComponentDocPage({super.key, required this.doc});

  final ComponentDoc doc;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final margin = theme.layout.isMobile ? NdsSpacing.s200 : NdsSpacing.s400;
    return SingleChildScrollView(
      key: PageStorageKey('docs-${doc.slug}'),
      padding: EdgeInsets.symmetric(horizontal: margin, vertical: NdsSpacing.s400),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(doc.title, style: theme.typography.headlineLarge)),
              const SizedBox(height: NdsSpacing.s100),
              DocParagraph(doc.description, style: theme.typography.bodyLarge.copyWith(color: c.textSecondary)),
              if (doc.specName != null) ...[
                const SizedBox(height: NdsSpacing.s150),
                Wrap(spacing: NdsSpacing.s100, runSpacing: NdsSpacing.s100, children: [
                  NdsBadge(label: 'NDS ${doc.specName}', variant: NdsBadgeVariant.success, icon: NdsIcons.shieldCheck),
                  const NdsBadge(label: 'Widgets layer only'),
                ]),
              ],
              if (doc.designUrl case final url?) ...[
                const SizedBox(height: NdsSpacing.s150),
                DesignGuidanceLink(url: url),
              ],
              const SizedBox(height: NdsSpacing.s400),
              for (final example in doc.examples) ...[
                DocExample(slug: doc.slug, example: example),
                const SizedBox(height: NdsSpacing.s600),
              ],
              if (doc.guidance.isNotEmpty) ...[
                DocSection(title: 'Guidance', children: [DocBullets(items: doc.guidance)]),
                const SizedBox(height: NdsSpacing.s600),
              ],
              if (doc.props.isNotEmpty) ...[
                DocSection(
                  title: 'Properties',
                  children: [
                    DocTable(
                      columns: const ['Name', 'Type', 'Default', 'Description'],
                      rows: [
                        for (final p in doc.props) ['`${p.name}`', '`${p.type}`', p.defaultValue ?? '–', p.description],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: NdsSpacing.s600),
              ],
              if (doc.body != null) Builder(builder: doc.body!),
            ],
          ),
        ),
      ),
    );
  }
}

/// Links a docs page to its guidance on design.gov.ng.
class DesignGuidanceLink extends StatelessWidget {
  const DesignGuidanceLink({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .centerLeft,
      child: NdsLink(
        label: 'Read the guidance on design.gov.ng',
        trailingIcon: NdsIcons.externalLink,
        onPressed: () => launchUrl(Uri.parse(url)),
      ),
    );
  }
}
