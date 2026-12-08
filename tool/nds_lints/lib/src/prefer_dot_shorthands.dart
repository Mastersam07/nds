import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

/// Reports `Type.member` where the context type makes `Type` redundant, so
/// `.member` (a Dart 3.10 dot shorthand) means exactly the same thing.
///
/// "Exactly the same" is checked on the resolved code: the shorthand must
/// find the same enum value, static member or constructor, or a member of the
/// context type that forwards to it (like `EdgeInsetsGeometry.all`, which
/// redirects to `EdgeInsets.all`) or holds the same constant (like
/// `AlignmentGeometry.center`, which is `Alignment.center`).
///
/// The diagnostic covers only `Type`, so the fix deletes exactly that range.
class PreferDotShorthands extends AnalysisRule {
  static const LintCode code = LintCode(
    'prefer_dot_shorthands',
    "The type '{0}' can be inferred from the context.",
    correctionMessage: "Try removing '{0}' to use the dot shorthand '.{1}'.",
  );

  PreferDotShorthands()
    : super(
        name: 'prefer_dot_shorthands',
        description: 'Use a dot shorthand where the context type already names the type.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (!context.isFeatureEnabled(.dot_shorthands)) return;
    final visitor = _Visitor(this);
    registry.addPrefixedIdentifier(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  /// `MainAxisSize.min`, `Alignment.center`, `NdsColors.naijaGreen`.
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final type = node.prefix.element;
    if (type is! InterfaceElement) return;
    final member = node.identifier.element;
    if (member is! PropertyAccessorElement || !member.isStatic) return;
    final context = _contextElement(node);
    if (context == null) return;
    final candidate = context.getGetter(node.identifier.name);
    if (candidate == null || !candidate.isStatic) return;
    if (!_sameValue(candidate, member) || _declares(node, candidate.variable)) return;
    _report(node.prefix, type.name, node.identifier.name);
  }

  /// `EdgeInsets.all(8)`, `const BorderRadius.all(Radius.circular(4))`.
  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name = node.constructorName.name;
    if (name == null) return; // `.new(...)` reads worse than `Type(...)`.
    final namedType = node.constructorName.type;
    if (namedType.importPrefix != null || namedType.typeArguments != null) return;
    final type = namedType.element;
    if (type is! InterfaceElement) return;
    final constructor = node.constructorName.element;
    if (constructor == null) return;
    final context = _contextElement(node);
    if (context == null) return;
    final candidate = context.getNamedConstructor(name.name);
    if (candidate == null || !_sameConstructor(candidate, constructor) || _declares(node, candidate)) return;
    _report(namedType, type.name, name.name);
  }

  /// `Color.lerp(a, b, t)`: a static method returning the context type.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is! SimpleIdentifier || node.typeArguments != null) return;
    final type = target.element;
    if (type is! InterfaceElement) return;
    final method = node.methodName.element;
    if (method is! MethodElement || !method.isStatic) return;
    final context = _contextElement(node);
    if (context == null) return;
    final candidate = context.getMethod(node.methodName.name);
    if (candidate == null || candidate.baseElement != method.baseElement || _declares(node, candidate)) return;
    _report(target, type.name, node.methodName.name);
  }

  void _report(AstNode typeNode, String? typeName, String member) {
    rule.reportAtOffset(typeNode.offset, typeNode.length, arguments: [typeName ?? '', member]);
  }

  /// Whether [node] sits inside the declaration of [element], where the
  /// shorthand would make the declaration refer to itself, as in
  /// `static const Insets zero = EdgeInsets.zero;` inside `Insets`.
  bool _declares(AstNode node, Element element) {
    for (AstNode? n = node.parent; n != null; n = n.parent) {
      final declared = switch (n) {
        VariableDeclaration() => n.declaredFragment?.element,
        ConstructorDeclaration() => n.declaredFragment?.element,
        MethodDeclaration() => n.declaredFragment?.element,
        _ => null,
      };
      if (declared != null && declared.baseElement == element.baseElement) return true;
    }
    return false;
  }

  bool _sameValue(PropertyAccessorElement candidate, PropertyAccessorElement original) {
    if (candidate.baseElement == original.baseElement) return true;
    final a = candidate.variable;
    final b = original.variable;
    if (!a.isConst || !b.isConst) return false;
    final va = a.computeConstantValue();
    final vb = b.computeConstantValue();
    return va != null && va == vb;
  }

  bool _sameConstructor(ConstructorElement candidate, ConstructorElement original) {
    ConstructorElement? c = candidate;
    for (var i = 0; c != null && i < 8; i++) {
      if (c.baseElement == original.baseElement) return true;
      c = c.redirectedConstructor;
    }
    return false;
  }

  /// The class or enum Dart resolves a shorthand against at [node], or null
  /// where there is no usable context type.
  InterfaceElement? _contextElement(Expression node) => switch (_contextType(node)) {
    InterfaceType(:final element) => element,
    _ => null,
  };

  DartType? _contextType(Expression node) {
    final parent = node.parent;
    return switch (parent) {
      ArgumentList() => node.correspondingParameter?.type,
      NamedArgument() => parent.correspondingParameter?.type,
      ParenthesizedExpression() => _contextType(parent),
      ConditionalExpression() when node != parent.condition => _contextType(parent),
      VariableDeclaration(parent: VariableDeclarationList(type: final declared?)) when parent.initializer == node =>
        declared.type,
      AssignmentExpression(operator: Token(type: TokenType.EQ)) when parent.rightHandSide == node => parent.writeType,
      FormalParameterDefaultClause(parent: FormalParameter(:final declaredFragment)) => declaredFragment?.element.type,
      BinaryExpression(operator: Token(type: TokenType.EQ_EQ || TokenType.BANG_EQ)) when parent.rightOperand == node =>
        parent.leftOperand.staticType,
      ReturnStatement() => _declaredReturnType(parent),
      ExpressionFunctionBody() => _declaredReturnType(parent),
      ListLiteral(typeArguments: TypeArgumentList(arguments: [final element])) => element.type,
      ConstantPattern() => _scrutineeType(parent),
      SwitchExpressionCase(parent: final SwitchExpression switchExpression) when parent.expression == node =>
        _contextType(switchExpression),
      _ => null,
    };
  }

  /// The return type a function declares, for a `return` or `=>` inside it.
  /// Async and generator bodies, and closures without a declared type, have
  /// none here.
  DartType? _declaredReturnType(AstNode node) {
    final body = node.thisOrAncestorOfType<FunctionBody>();
    if (body == null || body.isAsynchronous || body.isGenerator) return null;
    return switch (body.parent) {
      MethodDeclaration(returnType: final type?) => type.type,
      FunctionExpression(parent: FunctionDeclaration(returnType: final type?)) => type.type,
      _ => null,
    };
  }

  /// The switched-on type, for `case Type.member` and switch expression arms.
  DartType? _scrutineeType(ConstantPattern pattern) {
    // `case .a || .b:` and `(.a)`: the constants share the switch's type.
    final guarded = pattern.parent?.thisOrAncestorMatching(
      (n) => n is! LogicalOrPattern && n is! LogicalAndPattern && n is! ParenthesizedPattern,
    );
    return switch (guarded) {
      GuardedPattern(parent: SwitchPatternCase(parent: SwitchStatement(:final expression))) => expression.staticType,
      GuardedPattern(parent: SwitchExpressionCase(parent: SwitchExpression(:final expression))) =>
        expression.staticType,
      _ => null,
    };
  }
}
