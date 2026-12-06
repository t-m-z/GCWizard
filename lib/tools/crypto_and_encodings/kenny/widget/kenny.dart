import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kenny/logic/kenny.dart';

class Kenny extends StatefulWidget {
  const Kenny({super.key});

  @override
  _KennyState createState() => _KennyState();
}

class _KennyState extends State<Kenny> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _mController;
  late TextEditingController _pController;
  late TextEditingController _fController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  var _currentCaseSensitive = true;
  var _currentM = 'm';
  var _currentP = 'p';
  var _currentF = 'f';

  var _currentMode = GCWSwitchPosition.right;

  @override
  void initState() {
    super.initState();

    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
    _mController = TextEditingController(text: _currentM);
    _pController = TextEditingController(text: _currentP);
    _fController = TextEditingController(text: _currentF);
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    _mController.dispose();
    _pController.dispose();
    _fController.dispose();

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
        GCWTextDivider(text: i18n(context, 'common_key')),
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _mController,
                    onChanged: (text) {
                      setState(() {
                        _currentM = text;
                      });
                    },
                  )),
            ),
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _pController,
                    onChanged: (text) {
                      setState(() {
                        _currentP = text;
                      });
                    },
                  )),
            ),
            Expanded(
              child: Container(
                  padding: const EdgeInsets.only(left: 6, right: 6),
                  child: GCWTextField(
                    controller: _fController,
                    onChanged: (text) {
                      setState(() {
                        _currentF = text;
                      });
                    },
                  )),
            ),
          ],
        ),
        GCWOnOffSwitch(
          title: i18n(context, 'common_case_sensitive'),
          value: _currentCaseSensitive,
          onChanged: (value) {
            setState(() {
              _currentCaseSensitive = value;
            });
          },
        ),
        GCWDefaultOutput(child: _buildOutput())
      ],
    );
  }

  String _buildOutput() {
    var input = _currentMode == GCWSwitchPosition.left ? _currentEncodeInput : _currentDecodeInput;
    if (input.isEmpty || _currentM.isEmpty || _currentP.isEmpty || _currentF.isEmpty) return '';

    var key = [_currentM, _currentP, _currentF];
    return _currentMode == GCWSwitchPosition.left
        ? encryptKenny(input, key, _currentCaseSensitive)
        : decryptKenny(input, key, _currentCaseSensitive);
  }
}
