import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Removes the type name that [PreferDotShorthands] reports, leaving the
/// `.member` dot shorthand.
class UseDotShorthand extends ResolvedCorrectionProducer {
  static const _kind = FixKind('nds.fix.useDotShorthand', DartFixKindPriority.standard, 'Use a dot shorthand');
  static const _allKind = FixKind(
    'nds.fix.useDotShorthand.multi',
    DartFixKindPriority.inFile,
    'Use dot shorthands everywhere in the file',
  );

  UseDotShorthand({required super.context});

  @override
  CorrectionApplicability get applicability => .acrossSingleFile;

  @override
  FixKind get fixKind => _kind;

  @override
  FixKind get multiFixKind => _allKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final offset = diagnosticOffset;
    final length = diagnosticLength;
    if (offset == null || length == null) return;
    await builder.addDartFileEdit(file, (builder) {
      builder.addDeletion(range.startOffsetLength(offset, length));
    });
  }
}
