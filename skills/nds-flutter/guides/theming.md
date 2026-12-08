# Theming

```dart
final theme = NdsTheme.of(context);
theme.colors      // NdsColors: colour roles
theme.typography  // NdsTypography: 29 text styles for the current device
theme.layout      // NdsLayout: grid, margins, gaps for the current device
theme.device      // NdsDevice.mobile, tablet or desktop
```

## Colour roles

Always roles, never raw values.

| Role | Use |
| --- | --- |
| `textPrimary`, `textSecondary`, `textMuted`, `textDisabled`, `textWhite`, `textLink` | Text and icons |
| `surfaceCanvas`, `surfaceSubtle`, `surfaceMuted`, `surfaceContainer` | Backgrounds, from page to container |
| `borderDefault` (decorative), `borderStrong` (fields, 3:1), `borderSubtle`, `borderDivider`, `borderDark` (active field), `borderFocus` | Edges |
| `primary`, `secondary`, `tertiary` (`NdsActionColors`: `base`, `hover`, `pressed`, `subtle`, `border`, `text`, `disabled`) | Actions |
| `info`, `success`, `warning`, `error` (`NdsStatusColors`: `background`, `surface`, `border`) | Status; `colors.status(.x)` |
| `naijaGreen`, `naijaRed`, `naijaYellow` | Static national colours, for brand moments only |

## Brand modes

`NdsColors.naijaGreen` is the default and the only scale NDS publishes. `NdsBrandScale.naijaRed`, `naijaYellow` and `NdsBrandScale.fromSeed(color)` are derived on its ladder of lightness.

```dart
NdsThemeData(colors: NdsColors.naijaGreen.withBrand(.naijaRed))
```

`withBrand` moves the main action, links, focus ring and selected states. It uses dark text on fills where white fails 4.5:1 and darkens links until they pass. `ndsContrast(a, b)` gives a WCAG ratio.

## Devices

Below 768px is mobile, below 1280px tablet, above that desktop. Display, headline and larger title sizes, grid columns (4/8/12), margins (16/32/64), section gaps (48/64/96) and block gaps (24/32/48) follow. `NdsApp(device: .tablet)` pins one.

## Motion

`NdsMotion.fast` (120ms), `normal` (200ms), `slow` (320ms). Wrap any duration of your own in `ndsDuration(context, d)` so reduced motion makes it a cut.
