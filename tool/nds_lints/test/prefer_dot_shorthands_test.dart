import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:nds_lints/src/prefer_dot_shorthands.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferDotShorthandsTest);
  });
}

/// Stand-ins for the Flutter shapes the rule must handle.
const _shapes = r'''
enum Size { min, max }

abstract class Insets {
  const Insets();
  const factory Insets.all(double v) = EdgeInsets.all;
  static const Insets zero = EdgeInsets.zero;
}

class EdgeInsets extends Insets {
  const EdgeInsets.all(this.v);
  static const EdgeInsets zero = EdgeInsets.all(0);
  final double v;
}

class Gap {
  const Gap(this.v);
  static const Gap small = Gap(4);
  final double v;
}

class Holder {
  static const double s100 = 8;
  static const Gap small = Gap(2);
}

void box({Size? size, Insets? padding, Gap? gap, double? width}) {}
''';

@reflectiveTest
class PreferDotShorthandsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferDotShorthands();
    super.setUp();
  }

  static const _import = "import 'shapes.dart';\n";

  Future<void> _lints(String code, List<(int, int)> spans) async {
    newFile('$testPackageLibPath/shapes.dart', _shapes);
    await assertDiagnostics('$_import$code', [for (final (o, l) in spans) lint(_import.length + o, l)]);
  }

  Future<void> _clean(String code) async {
    newFile('$testPackageLibPath/shapes.dart', _shapes);
    await assertNoDiagnostics('$_import$code');
  }

  Future<void> test_enumArgument() async {
    await _lints('void f() => box(size: Size.min);', [(22, 4)]);
  }

  Future<void> test_redirectingConstructor() async {
    // Insets.all redirects to EdgeInsets.all, so `.all` is the same call.
    await _lints('void f() => box(padding: const EdgeInsets.all(8));', [(31, 10)]);
  }

  Future<void> test_sameConstant() async {
    // Insets.zero holds the same constant as EdgeInsets.zero.
    await _lints('void f() => box(padding: EdgeInsets.zero);', [(25, 10)]);
  }

  Future<void> test_switchCase() async {
    await _lints('int f(Size s) => switch (s) { Size.min => 0, Size.max => 1 };', [(30, 4), (45, 4)]);
  }

  Future<void> test_switchArmResult() async {
    // The arm's result takes the context of the whole switch: here, the return type.
    await _lints('Insets f(Size s) => switch (s) { .min => EdgeInsets.zero, .max => const EdgeInsets.all(8) };', [
      (41, 10),
      (72, 10),
    ]);
  }

  Future<void> test_logicalOrPattern() async {
    await _lints('int f(Size s) => switch (s) { Size.min || Size.max => 0 };', [(30, 4), (42, 4)]);
  }

  Future<void> test_equality() async {
    await _lints('bool f(Size s) => s == Size.min;', [(23, 4)]);
  }

  Future<void> test_typedVariable() async {
    await _lints('void f() { Size s = Size.max; }', [(20, 4)]);
  }

  Future<void> test_differentValueInContextType() async {
    // `.small` would find Gap.small (4), not Holder.small (2).
    await _clean('void f() => box(gap: Holder.small);');
  }

  Future<void> test_staticHolderClass() async {
    await _clean('void f() => box(width: Holder.s100);');
  }

  Future<void> test_noContextType() async {
    await _clean('void f() { final s = Size.min; print(s); }');
  }

  Future<void> test_chainedAccess() async {
    await _clean('void f() => box(width: EdgeInsets.zero.v);');
  }

  Future<void> test_unnamedConstructor() async {
    await _clean('void f() => box(gap: Gap(1));');
  }

  Future<void> test_selfReference() async {
    // `= .zero` inside Insets would make Insets.zero refer to itself.
    newFile('$testPackageLibPath/shapes.dart', _shapes);
    await assertDiagnostics(_shapes, [lint(_shapes.indexOf('EdgeInsets.all(0)'), 10)]);
  }

  Future<void> test_alreadyShorthand() async {
    await _clean('void f() => box(size: .min);');
  }
}
