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
/// names. Escape, a tap outside, choosing a language or tabbing past the last
/// one closes the menu.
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

  /// Whether the trigger has keyboard focus, read when the menu opens: only a
  /// keyboard-opened menu moves focus into the list, so a mouse click never
  /// shows a focus ring.
  bool _triggerFocusVisible = false;
  bool _keyboardOpened = false;
  final FocusNode _trigger = FocusNode(debugLabel: 'NdsLanguageSwitcher');
  final FocusNode _currentItem = FocusNode(debugLabel: 'NdsLanguageSwitcher current');

  @override
  void dispose() {
    _trigger.dispose();
    _currentItem.dispose();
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
      onPressed: enabled
          ? () => setState(() {
              _open = !_open;
              _keyboardOpened = _open && _triggerFocusVisible;
              // Autofocus would not move focus off the trigger: request it
              // once the list is built.
              if (_keyboardOpened) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _currentItem.context != null) _currentItem.requestFocus();
                });
              }
            })
          : null,
      focusNode: _trigger,
      expanded: _open,
      semanticLabel: '${widget.semanticLabel}: ${current.name}',
      excludeChildSemantics: true,
      builder: (context, s) {
        _triggerFocusVisible = s.focusVisible;
        return NdsFocusRing(
          visible: s.focusVisible,
          child: NdsAnimatedBox(
            constraints: BoxConstraints(minHeight: mobile ? 44 : NdsSpacing.s250 + NdsSpacing.s100),
            padding: .symmetric(horizontal: mobile ? NdsSpacing.s150 : NdsSpacing.s100, vertical: NdsSpacing.s050),
            decoration: BoxDecoration(
              color: _open || s.hovered || s.focusVisible
                  ? c.surfaceContainer
                  : c.surfaceContainer.withValues(alpha: 0),
              borderRadius: const .all(.circular(NdsRadius.r050)),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                NdsIcon(NdsIcons.globe, size: NdsIconSize.sm, color: enabled ? c.textPrimary : c.textDisabled),
                const SizedBox(width: NdsSpacing.s075),
                Text(
                  current.name,
                  locale: Locale(current.code),
                  style: t.labelMedium.copyWith(
                    color: enabled ? c.textPrimary : c.textDisabled,
                    decoration: s.hovered ? .underline : null,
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
        );
      },
    );

    return NdsAnchoredPanel(
      open: _open,
      onClose: () => _close(refocus: _keyboardOpened),
      alignEnd: true,
      anchor: trigger,
      panel: _LanguageMenu(
        languages: widget.languages,
        current: current.code,
        // ignore: deprecated_member_use_from_same_package
        header: widget.menuHeader,
        currentNode: _currentItem,
        onSelect: (language) {
          _close(refocus: _keyboardOpened);
          if (language.code != widget.current) widget.onChanged?.call(language);
        },
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({
    required this.languages,
    required this.current,
    required this.onSelect,
    required this.currentNode,
    this.header,
  });

  /// The current language's focus node: the switcher moves focus to it
  /// when the menu opens from the keyboard, so pointer users never see a
  /// focus ring.
  final FocusNode currentNode;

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
          SingleActivator(.arrowDown): NextFocusIntent(),
          SingleActivator(.arrowUp): PreviousFocusIntent(),
        },
        child: Container(
          width: NdsSpacing.s100 * 30,
          decoration: BoxDecoration(
            color: c.surfaceCanvas,
            border: .all(color: c.borderDefault),
            borderRadius: const .all(.circular(NdsRadius.r050)),
          ),
          clipBehavior: .antiAlias,
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              if (header case final header?)
                Container(
                  height: NdsSpacing.s500,
                  color: c.surfaceMuted,
                  padding: const .symmetric(horizontal: NdsSpacing.s150),
                  alignment: .centerStart,
                  child: Text(header, style: t.bodyMedium.copyWith(color: c.textPrimary)),
                ),
              for (final language in languages)
                NdsPressable(
                  onPressed: () => onSelect(language),
                  focusNode: language.code == current ? currentNode : null,
                  isLink: true,
                  selected: language.code == current,
                  semanticLabel: language.name,
                  excludeChildSemantics: true,
                  builder: (context, s) {
                    final chosen = language.code == current;
                    return NdsFocusRing(
                      visible: s.focusVisible,
                      inset: true,
                      borderRadius: .zero,
                      child: Container(
                        height: NdsSpacing.s500,
                        color: s.hovered && !chosen ? c.surfaceMuted : null,
                        padding: const .symmetric(horizontal: NdsSpacing.s150),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                language.name,
                                locale: Locale(language.code),
                                maxLines: 1,
                                overflow: .ellipsis,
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
