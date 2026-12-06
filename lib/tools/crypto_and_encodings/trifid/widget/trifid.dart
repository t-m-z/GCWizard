import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_multiple_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/polybios/logic/polybios.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/trifid/logic/trifid.dart';

class Trifid extends StatefulWidget {
  const Trifid({super.key});

  @override
  _TrifidState createState() => _TrifidState();
}

class _TrifidState extends State<Trifid> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _alphabetController;

  var _currentMode = GCWSwitchPosition.right;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  String _currentAlphabet = '';
  int _currentBlockSize = 4;

  PolybiosMode _currentTrifidMode = PolybiosMode.AZ09;

  @override
  void initState() {
    super.initState();
    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
    _alphabetController = TextEditingController(text: _currentAlphabet);
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    _alphabetController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var TrifidModeItems = {
      PolybiosMode.AZ09: i18n(context, 'trifid_mode_az09'),
      PolybiosMode.ZA90: i18n(context, 'trifid_mode_za90'),
      PolybiosMode.CUSTOM: i18n(context, 'trifid_mode_custom'),
    };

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
                controller: _encodeController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z+]')),
                ],
                onChanged: (text) {
                  setState(() {
                    _currentEncodeInput = text;
                  });
                },
              )
            : GCWTextField(
                title: i18n(context, 'common_chiffretext'),
                controller: _decodeController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z+]')),
                ],
                onChanged: (text) {
                  setState(() {
                    _currentDecodeInput = text;
                  });
                },
              ),
        GCWIntegerSpinner(
          title: i18n(context, 'trifid_block_size'),
          value: _currentBlockSize,
          min: 2,
          onChanged: (value) {
            setState(() {
              _currentBlockSize = value;
            });
          },
        ),
        GCWTextDivider(text: i18n(context, 'common_alphabet')),
        GCWDropDown<PolybiosMode>(
          value: _currentTrifidMode,
          onChanged: (value) {
            setState(() {
              _currentTrifidMode = value;
            });
          },
          items: TrifidModeItems.entries.map((mode) {
            return GCWDropDownMenuItem(
              value: mode.key,
              child: mode.value,
            );
          }).toList(),
        ),
        _currentTrifidMode == PolybiosMode.CUSTOM
            ? GCWTextField(
                hintText: i18n(context, 'common_alphabet'),
                controller: _alphabetController,
                onChanged: (text) {
                  setState(() {
                    _currentAlphabet = text;
                  });
                },
              )
            : Container(),
        _buildOutput()
      ],
    );
  }

  Widget _buildOutput() {
    String output = '';
    if ((_currentMode == GCWSwitchPosition.left ? _currentEncodeInput : _currentDecodeInput).isEmpty) {
      return const GCWDefaultOutput(child: '');
    }

    var _currentOutput = TrifidOutput('', '');
    if (_currentMode == GCWSwitchPosition.left) {
      _currentOutput =
          encryptTrifid(_currentEncodeInput, _currentBlockSize, mode: _currentTrifidMode, alphabet: _currentAlphabet);
    } else {
      _currentOutput =
          decryptTrifid(_currentDecodeInput, _currentBlockSize, mode: _currentTrifidMode, alphabet: _currentAlphabet);
    }

    if (_currentOutput.output.startsWith('trifid')) {
      output = i18n(context, _currentOutput.output);
    } else {
      output = _currentOutput.output;
    }
    return GCWMultipleOutput(
      children: [
        output,
        GCWOutput(
            title: i18n(context, 'trifid_usedgrid'),
            child: GCWOutputText(
              text: _currentOutput.grid,
              isMonotype: true,
            ))
      ],
    );
  }
}
