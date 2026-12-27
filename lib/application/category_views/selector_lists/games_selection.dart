import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_filtered_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';

class GamesSelection extends GCWSelection {
  const GamesSelection({super.key});

  static Iterable<GCWTool> tools() =>
      filterCategory(ToolCategory.GAMES, symbolTables: const {'billrd_balls', 'snooker'});

  @override
  Widget build(BuildContext context) {
    return GCWFilteredToolList(toolList: tools().toList());
  }
}
