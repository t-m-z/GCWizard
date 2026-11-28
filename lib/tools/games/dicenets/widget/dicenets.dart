import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/tools/games/dicenets/logic/dicenets_data.dart' as data;


const Map<data.DiceNets, String> _DICENET_IMAGES = {
  data.DiceNets.D6_LEFTHANDED: 'd6_lefthanded.png',
  data.DiceNets.D6_RIGHTHANDED: 'd6_righthanded.png'
};

class DiceNets extends StatefulWidget {
  const DiceNets({super.key}) : super();

  @override
  _DiceNetsState createState() => _DiceNetsState();
}

class _DiceNetsState extends State<DiceNets> {
  var _currentDiceNet = data.DiceNets.D6_RIGHTHANDED;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWDropDown<data.DiceNets>(
          value: _currentDiceNet,
          onChanged: (data.DiceNets newValue) {
            setState(() {
              _currentDiceNet = newValue;
            });
          },
          items: data.DiceNets.values.map((net) {
            var title = '';
            var description = '';

            switch (net) {
              case data.DiceNets.D6_RIGHTHANDED:
                title = 'dicenets_d6_righthanded_title';
                description = 'dicenets_d6_righthanded_description';
                break;
              case data.DiceNets.D6_LEFTHANDED:
                title = 'dicenets_d6_lefthanded_title';
                description = 'dicenets_d6_lefthanded_description';
                break;
            }

            return GCWDropDownMenuItem(
              value: net,
              child: i18n(context, title),
              subtitle: i18n(context, description)
            );
          }).toList(),
        ),
        GCWDefaultOutput(
          child: Image.asset('lib/tools/games/dicenets/assets/' + _DICENET_IMAGES[_currentDiceNet]!)
        )
      ],
    );
  }
}
