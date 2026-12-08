# Installation

```yaml
dependencies:
  nds_flutter:
    git:
      url: https://github.com/mastersam07/nds.git
```

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

void main() => runApp(NdsApp(home: const HomePage()));
```

Requires Flutter 3.27 or later. No other packages are added to your app.

## Fonts

NDS sets text in Inter when it is available and the system font otherwise. The package bundles no fonts.

- Bundle Inter in your app's `pubspec.yaml` (weights 400, 500, 600, 700) and pass `NdsThemeData(fontFamily: 'Inter')`.
- Or use `google_fonts`, which names each weight as its own family, so set it per style: `NdsThemeData(fontBuilder: (s) => GoogleFonts.inter(textStyle: s))`.

## Inside an existing app

Wrap the part of the tree that uses NDS widgets in `NdsTheme(data: NdsThemeData(), child: ...)`. Toasts need an `NdsToastHost` above them; `NdsApp` adds one. In a `MaterialApp`, see [material.md](material.md).

## The docs site

`example/` is the docs site and component browser. `cd example && flutter create . --platforms web && flutter run -d chrome`.
