import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/prefer_dot_shorthands.dart';
import 'src/use_dot_shorthand_fix.dart';

final plugin = NdsLintsPlugin();

/// Lint rules and quick fixes for nds_flutter code.
class NdsLintsPlugin extends Plugin {
  @override
  String get name => 'nds_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerLintRule(PreferDotShorthands());
    registry.registerFixForRule(PreferDotShorthands.code, UseDotShorthand.new);
  }
}
