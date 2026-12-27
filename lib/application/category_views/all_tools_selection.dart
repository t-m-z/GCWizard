import 'package:gc_wizard/application/tools/widget/gcw_filtered_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:material_ui/material_ui.dart';

/// List of all tools, opened from the tools page
class AllToolsSelection extends GCWSelection {
  final List<GCWTool> toolList;

  const AllToolsSelection({super.key, required this.toolList});

  @override
  Widget build(BuildContext context) {
    return GCWFilteredToolList(toolList: toolList, includeUnlistedTools: true);
  }
}
