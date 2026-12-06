import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/duck_speak/logic/duck_speak.dart';

class DuckSpeak extends StatefulWidget {
  const DuckSpeak({super.key});

  @override
  _DuckSpeakState createState() => _DuckSpeakState();
}

class _DuckSpeakState extends State<DuckSpeak> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  var _currentMode = GCWSwitchPosition.right;
  var _currentDuckSpeakMode = GCWSwitchPosition.left;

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
        GCWTwoOptionsSwitch(
          value: _currentDuckSpeakMode,
          title: i18n(context, 'duckspeak_version'),
          leftValue: i18n(context, 'duckspeak_version_normal'),
          rightValue: i18n(context, 'duckspeak_version_onlydigits'),
          onChanged: (value) {
            setState(() {
              _currentDuckSpeakMode = value;
            });
          },
        ),
        GCWDefaultOutput(child: _buildOutput())
      ],
    );
  }

  String _buildOutput() {
    if (_currentDuckSpeakMode == GCWSwitchPosition.left) {
      return _currentMode == GCWSwitchPosition.left ? encodeDuckSpeak(_currentEncodeInput) : decodeDuckSpeak(_currentDecodeInput);
    } else {
      if (_currentMode == GCWSwitchPosition.left) {
        var numbers = _currentEncodeInput
            .replaceAll(RegExp(r'\D'), '')
            .split('')
            .map((number) => int.tryParse(number))
            .whereType<int>()
            .toList();
        return encodeDuckSpeakNumbers(numbers);
      } else {
        return decodeDuckSpeakNumbers(_currentDecodeInput).join();
      }
    }
  }
}
