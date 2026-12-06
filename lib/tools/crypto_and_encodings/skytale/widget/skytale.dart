import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/skytale/logic/skytale.dart';

class Skytale extends StatefulWidget {
  const Skytale({super.key});

  @override
  _SkytaleState createState() => _SkytaleState();
}

class _SkytaleState extends State<Skytale> {
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;
  late TextEditingController _columnController;

  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  int _currentPerimeter = 2;
  int _currentCountColumns = 1;
  int _currentStripWidth = 1;
  int _currentCountColumnsMin = 1;

  bool _fromColumnSpinner = false;

  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;

  @override
  void initState() {
    super.initState();
    _encodeController = TextEditingController(text: _currentEncodeInput);
    _decodeController = TextEditingController(text: _currentDecodeInput);
    _columnController = TextEditingController(text: _currentCountColumns.toString());
  }

  @override
  void dispose() {
    _encodeController.dispose();
    _decodeController.dispose();
    _columnController.dispose();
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
        GCWIntegerSpinner(
          title: i18n(context, "skytale_perimeter"),
          min: 1,
          overflow: SpinnerOverflowType.SUPPRESS_OVERFLOW,
          value: _currentPerimeter,
          onChanged: (value) {
            setState(() {
              _currentPerimeter = (value == 0) ? 1 : value;
            });
          },
        ),
        GCWIntegerSpinner(
          title: i18n(context, "skytale_countcolumns"),
          controller: _columnController,
          min: _currentCountColumnsMin,
          overflow: SpinnerOverflowType.SUPPRESS_OVERFLOW,
          value: _currentCountColumns,
          onChanged: (value) {
            setState(() {
              _fromColumnSpinner = true;
              _currentCountColumns = value;
            });
          },
        ),
        GCWIntegerSpinner(
          title: i18n(context, "skytale_stripwidth"),
          min: 1,
          overflow: SpinnerOverflowType.SUPPRESS_OVERFLOW,
          value: _currentStripWidth,
          onChanged: (value) {
            setState(() {
              _currentStripWidth = (value == 0) ? 1 : value;
            });
          },
        ),
        _buildOutput(context)
      ],
    );
  }

  Widget _buildOutput(BuildContext context) {
    var _output = '';

    _currentCountColumnsMin = (((_currentMode == GCWSwitchPosition.left ? _currentEncodeInput : _currentDecodeInput).length / _currentStripWidth).ceil() / _currentPerimeter).ceil();
    _currentCountColumns =
        _fromColumnSpinner ? max(_currentCountColumns, _currentCountColumnsMin) : _currentCountColumnsMin;
    _fromColumnSpinner = false;
    _columnController.text = _currentCountColumns.toString();

    if (_currentMode == GCWSwitchPosition.left) {
      _output = encryptSkytale(_currentEncodeInput,
          countRows: _currentPerimeter, countColumns: _currentCountColumns, countLettersPerCell: _currentStripWidth);
    } else {
      _output = decryptSkytale(_currentDecodeInput,
          countRows: _currentPerimeter, countColumns: _currentCountColumns, countLettersPerCell: _currentStripWidth);
    }

    return GCWDefaultOutput(child: _output);
  }
}
