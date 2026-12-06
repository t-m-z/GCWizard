import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gc_code/logic/gc_code.dart';

class GCCode extends StatefulWidget {
  const GCCode({super.key});

  @override
  _GCCodeState createState() => _GCCodeState();
}

class _GCCodeState extends State<GCCode> {
  late TextEditingController _gcCodeInputController;

  String _currentGCCodeInput = 'GC';
  int _currentID = 1;
  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;

  @override
  void initState() {
    super.initState();
    _gcCodeInputController = TextEditingController(text: _currentGCCodeInput);
  }

  @override
  void dispose() {
    _gcCodeInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          value: _currentMode,
          style: GCWSwitchstyle.button,
          onChanged: (value) {
            setState(() {
              _currentMode = value;
            });
          },
        ),
        _currentMode == GCWSwitchPosition.right
            ? GCWTextField(
                title: i18n(context, 'common_chiffretext'),
                controller: _gcCodeInputController,
                onChanged: (text) {
                  setState(() {
                    _currentGCCodeInput = text;
                  });
                },
              )
            : GCWIntegerSpinner(
                value: _currentID,
                min: 0,
                onChanged: (value) {
                  setState(() {
                    _currentID = value;
                  });
                },
              ),
        GCWDefaultOutput(child: _buildOutput(context))
      ],
    );
  }

  String _buildOutput(BuildContext context) {
    var output = '';

    if (_currentMode == GCWSwitchPosition.right) {
      try {
        var id = gcCodeToID(_currentGCCodeInput);
        output = id == null ? '' : '$id';
      } on FormatException catch (e) {
        output = i18n(context, e.message);
      }
    } else {
      output = idToGCCode(_currentID);
    }

    return output;
  }
}
