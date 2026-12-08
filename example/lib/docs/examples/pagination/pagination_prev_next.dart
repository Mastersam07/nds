import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class PaginationPrevNextExample extends StatefulWidget {
  const PaginationPrevNextExample({super.key});

  @override
  State<PaginationPrevNextExample> createState() => _PaginationPrevNextExampleState();
}

class _PaginationPrevNextExampleState extends State<PaginationPrevNextExample> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    return NdsPagination(
      type: NdsPaginationType.prevNext,
      currentPage: _page,
      totalPages: 4,
      onPageChanged: (p) => setState(() => _page = p),
    );
  }
}
