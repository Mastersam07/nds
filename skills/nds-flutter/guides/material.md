# Material and Cupertino

`package:nds_flutter/nds_flutter.dart` imports neither. To use Material or Cupertino widgets in an NDS app, opt in:

```dart
import 'package:nds_flutter/material.dart';
import 'package:nds_flutter/nds_flutter.dart';

NdsApp(
  localizationsDelegates: ndsMaterialLocalizationsDelegates,
  builder: (context, child) => NdsMaterial(child: child ?? const SizedBox.shrink()),
  home: const HomePage(),
);
```

`NdsMaterial` installs the Material theme from `ndsMaterialThemeFrom(NdsTheme.of(context))`, a transparent `Material` and the Material and Cupertino localizations. Fields get the NDS borders, buttons 40px and 4px corners, selection controls the action colour, and there is no ink splash.

Inside your own `MaterialApp`:

```dart
final nds = NdsThemeData();
MaterialApp(
  theme: ndsMaterialThemeFrom(nds),
  builder: (context, child) => NdsTheme(data: nds, child: child ?? const SizedBox.shrink()),
);
```

Prefer the NDS component where one exists. Use Material for what NDS does not have (sliders, date pickers, bottom navigation).
