import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_alphabetmodification_dropdown.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/text_input_formatters/wrapper_for_masktextinputformatter.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/_common/logic/crypt_alphabet_modification.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/tap_code/logic/tap_code.dart';

class TapCode extends StatefulWidget {
  const TapCode({super.key});

  @override
  _TapCodeState createState() => _TapCodeState();
}

class _TapCodeState extends State<TapCode> {
  late TextEditingController _encryptionController;
  late TextEditingController _decryptionController;

  var _currentEncryptionInput = '';
  var _currentDecryptionInput = '';
  AlphabetModificationMode _currentModificationMode = AlphabetModificationMode.J_TO_I;
  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;

  final _maskFormatter = GCWMaskTextInputFormatter(mask: '## ' * 100000 + '##', filter: {"#": RegExp(r'[1-5]')});

  @override
  void initState() {
    super.initState();

    _encryptionController = TextEditingController(text: _currentEncryptionInput);
    _decryptionController = TextEditingController(text: _currentDecryptionInput);
  }

  @override
  void dispose() {
    _encryptionController.dispose();
    _decryptionController.dispose();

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
        _currentMode == GCWSwitchPosition.left
            ? GCWTextField(
                title: i18n(context, 'common_plaintext'),
                controller: _encryptionController,
                onChanged: (text) {
                  setState(() {
                    _currentEncryptionInput = text;
                  });
                },
              )
            : GCWTextField(
                title: i18n(context, 'common_chiffretext'),
                inputFormatters: [_maskFormatter],
                controller: _decryptionController,
                onChanged: (text) {
                  setState(() {
                    _currentDecryptionInput = text;
                  });
                },
              ),
        GCWAlphabetModificationDropDown(
          value: _currentModificationMode,
          onChanged: (value) {
            setState(() {
              _currentModificationMode = value;
            });
          },
        ),
        GCWDefaultOutput(child: _calculateOutput())
      ],
    );
  }

  String _calculateOutput() {
    if (_currentMode == GCWSwitchPosition.left) {
      return encryptTapCode(_currentEncryptionInput, mode: _currentModificationMode);
    } else {
      return decryptTapCode(_currentDecryptionInput, mode: _currentModificationMode);
    }
  }
}
