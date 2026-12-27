import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/checkdigits/widget/checkdigits_imei.dart';

class CheckDigitsIMEISelection extends GCWSelection {
  const CheckDigitsIMEISelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        CheckDigitsIMEICheckNumber,
        CheckDigitsIMEICalculateCheckDigit,
        CheckDigitsIMEICalculateMissingDigit
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
