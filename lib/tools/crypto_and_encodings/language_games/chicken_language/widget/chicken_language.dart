import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/chicken_language/logic/chicken_language.dart';

class ChickenLanguage extends StatefulWidget {
  const ChickenLanguage({super.key});

  @override
  _ChickenLanguageState createState() => _ChickenLanguageState();
}

class _ChickenLanguageState extends State<ChickenLanguage> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  var _currentMode = GCWSwitchPosition.right;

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
        GCWDefaultOutput(child: _buildOutput())
      ],
    );
  }

  String _buildOutput() {
    var out = _currentMode == GCWSwitchPosition.left
        ? encryptChickenLanguage(_currentEncodeInput)
        : decryptChickenLanguage(_currentDecodeInput);

    return out;
  }
}
