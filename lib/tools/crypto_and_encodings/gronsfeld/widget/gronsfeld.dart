import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_integer_textfield.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gronsfeld/logic/gronsfeld.dart';
import 'package:material_ui/material_ui.dart';

class Gronsfeld extends StatefulWidget {
  const Gronsfeld({super.key});

  @override
  _GronsfeldState createState() => _GronsfeldState();
}

class _GronsfeldState extends State<Gronsfeld> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _keyController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  String _currentKey = '';
  int _currentAValue = 0;
  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;
  bool _currentAutokey = false;

  @override
  void initState() {
    super.initState();
    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
    _keyController = TextEditingController(text: _currentKey);
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          style: GCWSwitchstyle.button,
          value: _currentMode,
          onChanged: (value) {
            setState(() {
              _currentMode = value;
            });
          },
        ),
        _currentMode == GCWSwitchPosition.left
            ? GCWTextField(
                title: i18n(context, 'common_plaintext'),
                controller: _encodeController,
                onChanged: (text) {
                  setState(() {
                    _currentEncodeInput = text;
                  });
                },
              )
            : GCWTextField(
                title: i18n(context, 'common_chiffretext'),
                controller: _decodeController,
                onChanged: (text) {
                  setState(() {
                    _currentDecodeInput = text;
                  });
                },
              ),
        GCWIntegerTextField(
          hintText: i18n(context, 'common_key'),
          controller: _keyController,
          onChanged: (value) {
            setState(() {
              _currentKey = value.text;
            });
          },
        ),
        GCWIntegerSpinner(
          title: 'A',
          value: _currentAValue,
          onChanged: (value) {
            setState(() {
              _currentAValue = value;
            });
          },
        ),
        GCWOnOffSwitch(
          title: i18n(context, 'vigenere_autokey'),
          value: _currentAutokey,
          onChanged: (value) {
            setState(() {
              _currentAutokey = value;
            });
          },
        ),
        _buildOutput(context)
      ],
    );
  }

  Widget _buildOutput(BuildContext context) {
    var output = '';

    if (_currentMode == GCWSwitchPosition.left) {
      output = encryptGronsfeld(_currentEncodeInput, _currentKey, _currentAutokey, aValue: _currentAValue);
    } else {
      output = decryptGronsfeld(_currentDecodeInput, _currentKey, _currentAutokey, aValue: _currentAValue);
    }

    return GCWDefaultOutput(child: output);
  }
}
