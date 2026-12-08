/// Material and Cupertino interop for NDS for Flutter. Opt-in.
///
/// `package:nds_flutter/nds_flutter.dart` does not depend on Material or
/// Cupertino. Import this library as well when an app puts Material or
/// Cupertino widgets next to NDS ones, and wrap them in an [NdsMaterial]:
///
/// ```dart
/// import 'package:nds_flutter/material.dart';
/// import 'package:nds_flutter/nds_flutter.dart';
///
/// NdsApp(
///   builder: (context, child) => NdsMaterial(child: child!),
///   home: const HomePage(),
/// )
/// ```
///
/// This library uses the Material and Cupertino libraries in the Flutter SDK,
/// not the `material_ui` and `cupertino_ui` packages.
library;

import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalCupertinoLocalizations, GlobalMaterialLocalizations, GlobalWidgetsLocalizations;
// Flutter is moving Material and Cupertino out of the SDK into packages.
// This library wraps the SDK ones on purpose.
// ignore_for_file: deprecated_member_use

import 'src/foundation/theme.dart';
import 'src/foundation/tokens.dart';

/// The Material [m.ThemeData] an [NdsThemeData] implies: colour scheme,
/// type scale, and field, button, selection-control, divider and scrollbar
/// themes that follow the NDS rules (4px radii, 40px controls, 1px strong
/// field borders that turn 2px dark when active).
///
/// [NdsMaterial] installs it. Call it yourself to theme a `MaterialApp` that
/// hosts NDS widgets under an [NdsTheme]:
///
/// ```dart
/// final nds = NdsThemeData();
/// MaterialApp(
///   theme: ndsMaterialThemeFrom(nds),
///   builder: (context, child) => NdsTheme(data: nds, child: child!),
/// )
/// ```
m.ThemeData ndsMaterialThemeFrom(NdsThemeData nds) {
  final c = nds.colors;
  final t = nds.typography;
  const radius = BorderRadius.all(Radius.circular(NdsRadius.r050));
  const shape = RoundedRectangleBorder(borderRadius: radius);
  OutlineInputBorder field(Color color, double width) => OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
  Color? state(Set<WidgetState> s, {required Color base, required Color hover, required Color pressed}) {
    if (s.contains(WidgetState.disabled)) return c.primary.disabled;
    if (s.contains(WidgetState.pressed)) return pressed;
    if (s.contains(WidgetState.hovered)) return hover;
    return base;
  }

  final scheme = m.ColorScheme(
    brightness: Brightness.light,
    primary: c.primary.base,
    onPrimary: c.primary.text,
    primaryContainer: c.primary.subtle,
    onPrimaryContainer: c.brand900,
    secondary: c.secondary.base,
    onSecondary: c.secondary.text,
    tertiary: c.info.surface,
    onTertiary: c.textWhite,
    error: c.error.surface,
    onError: c.textWhite,
    errorContainer: c.error.background,
    onErrorContainer: c.error.surface,
    surface: c.surfaceCanvas,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.surfaceCanvas,
    surfaceContainerLow: c.surfaceSubtle,
    surfaceContainer: c.surfaceMuted,
    surfaceContainerHigh: c.surfaceContainer,
    surfaceContainerHighest: c.surfaceContainer,
    outline: c.borderStrong,
    outlineVariant: c.borderSubtle,
    shadow: c.staticBlack,
    scrim: c.staticBlack,
    inverseSurface: c.secondary.base,
    onInverseSurface: c.secondary.text,
    inversePrimary: c.primary.subtle,
    surfaceTint: Colors.transparent,
  );

  final textTheme = m.TextTheme(
    displayLarge: t.displayLarge,
    displayMedium: t.displayMedium,
    displaySmall: t.displaySmall,
    headlineLarge: t.headlineLarge,
    headlineMedium: t.headlineMedium,
    headlineSmall: t.headlineSmall,
    titleLarge: t.titleLarge,
    titleMedium: t.titleMedium,
    titleSmall: t.titleSmall,
    bodyLarge: t.bodyLarge,
    bodyMedium: t.bodyMedium,
    bodySmall: t.bodySmall,
    labelLarge: t.labelLarge,
    labelMedium: t.labelMedium,
    labelSmall: t.labelSmall,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  final buttonText = WidgetStatePropertyAll(t.labelMedium);
  const buttonSize = WidgetStatePropertyAll(Size(0, NdsSpacing.s500));
  const buttonPadding = WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: NdsSpacing.s200, vertical: NdsSpacing.s100),
  );
  const buttonShape = WidgetStatePropertyAll<OutlinedBorder>(shape);
  final primaryButton = ButtonStyle(
    textStyle: buttonText,
    minimumSize: buttonSize,
    padding: buttonPadding,
    shape: buttonShape,
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => state(s, base: c.primary.base, hover: c.primary.hover, pressed: c.primary.pressed),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? c.textDisabled : c.primary.text,
    ),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  );
  final tertiaryButton = ButtonStyle(
    textStyle: buttonText,
    minimumSize: buttonSize,
    padding: buttonPadding,
    shape: buttonShape,
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => state(s, base: c.tertiary.base, hover: c.tertiary.hover, pressed: c.tertiary.pressed),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? c.textDisabled : c.tertiary.text,
    ),
    side: WidgetStatePropertyAll(BorderSide(color: c.tertiary.border)),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  );

  return m.ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: textTheme,
    fontFamily: nds.fontFamily,
    fontFamilyFallback: nds.fontFamilyFallback,
    scaffoldBackgroundColor: c.surfaceCanvas,
    canvasColor: c.surfaceCanvas,
    dividerColor: c.borderDivider,
    focusColor: c.borderFocus.withValues(alpha: 0.12),
    hoverColor: c.surfaceMuted,
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
    dividerTheme: DividerThemeData(color: c.borderDivider, thickness: NdsBorderWidth.thin, space: NdsBorderWidth.thin),
    iconTheme: IconThemeData(color: c.textPrimary, size: NdsIconSize.md),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.textPrimary,
      selectionColor: c.primary.base.withValues(alpha: 0.24),
      selectionHandleColor: c.primary.base,
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: c.surfaceCanvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150, vertical: 10),
      labelStyle: t.bodyMediumEmphasized.copyWith(color: c.textSecondary),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      hintStyle: t.bodyMedium.copyWith(color: c.textSecondary),
      helperStyle: t.bodySmall.copyWith(color: c.textSecondary),
      errorStyle: t.bodySmallEmphasized.copyWith(color: c.error.surface),
      border: field(c.borderStrong, NdsBorderWidth.thin),
      enabledBorder: field(c.borderStrong, NdsBorderWidth.thin),
      focusedBorder: field(c.borderDark, NdsBorderWidth.thick),
      errorBorder: field(c.error.surface, NdsBorderWidth.thin),
      focusedErrorBorder: field(c.error.surface, NdsBorderWidth.thick),
      disabledBorder: field(c.borderSubtle, NdsBorderWidth.thin),
    ),
    filledButtonTheme: FilledButtonThemeData(style: primaryButton),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
    outlinedButtonTheme: OutlinedButtonThemeData(style: tertiaryButton),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(t.labelMedium.copyWith(decoration: TextDecoration.underline)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.pressed)
              ? c.primary.pressed
              : s.contains(WidgetState.hovered)
                  ? c.primary.hover
                  : c.textLink,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: buttonShape,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: shape,
      side: WidgetStateBorderSide.resolveWith(
        (s) => BorderSide(color: s.contains(WidgetState.disabled) ? c.borderSubtle : c.borderStrong),
      ),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? (s.contains(WidgetState.disabled) ? c.borderSubtle : c.primary.base)
            : c.surfaceCanvas,
      ),
      checkColor: WidgetStatePropertyAll(c.primary.text),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary.base : c.borderStrong,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(c.surfaceCanvas),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? c.surfaceContainer
            : s.contains(WidgetState.selected)
                ? c.primary.base
                : c.textMuted,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary.base, linearTrackColor: c.surfaceMuted),
    appBarTheme: AppBarTheme(
      backgroundColor: c.surfaceCanvas,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: t.titleMedium.copyWith(color: c.textPrimary),
      shape: Border(bottom: BorderSide(color: c.staticNaijaGreen, width: NdsSpacing.s050)),
    ),
    cardTheme: CardThemeData(
      color: c.surfaceCanvas,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: c.borderSubtle)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceCanvas,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r100)),
        side: BorderSide(color: c.borderSubtle),
      ),
      titleTextStyle: t.titleMedium.copyWith(color: c.textPrimary),
      contentTextStyle: t.bodySmall.copyWith(color: c.textSecondary),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.secondary.base,
      contentTextStyle: t.bodySmall.copyWith(color: c.secondary.text),
      behavior: SnackBarBehavior.floating,
      shape: shape,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.textMuted),
      radius: const Radius.circular(NdsRadius.r050),
      thickness: const WidgetStatePropertyAll(NdsSpacing.s075),
    ),
  );
}

/// Lets Material and Cupertino widgets in [child] follow the nearest NDS
/// theme.
///
/// Installs the Material theme from [ndsMaterialThemeFrom] (Cupertino
/// widgets read it too), a transparent [Material], and the Material and
/// Cupertino localizations when no ancestor provides them. Widgets such as
/// `TextField`, `Slider` and `InkWell` need all three.
class NdsMaterial extends StatelessWidget {
  const NdsMaterial({super.key, required this.child, this.themeBuilder});

  final Widget child;

  /// Adjusts the derived theme before it is installed.
  final m.ThemeData Function(BuildContext context, m.ThemeData theme)? themeBuilder;

  static final Expando<m.ThemeData> _derived = Expando<m.ThemeData>();

  @override
  Widget build(BuildContext context) {
    final source = NdsTheme.of(context);
    var theme = _derived[source] ??= ndsMaterialThemeFrom(source);
    final adjust = themeBuilder;
    if (adjust != null) theme = adjust(context, theme);

    Widget result = m.Theme(
      data: theme,
      child: Material(
        type: MaterialType.transparency,
        textStyle: DefaultTextStyle.of(context).style,
        animationDuration: Duration.zero,
        child: child,
      ),
    );

    final delegates = <LocalizationsDelegate<dynamic>>[
      if (Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) == null)
        GlobalMaterialLocalizations.delegate,
      if (Localizations.of<CupertinoLocalizations>(context, CupertinoLocalizations) == null)
        GlobalCupertinoLocalizations.delegate,
    ];
    if (delegates.isNotEmpty) {
      final direction = Directionality.maybeOf(context);
      if (direction != null) result = Directionality(textDirection: direction, child: result);
      result = Localizations.override(context: context, delegates: delegates, child: result);
    }
    return result;
  }
}

/// Delegates for an [NdsApp] whose screens use Material or Cupertino
/// widgets, so their strings follow the app's locale.
const List<LocalizationsDelegate<dynamic>> ndsMaterialLocalizationsDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];
