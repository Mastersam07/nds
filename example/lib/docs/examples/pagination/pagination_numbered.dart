import 'package:flutter/widgets.dart';
import 'package:nds_flutter/nds_flutter.dart';

class PaginationNumberedExample extends StatefulWidget {
  const PaginationNumberedExample({super.key});

  @override
  State<PaginationNumberedExample> createState() => _PaginationNumberedExampleState();
}

class _PaginationNumberedExampleState extends State<PaginationNumberedExample> {
  int _page = 7;

  @override
  Widget build(BuildContext context) {
    return NdsPagination(currentPage: _page, totalPages: 20, onPageChanged: (p) => setState(() => _page = p));
  }
}
