import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/gcw_web_statefulwidget.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/text_input_formatters/wrapper_for_masktextinputformatter.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/jupiter/logic/jupiter.dart';

const String _apiSpecification = '''
{
  "/Jupiter" : {
    "get": {
      "summary": "Jupiter Tool",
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
          "description": "OneTimePad key",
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

class Jupiter extends GCWWebStatefulWidget {
  Jupiter({super.key}) : super(apiSpecification: _apiSpecification);

  @override
  _JupiterState createState() => _JupiterState();
}

class _JupiterState extends State<Jupiter> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _otpController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;
  var _currentOneTimePadMode = false;

  var _currentOneTimePad = '';

  final _maskFormatter = GCWMaskTextInputFormatter(mask: '##### ' * 100000 + '#####', filter: {"#": RegExp(r'\d')});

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
      var _otpKey = widget.getWebParameter('key');
      if (_otpKey != null && _otpKey.isNotEmpty) {
        _currentOneTimePad = _otpKey;
        _currentOneTimePadMode = true;
      }
      widget.webParameter = null;
    }

    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
    _otpController = TextEditingController(text: _currentOneTimePad);
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    _otpController.dispose();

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
        GCWOnOffSwitch(
          title: i18n(context, 'common_onetimepad'),
          value: _currentOneTimePadMode,
          onChanged: (value) {
            setState(() {
              _currentOneTimePadMode = value;
            });
          },
        ),
        _currentOneTimePadMode
            ? GCWTextField(
          controller: _otpController,
          inputFormatters: [_maskFormatter],
          hintText: '12345 67890 12...',
          onChanged: (value) {
            setState(() {
              _currentOneTimePad = value;
            });
          },
        )
            : Container(),
        GCWDefaultOutput(child: _buildOutput()),
      ],
    );
  }

  String _buildOutput() {
    if (_currentMode == GCWSwitchPosition.left) {
      return encryptJupiter(_currentEncodeInput, _currentOneTimePad);
    } else {
      if (_currentDecodeInput.replaceAll(RegExp(r'\s'), '').length % 5 == 0) {
        return decryptJupiter(_currentDecodeInput, _currentOneTimePad);
      } else {
        return i18n(context, 'common_error_invalid_length_5');
      }
    }
  }
}
