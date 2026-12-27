import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/checkdigits/widget/checkdigits_de_taxid.dart';

class CheckDigitsDETaxIDSelection extends GCWSelection {
  const CheckDigitsDETaxIDSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        CheckDigitsDETaxIDCheckNumber,
        CheckDigitsDETaxIDCalculateCheckDigit,
        CheckDigitsDETaxIDCalculateMissingDigit
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
