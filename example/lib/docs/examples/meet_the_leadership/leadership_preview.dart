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
      view: NdsLeadershipView.preview,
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
