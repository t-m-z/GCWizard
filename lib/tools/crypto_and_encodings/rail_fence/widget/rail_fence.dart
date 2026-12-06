import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/text_input_formatters/wrapper_for_masktextinputformatter.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rail_fence/logic/rail_fence.dart';

class RailFence extends StatefulWidget {
  const RailFence({super.key});

  @override
  _RailFenceState createState() => _RailFenceState();
}

class _RailFenceState extends State<RailFence> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  var _currentKey = 2;
  String _currentPassword = '';
  var _currentOffset = 0;

  var _currentMode = GCWSwitchPosition.right;

  final _maskInputFormatter = GCWMaskTextInputFormatter(mask: '#' * 10000, filter: {"#": RegExp(r'[A-Za-z]')});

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
            }),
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
        GCWIntegerSpinner(
          title: i18n(context, 'railfence_key'),
          value: _currentKey,
          min: 2,
          max: (_currentMode == GCWSwitchPosition.left ? _currentEncodeInput : _currentDecodeInput).length,
          onChanged: (value) {
            setState(() {
              _currentKey = value;
            });
          },
        ),
        GCWTextField(
          flexValues: [1, 3],
          title: i18n(context, 'railfence_optionalpassword'),
          maxLength: _currentKey,
          inputFormatters: [_maskInputFormatter],
          onChanged: (text) {
            setState(() {
              _currentPassword = text;
            });
          },
        ),
        GCWIntegerSpinner(
          title: i18n(context, 'railfence_offset'),
          min: 0,
          max: (_currentMode == GCWSwitchPosition.left ? _currentEncodeInput : _currentDecodeInput).length,
          value: _currentOffset,
          onChanged: (value) {
            setState(() {
              _currentOffset = value;
            });
          },
        ),
        GCWDefaultOutput(child: _calculateOutput())
      ],
    );
  }

  String _calculateOutput() {
    return _currentMode == GCWSwitchPosition.left
        ? encryptRailFence(_currentEncodeInput, _currentKey, offset: _currentOffset, password: _currentPassword)
        : decryptRailFence(_currentDecodeInput, _currentKey, offset: _currentOffset, password: _currentPassword);
  }
}
