import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_alphabetmodification_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_web_statefulwidget.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/_common/logic/crypt_alphabet_modification.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/playfair/logic/playfair.dart';

const String _apiSpecification = '''
{
  "/playfair" : {
    "get": {
      "summary": "Playfair Tool",
      "responses": {
        "204": {
          "description": "Tool loaded. No response data."
        }
      },
      "parameters" : [
        {
          "in": "query",
          "name": "input",
          "required": true,
          "description": "Input data",
          "schema": {
            "type": "string"
          }
        },
        {
          "in": "query",
          "name": "key",
          "required": true,
          "description": "Playfair key",
          "schema": {
            "type": "string"
          }
        },
        {
          "in": "query",
          "name": "mode",
          "description": "Defines encoding or decoding mode",
          "schema": {
            "type": "string",
            "enum": [
              "encode",
              "decode"
            ],
            "default": "decode"
          }
        }
      ]
    }
  }
}
''';

class Playfair extends GCWWebStatefulWidget {
  Playfair({super.key}) : super(apiSpecification: _apiSpecification);

  @override
  _PlayfairState createState() => _PlayfairState();
}

class _PlayfairState extends State<Playfair> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _keyController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  String _currentKey = '';

  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;
  AlphabetModificationMode _currentModificationMode = AlphabetModificationMode.J_TO_I;

  @override
  void initState() {
    super.initState();

    if (widget.hasWebParameter()) {
      if (widget.getWebParameter('mode') == 'encode') {
        _currentMode = GCWSwitchPosition.left;
      }

      var input = widget.getWebParameter('input');
      if (input != null) {
        if (_currentMode == GCWSwitchPosition.left) {
          _currentEncodeInput = input;
        } else {
          _currentDecodeInput = input;
        }
      }
      _currentKey = widget.getWebParameter('key') ?? _currentKey;
      widget.webParameter = null;
    }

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
        GCWTextField(
          hintText: i18n(context, 'common_key'),
          controller: _keyController,
          onChanged: (text) {
            setState(() {
              _currentKey = text;
            });
          },
        ),
        GCWAlphabetModificationDropDown(
          value: _currentModificationMode,
          allowedModifications: const [
            AlphabetModificationMode.J_TO_I,
            AlphabetModificationMode.W_TO_VV,
            AlphabetModificationMode.C_TO_K
          ],
          onChanged: (value) {
            setState(() {
              _currentModificationMode = value;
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
      output = encryptPlayfair(_currentEncodeInput, _currentKey, mode: _currentModificationMode);
    } else {
      output = decryptPlayfair(_currentDecodeInput, _currentKey, mode: _currentModificationMode);
    }

    return GCWDefaultOutput(child: output);
  }
}
