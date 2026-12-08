# Mistakes to check for

- `import 'package:flutter/material.dart'` in an NDS screen. Use NDS widgets; opt in through `nds_flutter/material.dart` only for what NDS lacks.
- `Scaffold`, `AppBar`, `ElevatedButton`, `TextField` where `NdsApp`, `NdsButton`, `NdsTextInput` exist.
- Hard-coded colours (`Color(0xFF007345)`, `Colors.green`) instead of `theme.colors` roles.
- `TextStyle(fontSize: 16)` instead of `theme.typography.bodyMedium`.
- Magic numbers for spacing instead of `NdsSpacing` or `theme.layout`.
- A placeholder used as the label. Only `NdsSearchField` has a placeholder by design.
- Validating on every keystroke from the start, or showing errors before a submit.
- An error summary that is not focused after a failed submit.
- Toggles inside a form that has a submit button (use a checkbox).
- More than one primary button on a screen.
- `NdsButton(label: 'OK')`, "Click here" links, title case.
- An icon-only button without `semanticLabel`.
- `NdsButtonVariant.special` (Naija Red) for anything but ReportGov.
- Fixed heights on rows of text, which clip at 200% text size.
- `Platform.isIOS` or `kIsWeb` to choose a layout. Use `theme.layout.device`.
- A Naija Red or Yellow brand passed as raw `NdsColors.copyWith(primary: ...)`. Use `withBrand`, which keeps contrast.
