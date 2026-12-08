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
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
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
}
