import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/gcw_toolbar.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/abaddon/logic/abaddon.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/text_widget_utils.dart';

class Abaddon extends StatefulWidget {
  const Abaddon({super.key});

  @override
  _AbaddonState createState() => _AbaddonState();
}

class _AbaddonState extends State<Abaddon> {
  late TextEditingController _inputControllerEncode;
  late TextEditingController _inputControllerDecode;
  late TextEditingController _aController;
  late TextEditingController _bController;
  late TextEditingController _cController;

  var _currentInputDecode = '';
  var _currentInputEncode = '';
  var _currentA = '¥';
  var _currentB = 'µ';
  var _currentC = 'þ';

  var _currentMode = GCWSwitchPosition.right;

  @override
  void initState() {
    super.initState();

    _inputControllerEncode = TextEditingController(text: _currentInputEncode);
    _inputControllerDecode = TextEditingController(text: _currentInputDecode);
    _aController = TextEditingController(text: _currentA);
    _bController = TextEditingController(text: _currentB);
    _cController = TextEditingController(text: _currentC);
  }

  @override
  void dispose() {
    _inputControllerEncode.dispose();
    _inputControllerDecode.dispose();
    _aController.dispose();
    _bController.dispose();
    _cController.dispose();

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
          controller: _inputControllerEncode,
          onChanged: (text) {
            setState(() {
              _currentInputEncode = text;
            });
          },
        )
        : GCWTextField(
          title: i18n(context, 'common_chiffretext'),
          controller: _inputControllerDecode,
          onChanged: (text) {
            setState(() {
              _currentInputDecode = text;
            });
          },
        ),
        _buildInputButtons(context),
        GCWTextDivider(text: i18n(context, 'common_key')),
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _aController,
                    onChanged: (text) {
                      setState(() {
                        _currentA = text;
                      });
                    },
                  )),
            ),
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _bController,
                    onChanged: (text) {
                      setState(() {
                        _currentB = text;
                      });
                    },
                  )),
            ),
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _cController,
                    onChanged: (text) {
                      setState(() {
                        _currentC = text;
                      });
                    },
                  )),
            ),
          ],
        ),
        GCWDefaultOutput(child: _buildOutput())
      ],
    );
  }

  Widget _buildInputButtons(BuildContext context) {
    if (_currentMode == GCWSwitchPosition.left) return Container();

    return GCWToolBar(children: [
      GCWButton(
        text: _currentA,
        onPressed: () {
          setState(() {
            _addCharacter(_currentA);
          });
        },
      ),
      GCWButton(
        text: _currentB,
        onPressed: () {
          setState(() {
            _addCharacter(_currentB);
          });
        },
      ),
      GCWButton(
        text: _currentC,
        onPressed: () {
          setState(() {
            _addCharacter(_currentC);
          });
        },
      ),
      GCWIconButton(
        icon: Icons.backspace,
        onPressed: () {
          setState(() {
            if (_currentMode == GCWSwitchPosition.left) {
              _currentInputEncode =
                  textControllerDoBackSpace(_currentInputEncode, _inputControllerEncode);
            } else {
              _currentInputDecode =
                  textControllerDoBackSpace(_currentInputDecode, _inputControllerDecode);
            }
          });
        },
      ),
    ]);
  }

  void _addCharacter(String input) {
    if (_currentMode == GCWSwitchPosition.left) {
      _currentInputEncode =
          textControllerInsertText(input, _currentInputEncode, _inputControllerEncode);
    } else {
      _currentInputDecode =
          textControllerInsertText(input, _currentInputDecode, _inputControllerDecode);
    }
  }

  String _buildOutput() {
    if (_currentA.isEmpty || _currentB.isEmpty || _currentC.isEmpty) return '';

    var key = {YEN: _currentA, MY: _currentB, THORN: _currentC};
    return _currentMode == GCWSwitchPosition.left
        ? encryptAbaddon(_currentInputEncode, key)
        : decryptAbaddon(_currentInputDecode, key);
  }
}
