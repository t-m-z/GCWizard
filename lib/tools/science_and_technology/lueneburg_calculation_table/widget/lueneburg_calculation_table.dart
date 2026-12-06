import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/gcw_painter_container.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/tools/science_and_technology/lueneburg_calculation_table/logic/lueneburg_calculation_table.dart';
import 'package:gc_wizard/tools/science_and_technology/lueneburg_calculation_table/widget/lueneburg_calculation_table_display.dart';

class LuenebuergCalculationTable extends StatefulWidget {
  const LuenebuergCalculationTable({super.key});

  @override
  _LuenebuergCalculationTableState createState() =>
      _LuenebuergCalculationTableState();
}

class _LuenebuergCalculationTableState extends State<LuenebuergCalculationTable> {
  var _currentStep = <String, bool>{};
  var _currentMode = GCWSwitchPosition.left;

  var _allSteps = <Map<String, bool>>[];
  var _currentStepIndex = 0;
  var _editable = true;

  var _negative = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: <Widget>[
      _buildCalculateTable()
    ]);
  }

  bool _hasCurrentStepTempState() {
    var temps = ['IL5', 'VL2', 'XL5', 'LL2', 'CL5', 'DL2', 'ML5', 'ML6', 'ML7', 'ML8', 'ML9'];
    return temps.any((element) => _currentStep.keys.contains(element));
  }

  void _reset() {
    _currentStep.clear();
    _allSteps = [_currentStep];
    _currentStepIndex = 0;
    _editable = true;
  }

  String _getStepCounterText() {
    if (_negative) {
      return i18n(context, 'lueneburg_calculation_table_error_negative');
    }

    if (_currentStepIndex == 0) {
      return i18n(context, 'common_start') + ' (${_allSteps.length - 1}' + i18n(context, 'common_steps') + ')';
    }

    return i18n(context, 'common_step') + ' $_currentStepIndex / ${_allSteps.length -1}';
  }

  Widget _buildCalculateTable() {

    onChanged(Map<String, bool> d) {
      setState(() {
        if (!_editable) {
          showSnackBar(i18n(context, 'lueneburg_calculation_table_error_tempstatus'), context);
          return;
        }

        _reset();

        for (var i in d.entries) {
          if (i.value) {
            _currentStep.putIfAbsent(i.key, () => true);
          }
        }
        _currentStepIndex = 0;

        var mode = (_currentMode == GCWSwitchPosition.left) ? LueneburgCalculationTableMode.ADD : LueneburgCalculationTableMode.SUBTRACT;

        if (mode == LueneburgCalculationTableMode.SUBTRACT) {
          var (left, right) = calculateLueneburgTableValues(_currentStep);
          if (left < right) {
            _negative = true;
            return;
          }
        }

        _negative = false;
        _allSteps = calculateLueneburgTableAllSteps(_currentStep, mode);
      });
    }

    var (left, right) = calculateLueneburgTableValues(_currentStep);
    var valueFontSize = defaultFontSize() * 1.5;

    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          leftValue: i18n(context, 'common_math_add'),
          rightValue: i18n(context, 'common_math_sub'),
          value: _currentMode,
          onChanged: (value) {
            setState(() {
              if (!_editable) {
                showSnackBar(i18n(context, 'lueneburg_calculation_table_error_tempstatus'), context);
                return;
              }
              _currentMode = value;
              onChanged(Map.from(_currentStep));
            });
          },
        ),
        GCWPainterContainer(
          child: LCTSegmentDisplay(
            enabled: _editable,
            segments: _currentStep,
            onChanged: onChanged,
          ),
        ),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: GCWText(
                text: '$left',
                style: gcwTextStyle().copyWith(fontSize: valueFontSize),
                align: Alignment.center,
              )
            ),
            Expanded(
              flex: 2,
              child: GCWText(
                align: Alignment.center,
                text: (_currentMode == GCWSwitchPosition.left) ? '+' : '-',
                style: gcwTextStyle().copyWith(fontSize: valueFontSize),
              )
            ),Expanded(
              flex: 3,
              child: GCWText(
                text: '$right',
                style: gcwTextStyle().copyWith(fontSize: valueFontSize),
                align: Alignment.center,
              )
            )
          ],
        ),
        Row(
          children: [
            GCWIconButton(
              icon: Icons.double_arrow,
              rotateDegrees: 180.0,
              onPressed: () {
                setState(() {
                  _currentStep = _allSteps.first;
                  _currentStepIndex = 0;
                  _editable = true;
                });
              },
            ),
            GCWIconButton(
              icon: Icons.arrow_forward_ios,
              rotateDegrees: 180,
              onPressed: () {
                setState(() {
                  if (_currentStepIndex > 0) {
                    _currentStepIndex--;
                  }
                  _currentStep = _allSteps[_currentStepIndex];
                  _editable = !_hasCurrentStepTempState();
                });
              },
            ),
            Expanded(
              child: GCWText(
                align: Alignment.center,
                text: _getStepCounterText()
              ),
            ),
            GCWIconButton(
              icon: Icons.arrow_forward_ios,
              onPressed: () {
                setState(() {
                  if (_currentStepIndex < _allSteps.length - 1) {
                    _currentStepIndex++;
                  }
                  _currentStep = _allSteps[_currentStepIndex];
                  _editable = !_hasCurrentStepTempState();
                });
              },
            ),
            GCWIconButton(
              icon: Icons.double_arrow,
              onPressed: () {
                setState(() {
                  _currentStep = _allSteps.last;
                  _currentStepIndex = _allSteps.length - 1;
                  _editable = !_hasCurrentStepTempState();
                });
              },
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child:
              GCWIconButton(icon: Icons.compare_arrows, onPressed: () {
                setState(() {
                  if (!_editable) {
                    showSnackBar(i18n(context, 'lueneburg_calculation_table_error_tempstatus'), context);
                    return;
                  }

                  var newData = switchLueneburgTableSides(_currentStep);
                  onChanged(newData);
                });
              })
            ),
            Container(width: DOUBLE_DEFAULT_MARGIN),
            Expanded(child:
              GCWIconButton(icon: Icons.refresh, onPressed: () {
                setState(() {
                  _reset();
                });
             })
            ),
          ],
        )
      ],
    );
  }
}
