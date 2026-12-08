import 'package:example/common/editor/editor_config.dart';
import 'package:example/docs/docs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

/// The theme editor. It restyles the whole app, not a preview pane.
///
/// The panel itself keeps the default theme at an unscaled text size, so it
/// stays readable whatever is being edited.
class CustomizerPanel extends StatelessWidget {
  const CustomizerPanel({super.key});

  static const double width = 360;

  static final NdsThemeData _chrome = NdsThemeData();

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: NdsTheme(
        data: _chrome,
        responsive: false,
        child: const _Panel(),
      ),
    );
  }
}

class _Panel extends StatefulWidget {
  const _Panel();

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  late final TextEditingController _hex = TextEditingController();
  String? _hexError;

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _applyHex(EditorController editor, String text) {
    final cleaned = text.replaceAll('#', '').trim();
    final value = int.tryParse(cleaned, radix: 16);
    if (cleaned.length != 6 || value == null) {
      setState(() => _hexError = 'Enter a colour as 6 hex digits, like 0B5CAD');
      return;
    }
    setState(() => _hexError = null);
    editor.update(editor.config.copyWith(brand: BrandPreset.custom, customSeed: Color(0xFF000000 | value)));
  }

  @override
  Widget build(BuildContext context) {
    final editor = EditorScope.of(context);
    final config = editor.config;
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final edited = config.colors;

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: NdsSpacing.s400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title.toUpperCase(), style: t.utilityOverline.copyWith(color: c.textSecondary)),
              const SizedBox(height: NdsSpacing.s150),
              ...children,
            ],
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        border: BorderDirectional(start: BorderSide(color: c.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 56,
            padding: const EdgeInsetsDirectional.only(start: NdsSpacing.s200, end: NdsSpacing.s100),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderDefault))),
            child: Row(
              children: [
                Expanded(child: Text('Customise', style: t.titleSmall)),
                if (!config.isDefault)
                  NdsButton(
                    label: 'Reset',
                    size: NdsButtonSize.sm,
                    variant: NdsButtonVariant.tertiary,
                    onPressed: () {
                      _hex.clear();
                      editor.update(const EditorConfig());
                    },
                  ),
                const SizedBox(width: NdsSpacing.s100),
                NdsButton.icon(
                  icon: NdsIcons.close,
                  semanticLabel: 'Close the theme editor',
                  variant: NdsButtonVariant.tertiary,
                  size: NdsButtonSize.sm,
                  onPressed: editor.close,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(NdsSpacing.s200),
              children: [
                section('Brand', [
                  NdsRadioGroup<BrandPreset>(
                    legend: 'Brand colour',
                    hint: 'Sets the main action, links, the focus ring and selected states.',
                    options: [
                      for (final b in BrandPreset.values) NdsRadioOption(value: b, label: '${b.label}  ·  ${b.note}'),
                    ],
                    value: config.brand,
                    onChanged: (b) => editor.update(config.copyWith(brand: b)),
                  ),
                  if (config.brand == BrandPreset.custom) ...[
                    const SizedBox(height: NdsSpacing.s200),
                    NdsTextInput(
                      label: 'Hex colour',
                      controller: _hex,
                      prefixText: '#',
                      width: 180,
                      maxLength: 6,
                      placeholder: '0B5CAD',
                      errorText: _hexError,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (v) => _applyHex(editor, v),
                      onChanged: (v) {
                        if (v.length == 6) _applyHex(editor, v);
                      },
                    ),
                  ],
                  const SizedBox(height: NdsSpacing.s200),
                  _ScaleStrip(scale: config.scale),
                ]),
                section('Type', [
                  NdsSelect<EditorFont>(
                    label: 'Font',
                    hint: 'NDS uses Inter, or the system font where Inter is not available.',
                    options: [for (final f in EditorFont.values) NdsOption(value: f, label: f.label)],
                    value: config.font,
                    onChanged: (f) => editor.update(config.copyWith(font: f)),
                  ),
                  const SizedBox(height: NdsSpacing.s300),
                  NdsRadioGroup<double>(
                    legend: 'Text size',
                    hint: 'Check every screen at 200% before release.',
                    direction: Axis.horizontal,
                    options: const [
                      NdsRadioOption(value: 1, label: '100%'),
                      NdsRadioOption(value: 1.3, label: '130%'),
                      NdsRadioOption(value: 1.5, label: '150%'),
                      NdsRadioOption(value: 2, label: '200%'),
                    ],
                    value: config.textScale,
                    onChanged: (v) => editor.update(config.copyWith(textScale: v)),
                  ),
                ]),
                section('Layout', [
                  NdsRadioGroup<NdsDevice?>(
                    legend: 'Device',
                    hint: 'Pins the type scale and grid, and frames the page at that width.',
                    direction: Axis.horizontal,
                    options: const [
                      NdsRadioOption(value: null, label: 'Auto'),
                      NdsRadioOption(value: NdsDevice.mobile, label: 'Mobile'),
                      NdsRadioOption(value: NdsDevice.tablet, label: 'Tablet'),
                      NdsRadioOption(value: NdsDevice.desktop, label: 'Desktop'),
                    ],
                    value: config.device,
                    onChanged: (d) => editor.update(config.copyWith(device: () => d)),
                  ),
                  const SizedBox(height: NdsSpacing.s300),
                  NdsToggle(
                    label: 'Reduce motion',
                    value: config.reduceMotion,
                    hint: 'Turns transitions into cuts, as the system setting does.',
                    onChanged: (v) => editor.update(config.copyWith(reduceMotion: v)),
                  ),
                ]),
                section('Contrast', [
                  _ContrastRow(label: 'Label on the main action', fg: edited.primary.text, bg: edited.primary.base, min: 4.5),
                  _ContrastRow(label: 'Main action on the page', fg: edited.primary.base, bg: edited.surfaceCanvas, min: 3),
                  _ContrastRow(label: 'Link on the page', fg: edited.textLink, bg: edited.surfaceCanvas, min: 4.5),
                  _ContrastRow(label: 'Focus ring on the page', fg: edited.borderFocus, bg: edited.surfaceCanvas, min: 3),
                  _ContrastRow(label: 'Current page number', fg: edited.brand900, bg: edited.primary.subtle, min: 4.5),
                ]),
                section('Export', [
                  DocParagraph(
                    'Paste into your app. Google fonts need the `google_fonts` package; '
                    'or bundle the font and set `fontFamily`.',
                    style: t.bodySmall.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: NdsSpacing.s100),
                  CodeBlock(code: config.toDart(), maxHeight: null),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScaleStrip extends StatelessWidget {
  const _ScaleStrip({required this.scale});

  final NdsBrandScale scale;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    const labels = ['50', '100', '200', '300', '400', '500', '600', '700', '800', '900', '950'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
          child: SizedBox(
            height: 32,
            child: Row(children: [for (final c in scale.steps) Expanded(child: ColoredBox(color: c))]),
          ),
        ),
        const SizedBox(height: NdsSpacing.s050),
        Row(
          children: [
            for (final l in labels)
              Expanded(
                child: Text(
                  l,
                  textAlign: TextAlign.center,
                  style: theme.typography.utilityCaption.copyWith(color: theme.colors.textSecondary, fontSize: 9),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ContrastRow extends StatelessWidget {
  const _ContrastRow({required this.label, required this.fg, required this.bg, required this.min});

  final String label;
  final Color fg;
  final Color bg;
  final double min;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final ratio = ndsContrast(fg, bg);
    final pass = ratio >= min;
    return Padding(
      padding: const EdgeInsets.only(bottom: NdsSpacing.s100),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 24,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
              border: Border.all(color: theme.colors.borderSubtle),
            ),
            alignment: Alignment.center,
            child: Text('Aa', style: theme.typography.labelSmall.copyWith(color: fg)),
          ),
          const SizedBox(width: NdsSpacing.s100),
          Expanded(child: Text(label, style: theme.typography.bodySmall)),
          Text('${ratio.toStringAsFixed(1)}:1', style: theme.typography.labelSmall),
          const SizedBox(width: NdsSpacing.s100),
          NdsBadge(
            label: pass ? 'Pass' : 'Fail',
            variant: pass ? NdsBadgeVariant.success : NdsBadgeVariant.error,
          ),
        ],
      ),
    );
  }
}
