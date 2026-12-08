# Header

The site masthead: lockup, optional search, primary navigation and an optional ReportGov button.

NDS spec: `header`. Category: Layout.

Design guidance: https://www.design.gov.ng/components/header/

## Guidance

- Use one header on every screen, under the official banner, the same everywhere.
- Keep top-level sections to about five to seven, in the same order, with Home first and Contact last.
- Use 1 to 3 everyday words per label, matching the page heading. Avoid "Other" and "Resources".
- Mark the section people are in with `current`.
- Submenus open on tap or Enter, not hover, and can't have submenus of their own.
- Pick one mobile menu style per site.
- Don't change the header colours, or add images, adverts or a second menu to it.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `lockup` | `Widget` | – | Usually an `NdsLockup`. |
| `navigation` | `List<NdsNavItem>` | – | `label`, `onPressed` or `links`, `current`, `subMenuType`, `subMenuHeading`. Descriptions on rich submenu links go beyond the NDS spec. |
| `onSearch` | `ValueChanged<String>?` | – | Shows search: a field on desktop, a button on phones. |
| `onReportGov` | `VoidCallback?` | – | Shows the red ReportGov button. |
| `tools` | `List<Widget>` | – | Extra controls, such as `NdsLanguageSwitcher`. |
| `device` | `NdsDevice?` | – | Desktop or mobile layout. Null uses mobile on phones. |
| `mobileMenu` | `NdsHeaderMobileMenu` | drillDown | drillDown or dropdown. |
| `loading` | `bool` | false | Shows placeholders. |
| `brandRule` | `bool` | false | A Naija Green rule under the header. The NDS 1.2.0 stylesheet hides it. |
| `backSemanticLabel` | `String Function(String section)?` | – | Names the mobile Back row for screen readers, like "Back from Services". |
| `keyboard` | `–` | – | Escape closes menus and returns focus to their button. Drilling in focuses Back; going back focuses the section. |

## Desktop

Sections with links open a submenu: a list, or rich links with descriptions.

```dart
import 'dart:math' as math;

import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderDesktopExample extends StatelessWidget {
  const HeaderDesktopExample({super.key});

  @override
  // The desktop layout needs room. On a phone the preview scrolls sideways
  // instead of squeezing the lockup.
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      scrollDirection: .horizontal,
      child: SizedBox(width: math.max(box.maxWidth, 720), child: _header()),
    ),
  );

  Widget _header() => NdsHeader(
    device: .desktop,
    lockup: NdsLockup(
      type: .ministry,
      name: 'Example Affairs',
      coatOfArms: const ArmsStandIn(),
      mobile: false,
      onPressed: () {},
    ),
    onSearch: (query) {},
    onReportGov: () {},
    navigation: [
      NdsNavItem(label: 'Home', onPressed: () {}),
      NdsNavItem(
        label: 'Services',
        current: true,
        links: [
          NdsNavLink(label: 'Passports', onPressed: () {}),
          NdsNavLink(label: 'Births and deaths', onPressed: () {}),
          NdsNavLink(label: 'Fees and payments', onPressed: () {}),
        ],
      ),
      NdsNavItem(
        label: 'About us',
        subMenuType: .rich,
        subMenuHeading: 'Who we are',
        links: [
          NdsNavLink(label: 'Our mandate', description: 'What the law asks us to do.', onPressed: () {}),
          NdsNavLink(label: 'Leadership', description: 'The people who run the ministry.', onPressed: () {}),
        ],
      ),
      NdsNavItem(label: 'News', onPressed: () {}),
      NdsNavItem(label: 'Contact', onPressed: () {}),
    ],
  );
}
```

## Mobile

Menu opens the navigation under the header; sections drill down to their links.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderMobileExample extends StatelessWidget {
  const HeaderMobileExample({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 375,
    child: NdsHeader(
      device: .mobile,
      mobileMenu: .drillDown,
      lockup: NdsLockup(
        type: .agency,
        name: 'Example Records Agency',
        coatOfArms: const ArmsStandIn(),
        mobile: true,
        onPressed: () {},
      ),
      onSearch: (query) {},
      onReportGov: () {},
      navigation: [
        NdsNavItem(label: 'Home', current: true, onPressed: () {}),
        NdsNavItem(
          label: 'Services',
          links: [
            NdsNavLink(label: 'Register a business', onPressed: () {}),
            NdsNavLink(label: 'File annual returns', onPressed: () {}),
          ],
        ),
        NdsNavItem(label: 'Contact', onPressed: () {}),
      ],
    ),
  );
}
```

## Loading

Grey placeholders while the identity and menu load.

```dart
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class HeaderLoadingExample extends StatelessWidget {
  const HeaderLoadingExample({super.key});

  @override
  Widget build(BuildContext context) => NdsHeader(
    device: .desktop,
    loading: true,
    lockup: const SizedBox.shrink(),
    onSearch: (query) {},
    onReportGov: () {},
    navigation: const [
      NdsNavItem(label: 'Home'),
      NdsNavItem(label: 'Services'),
      NdsNavItem(label: 'About us'),
      NdsNavItem(label: 'News'),
      NdsNavItem(label: 'Contact'),
    ],
  );
}
```
