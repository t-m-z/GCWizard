import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_multiple_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/text_input_formatters/wrapper_for_masktextinputformatter.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/amsco/logic/amsco.dart';

class Amsco extends StatefulWidget {
  const Amsco({super.key});

  @override
  _AmscoState createState() => _AmscoState();
}

class _AmscoState extends State<Amsco> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _keyController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  String _currentKey = '';

  var _currentMode = GCWSwitchPosition.right;
  var _currentOneCharStart = GCWSwitchPosition.left;

  final _maskFormatter = GCWMaskTextInputFormatter(mask: '#' * 9, filter: {"#": RegExp(r'[ 0-9]')});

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
        GCWTwoOptionsSwitch(
          title: i18n(context, 'amsco_mode'),
          leftValue: i18n(context, 'amsco_mode_left'),
          rightValue: i18n(context, 'amsco_mode_right'),
          value: _currentOneCharStart,
          onChanged: (value) {
            setState(() {
              _currentOneCharStart = value;
            });
          },
        ),
        GCWTextDivider(text: i18n(context, 'common_key')),
        GCWTextField(
          hintText: i18n(context, 'amsco_key_hint'),
          inputFormatters: [_maskFormatter],
          controller: _keyController,
          onChanged: (text) {
            setState(() {
              _currentKey = text;
            });
          },
        ),
        _buildOutput(context)
      ],
    );
  }

  Widget _buildOutput(BuildContext context) {
    AmscoOutput _currentOutput;
    if (_currentMode == GCWSwitchPosition.left) {
      _currentOutput = encryptAmsco(_currentEncodeInput, _currentKey, _currentOneCharStart == GCWSwitchPosition.left);
    } else {
      _currentOutput = decryptAmsco(_currentDecodeInput, _currentKey, _currentOneCharStart == GCWSwitchPosition.left);
    }

    if (_currentOutput.errorCode != ErrorCode.OK) {
      switch (_currentOutput.errorCode) {
        case ErrorCode.Key:
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showSnackBar(i18n(context, 'amsco_error_key'), context);
          });
          break;
        default:
      }
      return const GCWDefaultOutput();
    } else if (_currentOutput.output.isEmpty) {
      return const GCWDefaultOutput();
    }

    return GCWMultipleOutput(
      children: [
        _currentOutput.output,
        GCWOutput(
          title: i18n(context, 'amsco_usedgrid'),
          child: GCWOutputText(
            text: _currentOutput.grid,
            isMonotype: true,
          ),
        )
      ],
    );
  }
}
