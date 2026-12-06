import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/houdini/logic/houdini.dart';
import 'package:material_ui/material_ui.dart';

class Houdini extends StatefulWidget {
  const Houdini({super.key});

  @override
  _HoudiniState createState() => _HoudiniState();
}

class _HoudiniState extends State<Houdini> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';

  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;
  GCWSwitchPosition _currentCryptMode = GCWSwitchPosition.left;

  @override
  void initState() {
    super.initState();
    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          style: GCWSwitchstyle.button,
          value: _currentMode,
          onChanged: (mode) {
            setState(() {
              _currentMode = mode;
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
        GCWTwoOptionsSwitch(
          value: _currentCryptMode,
          title: i18n(context, 'houdini_cryptmode'),
          leftValue: i18n(context, 'houdini_cryptmode_numbers'),
          rightValue: i18n(context, 'houdini_cryptmode_letters'),
          onChanged: (mode) {
            setState(() {
              _currentCryptMode = mode;
            });
          },
        ),
        _buildOutput()
      ],
    );
  }

  HoudiniMode _houdiniMode() {
    return _currentCryptMode == GCWSwitchPosition.left ? HoudiniMode.NUMBERS : HoudiniMode.LETTERS;
  }

  Widget _buildOutput() {
    Map<int, String>? outputs;
    if (_currentMode == GCWSwitchPosition.left) {
      outputs = encodeHoudini(_currentEncodeInput, _houdiniMode());
    } else {
      outputs = decodeHoudini(_currentDecodeInput, _houdiniMode());
    }

    if (outputs == null) return const GCWDefaultOutput();

    if (outputs[10] == null || outputs[0] == outputs[10]) {
      return GCWDefaultOutput(child: outputs[0]);
    } else {
      return Column(
        children: [
          GCWOutput(
            title: i18n(context, 'common_output') + ': "BE QUICK" = 0',
            child: outputs[0],
          ),
          GCWOutput(
            title: i18n(context, 'common_output') + ': "BE QUICK" = 10',
            child: outputs[10],
          ),
        ],
      );
    }
  }
}
