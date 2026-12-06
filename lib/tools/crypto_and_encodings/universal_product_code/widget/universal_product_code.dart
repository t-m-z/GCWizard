import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/universal_product_code/logic/universal_product_code.dart';
import 'package:gc_wizard/tools/images_and_files/binary2image/widget/binary2image.dart';

class UniversalProductCode extends StatefulWidget {
  const UniversalProductCode({super.key});

  @override
  _UniversalProductCodeState createState() => _UniversalProductCodeState();
}

class _UniversalProductCodeState extends State<UniversalProductCode> {
  String _currentEncodeInput = '';
  String _currentDecodeInput = '';
  late TextEditingController _encodeController;
  late TextEditingController _decodeController;

  GCWSwitchPosition _currentMode = GCWSwitchPosition.right;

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
        _buildOutput()
      ],
    );
  }

  Widget _buildOutput() {
    if (_currentMode == GCWSwitchPosition.right) {
      var out = '';
      try {
        out = decodeUPC_A(_currentDecodeInput);
      } catch (e) {
        out = i18n(context, 'universalproductcode_error_invalid');
      }

      return GCWDefaultOutput(child: out);
    } else {
      var out = encodeUPC_A(_currentEncodeInput);

      var data = <List<Object?>>[];
      if (out.pureNumbers.isNotEmpty) {
        data.add([i18n(context, 'universalproductcode_pure'), out.pureNumbers]);
      }
      if (out.correctEncoding.isNotEmpty) {
        data.add([i18n(context, 'universalproductcode_correct'), out.correctEncoding]);
      }
      if (out.barcodeBinaryCorrectEncoding.isNotEmpty) {
        data.add([
          Column(
            children: [
              GCWText(text: i18n(context, 'universalproductcode_correct_bin')),
              Row(
                children: [
                  Container(width: 2 * DOUBLE_DEFAULT_MARGIN),
                  Expanded(
                      child: GCWButton(
                          text: i18n(context, 'universalproductcode_openinbarcodetool'),
                          onPressed: () {
                            openInBinary2Image(context, out.barcodeBinaryCorrectEncoding);
                          })),
                  Container(width: 2 * DOUBLE_DEFAULT_MARGIN),
                ],
              )
            ],
          ),
          out.barcodeBinaryCorrectEncoding
        ]);
      }

      return GCWDefaultOutput(
          child: Column(
        children: [
          GCWColumnedMultilineOutput(data: data),
        ],
      ));
    }
  }
}
