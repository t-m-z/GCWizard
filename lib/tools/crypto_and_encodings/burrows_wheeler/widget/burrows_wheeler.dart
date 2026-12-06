import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_multiple_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/text_input_formatters/wrapper_for_masktextinputformatter.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/burrows_wheeler/logic/burrows_wheeler.dart';

class BurrowsWheeler extends StatefulWidget {
  const BurrowsWheeler({super.key});

  @override
  _BurrowsWheelerState createState() => _BurrowsWheelerState();
}

class _BurrowsWheelerState extends State<BurrowsWheeler> {
  late TextEditingController plainController;
  late TextEditingController cipherController;
  late TextEditingController indexCharacterController;

  var _currentMode = GCWSwitchPosition.right;
  var currentIndexType = GCWSwitchPosition.left;

  String currentInputPlain = '';
  String currentInputCipher = '';
  String currentIndexSymbol = '#';
  int currentIndexPosition = 1;
  int currentInputLen = 0;

  final _maskInputFormatter = GCWMaskTextInputFormatter(mask: '#', filter: {"#": RegExp(r'.')});

  @override
  void initState() {
    super.initState();
    plainController = TextEditingController(text: currentInputPlain);
    cipherController = TextEditingController(text: currentInputCipher);
    indexCharacterController = TextEditingController(text: currentIndexSymbol);
  }

  @override
  void dispose() {
    plainController.dispose();
    cipherController.dispose();
    indexCharacterController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: <Widget>[
      GCWTwoOptionsSwitch(
        value: _currentMode,
        style: GCWSwitchstyle.button,
        onChanged: (value) {
          setState(() {
            _currentMode = value;
          });
        },
      ),
      _currentMode == GCWSwitchPosition.left // encrypt
          ? GCWTextField(
              title: i18n(context, 'common_plaintext'),
              controller: plainController,
              hintText: i18n(context, 'burrowswheeler_inputplain'),
              onChanged: (text) {
                setState(() {
                  currentInputPlain = text;
                  if (currentInputPlain.isEmpty) {
                    currentInputLen = 0;
                  } else {
                    currentInputLen = currentInputPlain.length;
                  }
                });
              },
            )
          : GCWTextField(
              title: i18n(context, 'common_chiffretext'),
              controller: cipherController,
              hintText: i18n(context, 'burrowswheeler_inputcipher'),
              onChanged: (text) {
                setState(() {
                  currentInputCipher = text;
                  if (currentInputCipher.isEmpty) {
                    currentInputLen = 0;
                  } else {
                    currentInputLen = currentInputCipher.length;
                  }
                });
              },
            ),
      GCWTextDivider(
        text: i18n(context, 'burrowswheeler_index'),
      ),
      GCWTwoOptionsSwitch(
        title: i18n(context, 'burrowswheeler_index_type'),
        leftValue: _currentMode == GCWSwitchPosition.left
            ? i18n(context, 'burrowswheeler_index_type_number_automated')
            : i18n(context, 'burrowswheeler_index_type_number'),
        rightValue: i18n(context, 'burrowswheeler_index_type_symbol'),
        value: currentIndexType,
        onChanged: (value) {
          setState(() {
            currentIndexType = value;
          });
        },
      ),
      currentIndexType == GCWSwitchPosition.right
          ? GCWTextField(
              controller: indexCharacterController,
              inputFormatters: [_maskInputFormatter],
              hintText: i18n(context, 'burrowswheeler_index_symbol'),
              onChanged: (text) {
                setState(() {
                  currentIndexSymbol = text;
                });
              })
          : _currentMode == GCWSwitchPosition.right
              ? GCWIntegerSpinner(
                  min: 1,
                  max: currentInputLen,
                  value: currentIndexPosition,
                  onChanged: (value) {
                    setState(() {
                      currentIndexPosition = value;
                    });
                  },
                )
              : Container(),
      _buildOutput()
    ]);
  }

  Widget _buildOutput() {
    BWTOutput currentOutput;

    if (_currentMode == GCWSwitchPosition.left) {
      // encrypt
      if (currentIndexType == GCWSwitchPosition.right) {
        // encoded index - symbol
        if (currentIndexSymbol.isEmpty) {
          currentOutput = BWTOutput(i18n(context, 'burrowswheeler_error_no_index'), '');
        } else if (currentInputPlain.contains(currentIndexSymbol)) {
          currentOutput = BWTOutput(i18n(context, 'burrowswheeler_error_char_index'), '');
        } else {
          currentOutput = encryptBurrowsWheeler(currentInputPlain, currentIndexSymbol);
        }
      } else {
        currentOutput = encryptBurrowsWheeler(currentInputPlain, '0');
      }
    } else {
      // decrypt
      if (currentIndexType == GCWSwitchPosition.right) {
        // encoded index - symbol
        if (currentIndexSymbol.isEmpty) {
          currentOutput = BWTOutput(i18n(context, 'burrowswheeler_error_no_index'), '');
        } else {
          currentOutput = decryptBurrowsWheeler(currentInputCipher, currentIndexSymbol);
        }
      } else {
        currentOutput = decryptBurrowsWheeler(currentInputCipher, currentIndexPosition.toString());
      }
    }

    if (currentOutput.text.isEmpty) return const GCWDefaultOutput();

    if (_currentMode == GCWSwitchPosition.left && currentIndexType == GCWSwitchPosition.left) {
      return GCWMultipleOutput(
        children: [
          currentOutput.text,
          GCWOutput(
              title: i18n(context, 'burrowswheeler_index'),
              child: GCWOutputText(
                text: currentOutput.index,
              )),
        ],
      );
    }

    return GCWDefaultOutput(
      child: currentOutput.text,
    );
  }
}
