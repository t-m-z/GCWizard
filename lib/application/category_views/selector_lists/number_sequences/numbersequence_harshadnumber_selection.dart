import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/number_sequences/harshad/widget/harshad_numbers.dart';
import 'package:material_ui/material_ui.dart';

class NumberSequenceHarshadNumbersSelection extends GCWSelection {
  const NumberSequenceHarshadNumbersSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        NumberSequenceHarshadNumbersNthNumber,
        NumberSequenceHarshadNumbersRange,
        NumberSequenceHarshadNumbersDigits,
        NumberSequenceHarshadNumbersCheckNumber,
        NumberSequenceHarshadNumbersContainsDigits
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
