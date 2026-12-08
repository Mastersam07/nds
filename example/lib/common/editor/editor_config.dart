import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nds_flutter/nds_flutter.dart';

enum BrandPreset {
  naijaGreen('Naija Green', 'Published NDS scale'),
  naijaRed('Naija Red', 'Derived from #D32F2F'),
  naijaYellow('Naija Yellow', 'Derived from #CA8A04'),
  custom('Custom', 'Derived from your colour');

  const BrandPreset(this.label, this.note);

  final String label;
  final String note;
}

enum EditorFont {
  inter('Inter'),
  notoSans('Noto Sans'),
  openSans('Open Sans'),
  sourceSans3('Source Sans 3'),
  system('System font');

  const EditorFont(this.label);

  final String label;

  static final Map<EditorFont, TextStyle Function(TextStyle)> _builders = {};

  /// Cached so the theme's builder keeps its identity between rebuilds.
  TextStyle Function(TextStyle)? get builder => this == EditorFont.system
      ? null
      : _builders[this] ??= (style) => GoogleFonts.getFont(label, textStyle: style);

  Future<void> load() async {
    if (this == EditorFont.system) return;
    GoogleFonts.getFont(label);
    GoogleFonts.getFont(label, fontWeight: FontWeight.w500);
    GoogleFonts.getFont(label, fontWeight: FontWeight.w600);
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3), onTimeout: () => const []);
  }
}

@immutable
class EditorConfig {
  const EditorConfig({
    this.brand = BrandPreset.naijaGreen,
    this.customSeed = const Color(0xFF0B5CAD),
    this.font = EditorFont.inter,
    this.textScale = 1,
    this.device,
    this.reduceMotion = false,
  });

  final BrandPreset brand;
  final Color customSeed;
  final EditorFont font;
  final double textScale;

  /// Null follows the window.
  final NdsDevice? device;
  final bool reduceMotion;

  bool get isDefault => this == const EditorConfig();

  NdsBrandScale get scale => switch (brand) {
        BrandPreset.naijaGreen => NdsBrandScale.naijaGreen,
        BrandPreset.naijaRed => NdsBrandScale.naijaRed,
        BrandPreset.naijaYellow => NdsBrandScale.naijaYellow,
        BrandPreset.custom => NdsBrandScale.fromSeed(customSeed),
      };

  NdsColors get colors =>
      brand == BrandPreset.naijaGreen ? NdsColors.naijaGreen : NdsColors.naijaGreen.withBrand(scale);

  NdsThemeData build() => NdsThemeData(colors: colors, fontBuilder: font.builder);

  EditorConfig copyWith({
    BrandPreset? brand,
    Color? customSeed,
    EditorFont? font,
    double? textScale,
    NdsDevice? Function()? device,
    bool? reduceMotion,
  }) {
    return EditorConfig(
      brand: brand ?? this.brand,
      customSeed: customSeed ?? this.customSeed,
      font: font ?? this.font,
      textScale: textScale ?? this.textScale,
      device: device != null ? device() : this.device,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }

  /// The Dart that reproduces this theme in an app.
  String toDart() {
    final hex = '0x${customSeed.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')}';
    final colors = switch (brand) {
      BrandPreset.naijaGreen => null,
      BrandPreset.naijaRed => 'NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaRed)',
      BrandPreset.naijaYellow => 'NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaYellow)',
      BrandPreset.custom => 'NdsColors.naijaGreen.withBrand(\n    NdsBrandScale.fromSeed(const Color($hex)),\n  )',
    };
    final lines = <String>[
      if (colors != null) '  colors: $colors,',
      if (font != EditorFont.system) '  fontBuilder: (style) => GoogleFonts.${_camel(font.label)}(textStyle: style),',
    ];
    final theme = lines.isEmpty ? 'NdsThemeData()' : 'NdsThemeData(\n${lines.join('\n')}\n)';
    final app = StringBuffer('final theme = $theme;\n\nNdsApp(\n  theme: theme,\n');
    if (device != null) app.write('  device: NdsDevice.${device!.name},\n');
    app.write('  home: const HomePage(),\n);');
    return app.toString();
  }

  static String _camel(String label) {
    final words = label.split(' ');
    return words.first.toLowerCase() + words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1)).join();
  }

  @override
  bool operator ==(Object other) =>
      other is EditorConfig &&
      other.brand == brand &&
      other.customSeed == customSeed &&
      other.font == font &&
      other.textScale == textScale &&
      other.device == device &&
      other.reduceMotion == reduceMotion;

  @override
  int get hashCode => Object.hash(brand, customSeed, font, textScale, device, reduceMotion);
}

/// The editor's configuration and whether its panel is open, for the
/// whole app.
class EditorController extends ChangeNotifier {
  EditorConfig _config = const EditorConfig();
  bool _open = false;
  NdsThemeData _theme = const EditorConfig().build();

  EditorConfig get config => _config;
  bool get open => _open;

  /// Rebuilt only when the configuration changes, so resizing the window
  /// does not rebuild every themed widget.
  NdsThemeData get theme => _theme;

  Future<void> update(EditorConfig next) async {
    if (next == _config) return;
    if (next.font != _config.font) await next.font.load();
    _config = next;
    _theme = next.build();
    notifyListeners();
  }

  void toggle() {
    _open = !_open;
    notifyListeners();
  }

  void close() {
    if (!_open) return;
    _open = false;
    notifyListeners();
  }
}

class EditorScope extends InheritedNotifier<EditorController> {
  const EditorScope({super.key, required EditorController controller, required super.child})
      : super(notifier: controller);

  static EditorController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EditorScope>()!.notifier!;
}
