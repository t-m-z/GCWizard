import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/number_sequences/jacobsthal_oblong/widget/jacobsthal_oblong.dart';

class NumberSequenceJacobsthalOblongSelection extends GCWSelection {
  const NumberSequenceJacobsthalOblongSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        NumberSequenceJacobsthalOblongNthNumber,
        NumberSequenceJacobsthalOblongRange,
        NumberSequenceJacobsthalOblongDigits,
        NumberSequenceJacobsthalOblongCheckNumber,
        NumberSequenceJacobsthalOblongContainsDigits
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
