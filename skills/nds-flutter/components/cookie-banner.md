# Cookie banner

Asks people to accept or reject non-essential cookies before anything is stored.

NDS spec: `cookie-banner`. Category: Feedback.

Design guidance: https://www.design.gov.ng/components/cookie/

## Guidance

- Use it only when the service stores non-essential cookies, like analytics. Otherwise link the policy from the footer.
- Store nothing optional until people accept. Using or scrolling the site is not consent.
- Make rejecting as easy as accepting: both choices on the first layer, with equal weight.
- Say what is stored and why, in plain words. Keep the title to one line and the message to two or three sentences.
- Don't cover the task people are doing, and don't move focus when the banner appears.
- Let people change their mind with a Cookie settings link in the footer.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `onAccept / onReject` | `VoidCallback` | – | Store the choice, then hide the banner. |
| `onPrivacy` | `VoidCallback` | – | Opens the privacy policy. |
| `title` | `String` | We use cookies to improve this website | One line. |
| `messageLead / privacyLinkText / messageTail` | `String` | – | The message around the privacy link. |
| `acceptLabel / rejectLabel` | `String` | Accept / Reject | Button labels. |
| `NdsCookieBannerLayer` | `widget` | – | `child`, `banner` (null once people choose) and `placement`: bottomRight or bottomLeft. |
| `onDecidedFocus` | `FocusNode?` | – | On the layer: where focus goes after a choice. Defaults to the page. |
| `focus order` | `–` | – | The banner comes before the page in the Tab order, though it is drawn on top. |

## Default

Accept is a secondary button and Reject a tertiary one, so neither is pushed.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CookieBannerDefaultExample extends StatefulWidget {
  const CookieBannerDefaultExample({super.key});

  @override
  State<CookieBannerDefaultExample> createState() => _CookieBannerDefaultExampleState();
}

class _CookieBannerDefaultExampleState extends State<CookieBannerDefaultExample> {
  String? _choice;

  @override
  Widget build(BuildContext context) {
    // In an app, wrap the screen in NdsCookieBannerLayer to pin the banner
    // to the bottom corner. Here it sits in the preview so you can see it.
    if (_choice != null) {
      return NdsButton(
        label: 'You chose “$_choice”. Show the banner again',
        variant: .tertiary,
        onPressed: () => setState(() => _choice = null),
      );
    }
    return SizedBox(
      width: 360,
      child: NdsCookieBanner(
        onAccept: () => setState(() => _choice = 'Accept'),
        onReject: () => setState(() => _choice = 'Reject'),
        onPrivacy: () {},
      ),
    );
  }
}
```

## Pinned to the screen

`NdsCookieBannerLayer` pins it 16px from the bottom corner, full width on phones.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class CookieBannerLayerExample extends StatefulWidget {
  const CookieBannerLayerExample({super.key});

  @override
  State<CookieBannerLayerExample> createState() => _CookieBannerLayerExampleState();
}

class _CookieBannerLayerExampleState extends State<CookieBannerLayerExample> {
  bool _decided = false;

  @override
  Widget build(BuildContext context) {
    final theme = NdsTheme.of(context);
    return SizedBox(
      height: 400,
      child: NdsCookieBannerLayer(
        placement: .bottomLeft,
        banner: _decided
            ? null
            : NdsCookieBanner(
                onAccept: () => setState(() => _decided = true),
                onReject: () => setState(() => _decided = true),
                onPrivacy: () {},
              ),
        child: ColoredBox(
          color: theme.colors.surfaceSubtle,
          // The page sits at the top so the banner never covers it.
          child: Align(
            alignment: .topCenter,
            child: _decided
                ? NdsButton(
                    label: 'Cookie settings',
                    variant: .tertiary,
                    onPressed: () => setState(() => _decided = false),
                  )
                : Padding(
                    padding: const .all(NdsSpacing.s300),
                    child: Text('The page', style: theme.typography.bodyMedium),
                  ),
          ),
        ),
      ),
    );
  }
}
```
