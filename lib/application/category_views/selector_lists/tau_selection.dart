import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/irrational_numbers/tau/widget/tau.dart';

class TauSelection extends GCWSelection {
  const TauSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        TauNthDecimal,
        TauDecimalRange,
        TauSearch
      });

    return GCWToolCardList(toolList: _toolList);
  }
}
