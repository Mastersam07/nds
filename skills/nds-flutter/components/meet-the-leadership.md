# Meet the leadership

Introduces an organisation's leaders: a short preview on the home page, or everyone with a search in About.

NDS spec: `meet-the-leadership`. Category: Patterns.

Design guidance: https://www.design.gov.ng/patterns/meet-the-leadership/

## Guidance

- List people in protocol order, never alphabetically.
- Use square head-and-shoulders photos.
- Write roles in plain words.

## Properties

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `String` | – | The section heading. |
| `people` | `List<NdsPersonCard>` | – | In protocol order. Each has `name`, `role`, `photo`, `badgeLabel` and `onPressed`. |
| `view` | `NdsLeadershipView` | preview | preview or all. |
| `lead` | `String?` | – | One sentence of about 80 characters. |
| `onViewAll` | `VoidCallback?` | – | Opens the full list, in the preview. |

## Preview

Up to four people and a View all button.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LeadershipPreviewExample extends StatelessWidget {
  const LeadershipPreviewExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsMeetTheLeadership(
      title: 'Meet the leadership',
      lead: 'The people who run the ministry and its departments.',
      view: .preview,
      onViewAll: () {},
      // In protocol order, not alphabetical.
      people: [
        NdsPersonCard(
          name: 'Dr Ada Okafor',
          role: 'Permanent Secretary',
          photo: const PhotoStandIn(initials: 'AO'),
          badgeLabel: 'Ministry',
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Chidi Nwosu',
          role: 'Director, Digital Services',
          photo: const PhotoStandIn(initials: 'CN'),
          badgeLabel: 'Agency',
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Hauwa Bello',
          role: 'Director, Finance and Accounts',
          photo: const PhotoStandIn(initials: 'HB'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Tunde Adeyemi',
          role: 'Director, Human Resources',
          photo: const PhotoStandIn(initials: 'TA'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Ngozi Eze',
          role: 'Director, Legal Services',
          photo: const PhotoStandIn(initials: 'NE'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Musa Ibrahim',
          role: 'Director, Planning, Research and Statistics',
          photo: const PhotoStandIn(initials: 'MI'),
          onPressed: () {},
        ),
      ],
    );
  }
}
```

## View all

Everyone, with a search by name or role. Try a name that isn't there.

```dart
import 'package:example/docs/stand_ins.dart';
import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class LeadershipAllExample extends StatelessWidget {
  const LeadershipAllExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NdsMeetTheLeadership(
      title: 'Meet the leadership',
      lead: 'The people who run the ministry and its departments.',
      view: .all,
      // In protocol order, not alphabetical.
      people: [
        NdsPersonCard(
          name: 'Dr Ada Okafor',
          role: 'Permanent Secretary',
          photo: const PhotoStandIn(initials: 'AO'),
          badgeLabel: 'Ministry',
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Chidi Nwosu',
          role: 'Director, Digital Services',
          photo: const PhotoStandIn(initials: 'CN'),
          badgeLabel: 'Agency',
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Hauwa Bello',
          role: 'Director, Finance and Accounts',
          photo: const PhotoStandIn(initials: 'HB'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Tunde Adeyemi',
          role: 'Director, Human Resources',
          photo: const PhotoStandIn(initials: 'TA'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Ngozi Eze',
          role: 'Director, Legal Services',
          photo: const PhotoStandIn(initials: 'NE'),
          onPressed: () {},
        ),
        NdsPersonCard(
          name: 'Musa Ibrahim',
          role: 'Director, Planning, Research and Statistics',
          photo: const PhotoStandIn(initials: 'MI'),
          onPressed: () {},
        ),
      ],
    );
  }
}
```
