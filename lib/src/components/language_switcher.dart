import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/icon.dart';
import '../foundation/interaction.dart';
import '../foundation/nds_icons.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.dart';
import 'popover.dart';

/// A language the site offers, named in that language: "Hausa", "Igbo",
/// "Yorùbá".
class NdsLanguage {
  const NdsLanguage({required this.code, required this.name});

  /// BCP 47 code, such as `en`, `ha`, `ig` or `yo`.
  final String code;
  final String name;
}

/// Lets people move to another language version. The trigger shows the
/// current language; the menu lists every language on offer.
///
/// List English first, then the rest in alphabetical order of their own
/// names.
///
/// Design guidance: https://www.design.gov.ng/components/language-switcher/
class NdsLanguageSwitcher extends StatefulWidget {
  const NdsLanguageSwitcher({
    super.key,
    required this.languages,
    required this.current,
    required this.onChanged,
    this.semanticLabel = 'Language',
    this.menuHeader,
    this.mobile,
  });

  final List<NdsLanguage> languages;

  /// The code of the language on screen.
  final String current;
  final ValueChanged<NdsLanguage>? onChanged;

  /// The accessible name of the control.
  final String semanticLabel;

  /// Optional header above the list. None by default.
  final String? menuHeader;

  /// A 44px trigger for touch. Null follows the screen size.
  final bool? mobile;

  @override
  State<NdsLanguageSwitcher> createState() => _NdsLanguageSwitcherState();
}

class _NdsLanguageSwitcherState extends State<NdsLanguageSwitcher> {
  bool _open = false;
  final FocusNode _trigger = FocusNode(debugLabel: 'NdsLanguageSwitcher');

  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  NdsLanguage get _currentLanguage =>
      widget.languages.firstWhere((l) => l.code == widget.current, orElse: () => widget.languages.first);

  void _close({bool refocus = false}) {
    setState(() => _open = false);
    if (refocus) _trigger.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final mobile = widget.mobile ?? theme.layout.isMobile;
    final current = _currentLanguage;
    final enabled = widget.onChanged != null;

    final trigger = NdsPressable(
      onPressed: enabled ? () => setState(() => _open = !_open) : null,
      focusNode: _trigger,
      expanded: _open,
      semanticLabel: '${widget.semanticLabel}: ${current.name}',
      excludeChildSemantics: true,
      builder: (context, s) => NdsFocusRing(
        visible: s.focusVisible,
        child: NdsAnimatedBox(
          constraints: BoxConstraints(minHeight: mobile ? 44 : NdsSpacing.s250 + NdsSpacing.s100),
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? NdsSpacing.s150 : NdsSpacing.s100,
            vertical: NdsSpacing.s050,
          ),
          decoration: BoxDecoration(
            color: _open || s.hovered || s.focusVisible ? c.surfaceContainer : c.surfaceContainer.withValues(alpha: 0),
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NdsIcon(NdsIcons.globe, size: NdsIconSize.sm, color: enabled ? c.textPrimary : c.textDisabled),
              const SizedBox(width: NdsSpacing.s075),
              Text(
                current.name,
                locale: Locale(current.code),
                style: t.labelMedium.copyWith(
                  color: enabled ? c.textPrimary : c.textDisabled,
                  decoration: s.hovered ? TextDecoration.underline : null,
                  decorationColor: c.textPrimary,
                ),
              ),
              const SizedBox(width: NdsSpacing.s075),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: ndsDuration(context, const Duration(milliseconds: 150)),
                child: NdsIcon(NdsIcons.caret, size: NdsIconSize.sm, color: enabled ? c.textPrimary : c.textDisabled),
              ),
            ],
          ),
        ),
      ),
    );

    return NdsAnchoredPanel(
      open: _open,
      onClose: () => _close(refocus: true),
      alignEnd: true,
      anchor: trigger,
      panel: _LanguageMenu(
        languages: widget.languages,
        current: current.code,
        header: widget.menuHeader,
        onSelect: (language) {
          _close(refocus: true);
          if (language.code != widget.current) widget.onChanged?.call(language);
        },
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.languages, required this.current, required this.onSelect, this.header});

  final List<NdsLanguage> languages;
  final String current;
  final ValueChanged<NdsLanguage> onSelect;
  final String? header;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    return FocusTraversalGroup(
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
        },
        child: Container(
          width: NdsSpacing.s100 * 30,
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            border: Border.all(color: c.borderDefault),
            borderRadius: const BorderRadius.all(Radius.circular(NdsRadius.r050)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (header != null)
                Container(
                  height: NdsSpacing.s500,
                  color: c.surfaceMuted,
                  padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(header!, style: t.bodyMedium.copyWith(color: c.textPrimary)),
                ),
              for (var i = 0; i < languages.length; i++)
                NdsPressable(
                  onPressed: () => onSelect(languages[i]),
                  autofocus: languages[i].code == current,
                  isLink: true,
                  selected: languages[i].code == current,
                  semanticLabel: languages[i].name,
                  excludeChildSemantics: true,
                  builder: (context, s) {
                    final chosen = languages[i].code == current;
                    return NdsFocusRing(
                      visible: s.focusVisible,
                      inset: true,
                      borderRadius: BorderRadius.zero,
                      child: Container(
                        height: NdsSpacing.s500,
                        color: s.hovered && !chosen ? c.surfaceMuted : null,
                        padding: const EdgeInsets.symmetric(horizontal: NdsSpacing.s150),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                languages[i].name,
                                locale: Locale(languages[i].code),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: (chosen ? t.bodyMediumEmphasized : t.bodyMedium).copyWith(color: c.textPrimary),
                              ),
                            ),
                            if (chosen) NdsIcon(NdsIcons.check, color: c.primary.base),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
