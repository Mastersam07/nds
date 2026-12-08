# Language switcher

Lets people move to another language version. The trigger shows the current language; the menu lists every language on offer.

NDS spec: `language-switcher`. Category: Navigation.

Design guidance: https://www.design.gov.ng/components/language-switcher/

## Guidance

- Use it on every screen of a service offered in two or more languages. Leave it out otherwise.
- Put it in `NdsHeader.tools`. NDS places it at the right of the masthead pre-header.
- Use one switcher only. Don't add another in the page body or footer.
- Name each language in its own language and spelling: Hausa, Igbo, Yorùbá.
- List English first, then the rest in alphabetical order of their own names, the same on every screen.
- Don't use flags or codes like EN or HA.
- Don't use it to choose the language of form answers or downloads. Use a select or radios.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `languages` | `List<NdsLanguage>` | – | `code` (BCP 47) and `name`, written in that language. |
| `current` | `String` | – | The code of the language on screen. |
| `onChanged` | `ValueChanged<NdsLanguage>?` | – | Null disables the switcher. |
| `menuHeader` | `String?` | – | Optional header above the list. NDS shows none by default. |
| `mobile` | `bool?` | – | 44px trigger for touch. Null follows the screen size. |

## Default

The menu opens 4px under the trigger, right edges aligned. Escape closes it.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LanguageSwitcherDefaultExample extends StatefulWidget {
  const LanguageSwitcherDefaultExample({super.key});

  @override
  State<LanguageSwitcherDefaultExample> createState() => _LanguageSwitcherDefaultExampleState();
}

class _LanguageSwitcherDefaultExampleState extends State<LanguageSwitcherDefaultExample> {
  String _current = 'en';

  @override
  Widget build(BuildContext context) => Align(
    alignment: .topRight,
    child: NdsLanguageSwitcher(
      current: _current,
      // English first, then the rest by their own names.
      languages: const [
        NdsLanguage(code: 'en', name: 'English'),
        NdsLanguage(code: 'ha', name: 'Hausa'),
        NdsLanguage(code: 'ig', name: 'Igbo'),
        NdsLanguage(code: 'yo', name: 'Yorùbá'),
      ],
      onChanged: (language) => setState(() => _current = language.code),
    ),
  );
}
```
