import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_multiple_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/fleissner/logic/fleissner.dart';

class Fleissner extends StatefulWidget {
  const Fleissner({super.key});

  @override
  _FleissnerState createState() => _FleissnerState();
}

class _FleissnerState extends State<Fleissner> {
  late TextEditingController _encryptController;
  late TextEditingController _decryptController;
  late TextEditingController _grilleController;

  String _currentEncryptInput = '';
  String _currentDecryptInput = '';
  String _currentGrille = '';

  var _currentMode = GCWSwitchPosition.right;
  var _currentGrilleMode = GCWSwitchPosition.left;
  var _currentDirection = GCWSwitchPosition.left;
  var _currentIgnoreSpaces = true;

  FleissnerOutput? _currentOutput;

  @override
  void initState() {
    super.initState();
    _encryptController = TextEditingController(text: _currentEncryptInput);
    _decryptController = TextEditingController(text: _currentDecryptInput);
    _grilleController = TextEditingController(text: _currentGrille);
  }

  @override
  void dispose() {
    _encryptController.dispose();
    _decryptController.dispose();
    _grilleController.dispose();
    super.dispose();
  }

  bool get _isEncrypt => _currentMode == GCWSwitchPosition.left;

  bool get _isRandomGrille => _isEncrypt && _currentGrilleMode == GCWSwitchPosition.left;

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
              _currentOutput = null;
            });
          },
        ),
        _isEncrypt
            ? GCWTextField(
                title: i18n(context, 'common_plaintext'),
                controller: _encryptController,
                onChanged: (text) {
                  setState(() {
                    _currentEncryptInput = text;
                    _currentOutput = null;
                  });
                },
              )
            : GCWTextField(
                title: i18n(context, 'common_chiffretext'),
                controller: _decryptController,
                onChanged: (text) {
                  setState(() {
                    _currentDecryptInput = text;
                    _currentOutput = null;
                  });
                },
              ),
        if (_isEncrypt)
          GCWTwoOptionsSwitch(
            style: GCWSwitchstyle.button,
            title: i18n(context, 'fleissner_grille'),
            leftValue: i18n(context, 'fleissner_grille_random'),
            rightValue: i18n(context, 'common_custom'),
            value: _currentGrilleMode,
            onChanged: (value) {
              setState(() {
                _currentGrilleMode = value;
                _currentOutput = null;
              });
            },
          ),
        if (!_isRandomGrille)
          GCWTextField(
            title: i18n(context, 'fleissner_grille'),
            hintText: i18n(context, 'fleissner_grille_hint'),
            controller: _grilleController,
            style: gcwMonotypeTextStyle(),
            onChanged: (text) {
              setState(() {
                _currentGrille = text;
                _currentOutput = null;
              });
            },
          ),
        GCWTwoOptionsSwitch(
          title: i18n(context, 'fleissner_direction'),
          leftValue: i18n(context, 'fleissner_direction_clockwise'),
          rightValue: i18n(context, 'fleissner_direction_counterclockwise'),
          value: _currentDirection,
          onChanged: (value) {
            setState(() {
              _currentDirection = value;
              _currentOutput = null;
            });
          },
        ),
        GCWOnOffSwitch(
          title: i18n(context, 'common_ignore_spaces'),
          value: _currentIgnoreSpaces,
          onChanged: (value) {
            setState(() {
              _currentIgnoreSpaces = value;
              _currentOutput = null;
            });
          },
        ),
        GCWButton(
          text: i18n(context, 'common_start'),
          onPressed: _calculateOutput,
        ),
        _buildOutput(context)
      ],
    );
  }

  void _calculateOutput() {
    var grille = _isRandomGrille
        ? createRandomFleissnerGrille(
            fleissnerGrilleSizeForText(_currentEncryptInput, ignoreSpaces: _currentIgnoreSpaces))
        : _currentGrille;

    var clockwise = _currentDirection == GCWSwitchPosition.left;

    var errorCode = validateFleissnerGrille(grille);
    FleissnerOutput? output;
    if (errorCode == FleissnerErrorCode.OK) {
      output = _isEncrypt
          ? encryptFleissner(_currentEncryptInput, grille,
              clockwise: clockwise, ignoreSpaces: _currentIgnoreSpaces)
          : decryptFleissner(_currentDecryptInput, grille,
              clockwise: clockwise, ignoreSpaces: _currentIgnoreSpaces);
      errorCode = output.errorCode;
    }

    if (errorCode != FleissnerErrorCode.OK) {
      showSnackBar(i18n(context, _errorMessageKey(errorCode)), context);
      output = null;
    }

    setState(() {
      _currentOutput = output;
    });
  }

  String _errorMessageKey(FleissnerErrorCode errorCode) {
    switch (errorCode) {
      case FleissnerErrorCode.GRILLE_EMPTY:
        return 'fleissner_error_grille_empty';
      case FleissnerErrorCode.GRILLE_NOT_SQUARE:
        return 'fleissner_error_grille_notsquare';
      case FleissnerErrorCode.GRILLE_ODD_SIZE:
        return 'fleissner_error_grille_oddsize';
      case FleissnerErrorCode.GRILLE_OVERLAPPING_HOLES:
        return 'fleissner_error_grille_overlappingholes';
      case FleissnerErrorCode.GRILLE_MISSING_HOLES:
        return 'fleissner_error_grille_missingholes';
      case FleissnerErrorCode.CIPHERTEXT_LENGTH:
        return 'fleissner_error_ciphertext_length';
      case FleissnerErrorCode.OK:
        return '';
    }
  }

  Widget _buildOutput(BuildContext context) {
    var output = _currentOutput;
    if (output == null || output.output.isEmpty) return const GCWDefaultOutput();

    return GCWMultipleOutput(
      children: [
        output.output,
        GCWOutput(
          title: i18n(context, 'fleissner_usedgrille'),
          child: GCWOutputText(
            text: output.grille,
            isMonotype: true,
          ),
        ),
        GCWOutput(
          title: i18n(context, 'fleissner_grid'),
          child: GCWOutputText(
            text: output.grid,
            isMonotype: true,
          ),
        ),
      ],
    );
  }
}
