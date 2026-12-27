import 'package:gc_wizard/application/tools/widget/gcw_filtered_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:material_ui/material_ui.dart';

/// Tool list with one card per letter and the letter bar, or sorted by frequency (then by name) in a single card.
/// For lists without search field, filter and sorting of their own.
class GCWToolCardList extends StatelessWidget {
  final Iterable<GCWTool> toolList;
  final bool sortByFrequency;

  const GCWToolCardList({super.key, required this.toolList, this.sortByFrequency = false});

  @override
  Widget build(BuildContext context) {
    return GCWFilteredToolList(
      toolList: toolList.toList(),
      showControls: false,
      sortByFrequency: sortByFrequency,
    );
  }
}
