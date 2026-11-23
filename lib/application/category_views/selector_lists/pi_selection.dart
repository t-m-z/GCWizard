import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/science_and_technology/irrational_numbers/pi/widget/pi.dart';

class PiSelection extends GCWSelection {
  const PiSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final _toolList = filterTools(const {
        PiNthDecimal,
        PiDecimalRange,
        PiSearch
      });

    return GCWToolList(toolList: _toolList);
  }
}
