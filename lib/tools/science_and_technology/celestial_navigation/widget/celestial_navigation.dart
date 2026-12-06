// https://zephir-yacht.com/astronnomische-navigation-2/die-methode-von-marcq-saint-hilaire
// https://en.wikipedia.org/wiki/Celestial_navigation
// https://de.wikipedia.org/wiki/Astronomische_Navigation
// https://www.cambridge.org/core/journals/journal-of-navigation/article/abs/admiral-marcq-de-blond-de-st-hilaire/52F8565441E3535BF3E8968B369E7751


import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_datetime_picker.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_double_textfield.dart';
import 'package:gc_wizard/tools/coords/_common/logic/default_coord_getter.dart';
import 'package:gc_wizard/tools/coords/_common/widget/gcw_coords.dart';
import 'package:gc_wizard/tools/science_and_technology/celestial_navigation/logic/celestial_navigation.dart';
import 'package:gc_wizard/utils/complex_return_types.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:latlong2/latlong.dart';

class CelestialNavigation extends StatefulWidget {
  const CelestialNavigation({super.key});

  @override
  _CelestialNavigationState createState() => _CelestialNavigationState();
}

class _CelestialNavigationState extends State<CelestialNavigation> {
  var _currentDateTime = DateTimeUTCwithTZ.nowTimestamp();
  var _currentInputCoords = defaultBaseCoordinate;
  var _currentPlanet = Planet.venus;

  late TextEditingController _heightController;
  late TextEditingController _sextantAngleController;

  DoubleText _currentHeightInput = defaultDoubleText;
  DoubleText _currentSextantAngleInput = defaultDoubleText;

  @override
  void initState() {
    super.initState();
    _heightController = TextEditingController(text: _currentHeightInput.text);
    _sextantAngleController = TextEditingController(text: _currentSextantAngleInput.text);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _sextantAngleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWCoords(
          title: i18n(context, 'celestial_navigation_assumed_position'),
          coordsFormat: _currentInputCoords.format,
          onChanged: (ret) {
            setState(() {
              if (ret != null) {
                _currentInputCoords = ret;
              }
            });
          },
        ),
        GCWTextDivider(
          text: i18n(context, 'astronomy_postion_datetime'),
        ),
        GCWDateTimePicker(
          config: const {DateTimePickerConfig.DATE, DateTimePickerConfig.TIME,},
          onChanged: (datetime) {
            setState(() {
              _currentDateTime = datetime;
            });
          },
        ),
        Column(
          children: [
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(right: DEFAULT_MARGIN),
                    child: GCWText(
                      text: i18n(context, 'celestial_navigation_planet'),
                    ),
                  ),
                ),
                Expanded(child: Container(
                  padding: const EdgeInsets.only(left: DEFAULT_MARGIN, right: DEFAULT_MARGIN),
                  child: GCWDropDown<Planet>(
                    value: _currentPlanet,
                    items: planets.entries.map((entry) {
                      return GCWDropDownMenuItem(
                        value: entry.key,
                        child: i18n(context, entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _currentPlanet = value;
                      });
                    },
                  ),
                ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(right: DEFAULT_MARGIN),
                    child: GCWText(
                      text: i18n(context, 'celestial_navigation_height'),
                    ),
                  ),
                ),
                Expanded(child: Container(
                  padding: const EdgeInsets.only(left: DEFAULT_MARGIN, right: DEFAULT_MARGIN),
                  child: GCWDoubleTextField(
                      controller: _heightController,
                      onChanged: (value) {
                        setState(() {
                          _currentHeightInput = value;
                        });
                      }
                  ),
                ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(right: DEFAULT_MARGIN),
                    child: GCWText(
                      text: i18n(context, 'celestial_navigation_sextantangle'),
                    ),
                  ),
                ),
                Expanded(child: Container(
                  padding: const EdgeInsets.only(left: DEFAULT_MARGIN, right: DEFAULT_MARGIN),
                  child: GCWDoubleTextField(
                      controller: _sextantAngleController,
                      onChanged: (value) {
                        setState(() {
                          _currentSextantAngleInput = value;
                        });
                      }
                  ),
                ),
                ),
              ],
            ),
          ],
        ),
        _buildOutput()
      ],
    );
  }

  Widget _buildOutput() {
    HeightDifferenceResult output = calculateHeightDifference(
        utc: _currentDateTime.dateTimeUtc,
        planet: _currentPlanet,
        assumedPosition: LatLng(_currentInputCoords.latitude, _currentInputCoords.longitude),
        sextantAltitude: _currentSextantAngleInput.value,
        eyeHeight: _currentHeightInput.value);

    Widget geographicalPosition = GCWColumnedMultilineOutput(
        data: [
          [i18n(context, 'celestial_navigation_result_rightascension'), output.geographicalPosition.rightAscension],
          [i18n(context, 'celestial_navigation_result_declination'), output.geographicalPosition.declination],
          [i18n(context, 'celestial_navigation_result_greenwich_hour_angle'), output.geographicalPosition.gha],
          [i18n(context, 'celestial_navigation_result_distance'), output.geographicalPosition.distance],
          [i18n(context, 'celestial_navigation_result_horizontal_parallax'), output.geographicalPosition.horizontalParallax],
        ]
    );
    Widget heightDifferenceResult = GCWColumnedMultilineOutput(
        data: [
          [i18n(context, 'celestial_navigation_result_dip'), output.dip],
          [i18n(context, 'celestial_navigation_result_refraction'), output.refraction],
          [i18n(context, 'celestial_navigation_result_parallax'), output.parallax],
          [i18n(context, 'celestial_navigation_result_observed_altitude'), output.observedAltitude],
          [i18n(context, 'celestial_navigation_result_computed_altitude'), output.computedAltitude],
          [i18n(context, 'celestial_navigation_result_local_hour_angle'), output.localHourAngle],
          [i18n(context, 'celestial_navigation_result_azimuth'), output.azimuth],
          [i18n(context, 'celestial_navigation_result_intercept'), output.intercept],
          [i18n(context, 'celestial_navigation_result_interceptpoint'), output.interceptPoint.toString()],
          [i18n(context, 'celestial_navigation_result_loppoint1'), output.lopPoint1.toString()],
          [i18n(context, 'celestial_navigation_result_loppoint2'), output.lopPoint2.toString()],
        ]
    );

    return GCWDefaultOutput(
      child: Column(
        children: [
          GCWTextDivider(text: i18n(context, 'celestial_navigation_result_geographical_position')),
          geographicalPosition,
          GCWTextDivider(text: i18n(context, 'celestial_navigation_result_height_difference')),
          heightDifferenceResult,
        ],
      ),
    );
  }
}
