# Accessibility

WCAG 2.2 AA is the NDS baseline.

Built in:

- Every control is one semantics node with its role, name and state (button, link, checkbox, radio in a group, toggle, selected tab, expanded accordion).
- Keyboard: Tab order follows the screen; Enter and Space activate; arrow keys move between tabs and through select and combo box options; Escape closes menus and modals.
- Focus: the NDS ring (1px canvas gap, 2px `borderFocus`) on keyboard focus only.
- Errors and urgent alerts are live regions; `NdsErrorSummary` takes a `focusNode` to move focus to it.
- Status never rides on colour alone.
- Reduced motion turns transitions into cuts.
- Contrast: every role pair used by the components meets AA; `withBrand` keeps it so.

Yours:

- Give icon-only buttons a `semanticLabel`; give `NdsIcon` one only when the icon carries meaning no text gives.
- Headings: wrap your page titles in `Semantics(header: true, ...)`.
- Test at 200% text (`MediaQuery` text scaler) and at 320px width. Nothing may be cut off.
- Tap targets: buttons are 40px tall; keep 8px between adjacent targets.
