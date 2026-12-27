import 'package:gc_wizard/application/tools/widget/gcw_filtered_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:material_ui/material_ui.dart';

class ScienceAndTechnologySelection extends GCWSelection {
  const ScienceAndTechnologySelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterCategory(ToolCategory.SCIENCE_AND_TECHNOLOGY);

    return GCWFilteredToolList(toolList: _toolList.toList());
  }
}
