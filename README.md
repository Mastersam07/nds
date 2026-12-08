# NDS for Flutter

The [Nigerian Design System](https://www.design.gov.ng/) for Flutter apps. It has the same tokens, colour roles and component rules as design.gov.ng, built on `package:flutter/widgets.dart` only, with no Material or Cupertino.

This is an unofficial community port. It is not made or endorsed by the Federal Government of Nigeria.

- **Exact values.** Colours, type, spacing, radii, motion, grid and icons are generated from the published NDS npm packages (`@nigerian-design-system/tokens`, `icons`), and component behaviour follows `component-spec` and `styles`.
- **Responsive like the web.** Display, headline and title sizes, grid columns, margins and gaps switch at 768px and 1280px, as `tokens.css` does.
- **Accessible by default.** The NDS focus ring (1px gap, 2px Naija Green) on keyboard focus, semantics on every control, live regions for errors and toasts, and transitions that become cuts under reduced motion.
- **A docs site to match.** `example/` is a component browser with live previews, the source of each example, props tables, a playground of government-service screens and a theme editor. It deploys to GitHub Pages the same way [shad](https://github.com/serverpod/shad) and [una](https://github.com/serverpod/una) do.
- **Brand modes.** Naija Green is the published scale. Naija Red, Naija Yellow and any colour of your own are derived with `NdsBrandScale.fromSeed`, keeping contrast.
- **Material and Cupertino, opt-in.** `package:nds_flutter/material.dart` themes Material and Cupertino widgets from the NDS theme, so both can share a screen.
- **An agent skill.** `skills/nds-flutter/` teaches coding agents the API, rules and examples.

Live docs: **<https://mastersam07.github.io/nds/>**

## Install

```yaml
dependencies:
  nds_flutter:
    git:
      url: https://github.com/mastersam07/nds.git
```

## Use

```dart
import 'package:flutter/widgets.dart';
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
      child: NdsContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Renew your passport', style: theme.typography.headlineLarge),
            const SizedBox(height: NdsSpacing.s300),
            const NdsTextInput(label: 'Passport number', required: true),
            const SizedBox(height: NdsSpacing.s300),
            NdsButton(label: 'Continue', onPressed: () {}),
          ],
        ),
      ),
    );
  }
}
```

`NdsApp` is a `WidgetsApp` with the NDS theme, page transitions, scroll behaviour and a toast host. To use the components inside another app shell, wrap that part of the tree in `NdsTheme`.

## What is included

| Area | Widgets |
| --- | --- |
| Foundations | `NdsColors`, `NdsTypography`, `NdsSpacing`, `NdsRadius`, `NdsMotion`, `NdsLayout`, `NdsIcons` (37), `NdsIcon`, `NdsFocusRing`, `NdsPressable` |
| Actions | `NdsButton`, `NdsLink`, `ndsLinkSpan` |
| Forms | `NdsTextInput`, `NdsTextarea`, `NdsSearchField`, `NdsSelect`, `NdsComboBox`, `NdsCheckbox`, `NdsCheckboxGroup`, `NdsRadio`, `NdsRadioGroup`, `NdsToggle`, `NdsInputGroup`, `NdsDateInput`, `NdsFileUpload`, `NdsErrorSummary` |
| Feedback | `NdsAlert`, `NdsBadge`, `NdsBanner`, `NdsToast`, `NdsModal` / `showNdsModal` |
| Navigation | `NdsBreadcrumb`, `NdsPagination`, `NdsTabs`, `NdsStepper` |
| Content | `NdsAccordion`, `NdsCard`, `NdsKeyFigures`, `NdsDataTable`, `NdsContainer`, `NdsDivider`, `NdsSpinner` |

Text fields are built on `EditableText`, with their own selection handles and context menu, so nothing from Material is needed.

The site chrome components (header, footer, lockup, cookie banner, map and video embeds, the leadership and contact blocks, and the language switcher) are not built yet. NDS designs them for websites rather than app screens.

## Material and Cupertino

`package:nds_flutter/nds_flutter.dart` does not import Material or Cupertino, which Flutter is moving out of the SDK into the [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) packages. To use Material or Cupertino widgets in an NDS app, also import `package:nds_flutter/material.dart` and wrap the app in an `NdsMaterial`:

```dart
import 'package:nds_flutter/material.dart';
import 'package:nds_flutter/nds_flutter.dart';

NdsApp(
  localizationsDelegates: ndsMaterialLocalizationsDelegates,
  builder: (context, child) => NdsMaterial(child: child!),
  home: const HomePage(),
)
```

`NdsMaterial` derives a Material theme from the NDS theme, with NDS fields, buttons and selection controls and no ink splash. It also adds the Material and Cupertino localizations and a transparent `Material`, which widgets such as `TextField` and `Slider` need. To put NDS widgets inside your own `MaterialApp`, use `ndsMaterialThemeFrom(nds)` for its theme and an `NdsTheme` in its `builder`. `package:nds_flutter/material.dart` uses the Material and Cupertino libraries that ship in the Flutter SDK.

## Theming

```dart
NdsApp(
  theme: NdsThemeData(
    colors: NdsColors.naijaGreen.withBrand(NdsBrandScale.naijaRed),
    fontBuilder: (style) => GoogleFonts.inter(textStyle: style),
  ),
  device: NdsDevice.tablet,
  home: const HomePage(),
)
```

The docs site's theme editor (Customise, in the header) changes the brand, font, text size, device and motion for the whole site, checks contrast, and exports this code.

## Agent skill

`skills/nds-flutter/` is an [Agent Skill](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview): `SKILL.md` holds the rules for writing NDS code, `guides/` covers installation, theming, forms, content, accessibility, Material interop and common mistakes, and `components/` has one page per component, generated from the docs site so its examples are the code that runs. Copy the folder into your agent's skills directory. `CLAUDE.md` holds working notes for anyone, or any agent, changing this repo.

## Docs site

```sh
cd example
flutter create . --platforms web   # first time only: adds icons and favicon
flutter run -d chrome
```

Each example is a real file in `example/lib/docs/examples/<component>/`, and the Code tab shows that file. To add an example:

1. Add the file in `example/lib/docs/examples/<component>/`.
2. Add it to `example/tool/gen_docs.py`.
3. Run `python3 example/tool/gen_docs.py`. It also regenerates the skill's component pages.
4. Add any new folder to the `assets` list in `example/pubspec.yaml`.

`.github/workflows/deploy-pages.yaml` builds `example/` for the web and publishes it to GitHub Pages on every push to `main`. Enable Pages with the "GitHub Actions" source in the repository settings.

## Keeping in step with NDS

`tool/gen_type.py` and `tool/gen_icons.py` regenerate `typography.g.dart`, `layout.g.dart` and `nds_icons.dart` from the NDS npm packages. The `tokens-in-sync` CI job fails when NDS publishes new values, so the change can be reviewed. The icon converter was checked by rendering every converted icon against the official sprite, with zero pixels different.

## Licence

MIT. Token values and icon geometry come from the Nigerian Design System packages, © Nigerian Design System contributors, MIT. See `LICENSE`.
