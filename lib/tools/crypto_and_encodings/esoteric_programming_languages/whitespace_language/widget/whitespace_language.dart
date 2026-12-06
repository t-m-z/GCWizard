import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/dialogs/gcw_dialog.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_multiple_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/whitespace_language/logic/whitespace_language.dart';

class WhitespaceLanguage extends StatefulWidget {
  const WhitespaceLanguage({super.key});

  @override
  _WhitespaceLanguageState createState() => _WhitespaceLanguageState();
}

class _WhitespaceLanguageState extends State<WhitespaceLanguage> {
  WhitespaceResult? _currentOutput;

  late TextEditingController _interpretController;
  late TextEditingController _generateController;

  String _currentInterpretCode = '';
  String _currentGenerateText = '';
  String _currentInput = '';
  WhitespaceState? _continueState;
  var _isStarted = false;

  var _currentMode = GCWSwitchPosition.left;

  @override
  void initState() {
    super.initState();
    _interpretController = TextEditingController(text: _currentInterpretCode);
    _generateController = TextEditingController(text: _currentGenerateText);
  }

  @override
  void dispose() {
    _interpretController.dispose();
    _generateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          style: GCWSwitchstyle.button,
          leftValue: i18n(context, 'common_programming_mode_interpret'),
          rightValue: i18n(context, 'common_programming_mode_generate'),
          value: _currentMode,
          onChanged: (value) {
            setState(() {
              _currentMode = value;
            });
          },
        ),
        _currentMode == GCWSwitchPosition.left
            ? GCWTextField(
                title: i18n(context, 'common_program'),
                controller: _interpretController,
                onChanged: (text) {
                  setState(() {
                    _currentInterpretCode = text;
                  });
                },
              )
            : GCWTextField(
                title: i18n(context, 'common_inputtogenerate'),
                controller: _generateController,
                onChanged: (text) {
                  setState(() {
                    _currentGenerateText = text;
                  });
                },
              ),
        GCWIconButton(
          icon: Icons.play_arrow,
          onPressed: () {
            setState(() {
              _calcOutput(context);
            });
          },
        ),
        _buildOutput(context)
      ],
    );
  }

  Widget _buildOutput(BuildContext context) {
    if ((_currentMode == GCWSwitchPosition.left ? _currentInterpretCode : _currentGenerateText).isEmpty && (_currentOutput == null)) return const GCWDefaultOutput();

    if (_currentOutput == null) return const GCWDefaultOutput();

    return GCWMultipleOutput(
      children: [
        _currentOutput!.output +
            (_currentOutput!.error
                ? '\n' + (i18n(context, _currentOutput!.errorText, ifTranslationNotExists: _currentOutput!.errorText))
                : ''),
        GCWOutput(
          title: i18n(context, 'whitespace_language_readable_code'),
          child: GCWOutputText(
            text: _currentOutput!.code,
          ),
        ),
      ],
    );
  }

  void _calcOutput(BuildContext context) async {
    if ((_currentMode == GCWSwitchPosition.left ? _currentInterpretCode : _currentGenerateText).isEmpty || _isStarted) return;

    _isStarted = true;
    _currentOutput = null;

    if (_currentMode == GCWSwitchPosition.left) {
      var currentOutputFuture = interpreterWhitespace(_currentInterpretCode, '', continueState: _continueState);
      _continueState = null;

      currentOutputFuture.then((output) {
        if (output.finished) {
          _currentOutput = output;
          _isStarted = false;
          setState(() {});
        } else {
          _continueState = output.state;
          _currentInput = '';
          _showDialogBox(context, output.output);
        }
      });
    } else {
      var currentOutputFuture = generateWhitespace(_currentGenerateText);
      currentOutputFuture.then((output) {
        _currentOutput = output;
        _isStarted = false;
        setState(() {});
      });
    }
  }

  void _showDialogBox(BuildContext context, String text) {
    showGCWDialog(
        context,
        text,
        SizedBox(
          width: 300,
          height: 100,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GCWTextField(
                autofocus: true,
                filled: true,
                onChanged: (text) {
                  _currentInput = text;
                },
              ),
            ],
          ),
        ),
        [
          GCWDialogButton(
            text: i18n(context, 'common_ok'),
            onPressed: () {
              _isStarted = false;
              if (_continueState != null) _continueState!.inp = _currentInput + '\n';
              _calcOutput(context);
            },
          )
        ],
        cancelButton: false);
  }
}
