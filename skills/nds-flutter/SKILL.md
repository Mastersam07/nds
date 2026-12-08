---
name: nds-flutter
description: How to build Flutter apps with nds_flutter, the Nigerian Design System (NDS, design.gov.ng) for Flutter, a Material-free widget set themed by one NdsThemeData. Use when writing, reviewing or debugging Flutter code that imports package:nds_flutter, uses NdsApp, NdsTheme, NdsButton, NdsTextInput, NdsSelect, NdsAlert, NdsModal, NdsToast or other Nds widgets; when building a Nigerian government service, form or portal in Flutter; or when looking up an NDS component's API and examples.
---

# NDS for Flutter

`nds_flutter` is the Nigerian Design System for Flutter: the NDS tokens,
colour roles and component rules from design.gov.ng, built on
`package:flutter/widgets.dart` only. Docs: <https://mastersam07.github.io/nds/>;
source: <https://github.com/mastersam07/nds>.

- **No Material, no Cupertino.** One import, `package:nds_flutter/nds_flutter.dart`,
  next to `package:flutter/widgets.dart`. Material widgets can be mixed in
  through `package:nds_flutter/material.dart` ([material.md](guides/material.md)).
- **Values come from NDS.** Colours, the 29 text styles, spacing, radii,
  motion, grid and the 37 icons are generated from the
  `@nigerian-design-system/*` npm packages. Never invent a value.
- **Three devices.** Type, grid, margins and gaps switch at 768px (tablet)
  and 1280px (desktop) ([theming.md](guides/theming.md)).

## A complete app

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

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final _number = TextEditingController();
  String? _error;

  void _continue() {
    setState(() => _error = _number.text.length == 9 ? null : 'Enter your passport number, like A12345678');
    if (_error == null) {
      NdsToast.show(context, status: .success, message: 'We found your passport.');
    }
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return SafeArea(
      child: Column(
        children: [
          const NdsBanner.official(),
          Expanded(
            child: SingleChildScrollView(
              padding: .symmetric(vertical: theme.layout.blockGap),
              child: NdsContainer(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Text('Renew your passport', style: theme.typography.headlineLarge),
                    SizedBox(height: theme.layout.blockGap),
                    NdsTextInput(
                      label: 'Passport number',
                      hint: 'It is on the photo page, top right.',
                      controller: _number,
                      required: true,
                      errorText: _error,
                    ),
                    const SizedBox(height: NdsSpacing.s300),
                    Align(
                      alignment: .centerStart,
                      child: NdsButton(label: 'Continue', onPressed: _continue),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

`NdsApp` is a `WidgetsApp` with the NDS theme, page transitions, scroll
behaviour and a toast host. There is no scaffold: a screen is a
`SafeArea`, the official banner, and the content in an `NdsContainer`.

## Rules

**Names**

- Every widget, its enums and data classes carry the `Nds` prefix:
  `NdsButton`, `NdsButtonVariant`, `NdsOption`, `NdsRadioOption`,
  `NdsCrumb`, `NdsStep`, `NdsTab`, `NdsErrorItem`. Show functions too:
  `showNdsModal`, `NdsToast.show`. Helpers are lower camel with the
  prefix: `ndsLinkSpan`, `ndsContrast`, `ndsMaterialThemeFrom`.
- None of these exist: `Button`, `NdsScaffold`, `NdsAppBar`, `NdsTextField`
  (it is `NdsTextInput`), `NdsDropdown` (it is `NdsSelect`),
  `NdsSnackBar` (it is `NdsToast`), `NdsDialog` (it is `NdsModal`),
  `NdsSwitch` (it is `NdsToggle`), a dark theme, `IconData` icons.

**Values and callbacks**

- Controls are controlled: `value` + `onChanged`. A null `onChanged` or
  `onPressed` disables the control. There is no `enabled` flag on buttons
  and choices; text fields take `enabled`.
- Text fields own their state unless given a `controller`; use
  `initialValue` otherwise.
- `errorText` puts a field in its error state and shows the message.
  `hasError` marks a part red without its own message (date parts, group
  members).
- Icons are `NdsIconData` from `NdsIcons`, passed to `leadingIcon`,
  `trailingIcon` or `NdsIcon`. Icon-only buttons need `semanticLabel`.

**Look and size come from the theme**

- Colours: `NdsTheme.of(context).colors` roles only
  (`colors.primary.base`, `colors.textSecondary`, `colors.error.surface`).
  Never `Color(0xFF...)` in a screen, never `NdsPalette` outside a theme.
- Text: `theme.typography.<style>`, copied for a colour. Never a bare
  `TextStyle(fontSize:)`. Change weight through `theme.font(style.copyWith(fontWeight: ...))`.
- Space: `NdsSpacing.s050` … `s1000` between things; `theme.layout`
  (`gridMargin`, `blockGap`, `sectionGap`, `cardPadding`) for page rhythm.
  Radii: `NdsRadius`.
- Branch on `theme.layout.device` or `theme.layout.isMobile` only when the
  layout rearranges. Never on `Platform` or `kIsWeb`.

**Content** ([content.md](guides/content.md))

- Sentence case everywhere. Plain words. Buttons say what happens
  ("Submit application", "Save changes"), never "OK" or "Click here".
- Labels are short; help goes in `hint`. Only search uses a placeholder.
- Errors say what to do: "Enter your NIN as 11 digits", not "Invalid input".

**Forms** ([forms.md](guides/forms.md))

- One question per screen where you can. Mark the fewer of required or
  optional fields.
- On a failed submit: show `NdsErrorSummary` at the top, focus it, and
  repeat each message on its field with `errorText`.

**Accessibility** ([accessibility.md](guides/accessibility.md))

- WCAG 2.2 AA is the baseline. Every control is one named semantics node
  already; do not wrap them in extra `Semantics` labels.
- Status is never colour alone: alerts carry a title or message, badges a
  word, toggles "On"/"Off".
- Check every screen at 200% text and with reduced motion.

## Components

| Group | Components |
| --- | --- |
| Actions | [Button](components/button.md), [Link](components/link.md) |
| Forms | [Text input](components/text-input.md), [Textarea](components/textarea.md), [Search field](components/search-field.md), [Select](components/select.md), [Combo box](components/combo-box.md), [Checkbox](components/checkbox.md), [Radio](components/radio.md), [Toggle](components/toggle.md), [Input group](components/input-group.md), [Date input](components/date-input.md), [File upload](components/file-upload.md), [Error summary](components/error-summary.md), [Form field](components/form-field.md) |
| Feedback | [Alert](components/alert.md), [Badge](components/badge.md), [Banner](components/banner.md), [Toast](components/toast.md), [Modal](components/modal.md), [Cookie banner](components/cookie-banner.md) |
| Navigation | [Breadcrumb](components/breadcrumb.md), [Pagination](components/pagination.md), [Tabs](components/tabs.md), [Stepper](components/stepper.md), [Language switcher](components/language-switcher.md) |
| Content | [Accordion](components/accordion.md), [Card](components/card.md), [Key figures](components/key-figures.md), [Data table](components/data-table.md), [Contact block](components/contact-block.md), [Video embed](components/video-embed.md) |
| Layout | [Header](components/header.md), [Footer](components/footer.md), [Lockup](components/lockup.md) |
| Patterns | [FAQ](components/faq.md), [Meet the leadership](components/meet-the-leadership.md), [Office location](components/office-location.md) |

Primitives: `NdsPressable` (gestures, keys, focus and semantics for a
custom control), `NdsFocusRing`, `NdsIcon`, `NdsContainer`, `NdsDivider`,
`NdsSpinner`, `NdsEditable` (the text-editing core).

## Guides

- [installation.md](guides/installation.md): adding the package, fonts, the docs site.
- [theming.md](guides/theming.md): `NdsThemeData`, brand modes, fonts, devices.
- [forms.md](guides/forms.md): validation, error summary, focus.
- [content.md](guides/content.md): how NDS writes.
- [accessibility.md](guides/accessibility.md): what is built in and what is yours.
- [material.md](guides/material.md): the opt-in Material and Cupertino interop.
- [mistakes.md](guides/mistakes.md): check generated code against this list.
