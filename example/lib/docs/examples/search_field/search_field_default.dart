import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class SearchFieldDefaultExample extends StatelessWidget {
  const SearchFieldDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NdsSearchField(
            placeholder: 'Search services',
            onSubmitted: (q) =>
                NdsToast.show(context, message: q.isEmpty ? 'Enter a word to search for.' : 'Searching for "$q"'),
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSearchField(
            label: 'Search publications',
            showLabel: true,
            placeholder: 'Search publications',
            onSubmitted: (_) {},
          ),
          const SizedBox(height: NdsSpacing.s300),
          NdsSearchField(enabled: false, onSubmitted: (_) {}),
        ],
      ),
    );
  }
}
