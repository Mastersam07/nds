import 'package:flutter/widgets.dart';

import '../components/toast.dart';
import '../foundation/colors.dart';
import '../foundation/layout.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'route.dart';

/// App root for NDS apps, built on [WidgetsApp]: no Material or Cupertino.
///
/// Provides [NdsTheme], NDS page transitions, scroll physics and a toast host.
class NdsApp extends StatelessWidget {
  const NdsApp({
    super.key,
    this.title = '',
    this.theme,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorKey,
    this.navigatorObservers = const [],
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'NG')],
    this.builder,
    this.device,
    this.debugShowCheckedModeBanner = true,
  }) : routerConfig = null;

  const NdsApp.router({
    super.key,
    this.title = '',
    this.theme,
    required RouterConfig<Object> this.routerConfig,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'NG')],
    this.builder,
    this.device,
    this.debugShowCheckedModeBanner = true,
  })  : home = null,
        routes = const {},
        initialRoute = null,
        onGenerateRoute = null,
        onUnknownRoute = null,
        navigatorKey = null,
        navigatorObservers = const [];

  static final NdsThemeData _defaultTheme = NdsThemeData();

  final String title;
  final NdsThemeData? theme;
  final Widget? home;
  final Map<String, WidgetBuilder> routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final RouteFactory? onUnknownRoute;
  final GlobalKey<NavigatorState>? navigatorKey;
  final List<NavigatorObserver> navigatorObservers;
  final RouterConfig<Object>? routerConfig;
  final Locale? locale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;
  final TransitionBuilder? builder;

  /// Pins the device-dependent type and layout. Null follows the window
  /// width.
  final NdsDevice? device;
  final bool debugShowCheckedModeBanner;

  Widget _wrap(BuildContext context, Widget? child) {
    final base = theme ?? _defaultTheme;
    final pinned = device;
    return NdsTheme(
      data: pinned == null ? base : base.forDevice(pinned),
      responsive: pinned == null,
      child: ScrollConfiguration(
        behavior: const NdsScrollBehavior(),
        child: NdsToastHost(
          child: builder?.call(context, child) ?? child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = theme?.colors ?? NdsColors.naijaGreen;
    final textStyle = (theme ?? _defaultTheme).baseTextStyle;
    final config = routerConfig;
    if (config != null) {
      return WidgetsApp.router(
        title: title,
        color: colors.primary.base,
        textStyle: textStyle,
        routerConfig: config,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: supportedLocales,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        builder: _wrap,
      );
    }
    return WidgetsApp(
      title: title,
      color: colors.primary.base,
      textStyle: textStyle,
      home: home,
      routes: routes,
      initialRoute: initialRoute,
      onGenerateRoute: onGenerateRoute,
      onUnknownRoute: onUnknownRoute,
      navigatorKey: navigatorKey,
      navigatorObservers: navigatorObservers,
      locale: locale,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          NdsPageRoute<T>(settings: settings, builder: builder),
      builder: _wrap,
    );
  }
}

/// Stretch overscroll on Android, platform defaults elsewhere.
class NdsScrollBehavior extends ScrollBehavior {
  const NdsScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    if (getPlatform(context) == TargetPlatform.android) {
      return StretchingOverscrollIndicator(axisDirection: details.direction, child: child);
    }
    return child;
  }

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) {
    switch (getPlatform(context)) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        final colors = NdsTheme.of(context).colors;
        return RawScrollbar(
          controller: details.controller,
          thumbColor: colors.textMuted,
          radius: const Radius.circular(NdsRadius.r050),
          thickness: NdsSpacing.s075,
          child: child,
        );
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
        return child;
    }
  }
}
