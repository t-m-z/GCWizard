import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/number_sequences/pell/widget/pell.dart';

class NumberSequencePellSelection extends GCWSelection {
  const NumberSequencePellSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        NumberSequencePellNthNumber,
        NumberSequencePellRange,
        NumberSequencePellDigits,
        NumberSequencePellCheckNumber,
        NumberSequencePellContainsDigits
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
