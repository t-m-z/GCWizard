import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/tools/coords/_common/widget/gcw_coords_formatselector.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_sign_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable_card.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_double_textfield.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format_constants.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format_definition.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinates.dart';
import 'package:gc_wizard/tools/coords/_common/logic/default_coord_getter.dart';
import 'package:gc_wizard/tools/coords/_common/logic/ellipsoid.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_geometries.dart';
import 'package:gc_wizard/utils/complex_return_types.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:prefs/prefs.dart';

part 'package:gc_wizard/application/settings/widget/ellipsoid_picker.dart';

class CoordinatesSettings extends StatefulWidget {
  const CoordinatesSettings({super.key});

  @override
  _CoordinatesSettingsState createState() => _CoordinatesSettingsState();
}

class _CoordinatesSettingsState extends State<CoordinatesSettings> {
  late CoordinateFormat _currentDefaultFormat;
  var _currentDefaultHemisphereLatitude = Prefs.getString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE);
  var _currentDefaultHemisphereLongitude = Prefs.getString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE);
  Ellipsoid _currentDefaultEllipsoid = defaultEllipsoid;
  var _currentMapPrecision = Prefs.getString(PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES);

  @override
  void initState() {
    super.initState();

    _currentDefaultFormat = defaultCoordinateFormat;
  }

  @override
  void dispose() {

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_defaultformat'),
          child: GCWCoordsFormatSelector(
            suppressTopSpace: true,
            suppressBottomSpace: true,
            format: _currentDefaultFormat,
            input: false,
            onChanged: (newValue) {
              setState(() {
                _currentDefaultFormat = newValue;

                var typePersistenceKey = persistenceKeyByCoordinateFormatKey(_currentDefaultFormat.type);
                Prefs.setString(PREFERENCE_COORD_DEFAULT_FORMAT, typePersistenceKey);

                if (_currentDefaultFormat.subtype == null) {
                  restoreSingleDefaultPreference(PREFERENCE_COORD_DEFAULT_FORMAT_SUBTYPE);
                } else {
                  var subtypePersistenceKey = persistenceKeyByCoordinateFormatKey(_currentDefaultFormat.subtype!);
                  Prefs.setString(PREFERENCE_COORD_DEFAULT_FORMAT_SUBTYPE, subtypePersistenceKey);
                }
              });
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_defaulthemispheres'),
          child: Column(
            spacing: 8,
            children: [
              GCWSignDropDown(
                  title: i18n(context, 'coords_common_latitude'),
                  suppressTopSpace: true,
                  suppressBottomSpace: true,
                  suppressTitleSpace: true,
                  itemList: [i18n(context, 'coords_common_north'), i18n(context, 'coords_common_south')],
                  value: _currentDefaultHemisphereLatitude == HemisphereLatitude.North.toString() ? 1 : -1,
                  onChanged: (value) {
                    setState(() {
                      _currentDefaultHemisphereLatitude =
                          value > 0 ? HemisphereLatitude.North.toString() : HemisphereLatitude.South.toString();
                      Prefs.setString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE, _currentDefaultHemisphereLatitude);
                    });
                  }),
              GCWSignDropDown(
                  title: i18n(context, 'coords_common_longitude'),
                  suppressTopSpace: true,
                  suppressBottomSpace: true,
                  suppressTitleSpace: true,
                  itemList: [i18n(context, 'coords_common_east'), i18n(context, 'coords_common_west')],
                  value: _currentDefaultHemisphereLongitude == HemisphereLongitude.East.toString() ? 1 : -1,
                  onChanged: (value) {
                    setState(() {
                      _currentDefaultHemisphereLongitude =
                          value > 0 ? HemisphereLongitude.East.toString() : HemisphereLongitude.West.toString();
                      Prefs.setString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE, _currentDefaultHemisphereLongitude);
                    });
                  }),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_precision'),
          child: GCWIntegerSpinner(
            suppressTitleSpace: true,
            title: CoordinateFormatKey.DMM.toString().split('.')[1],
            value: Prefs.getInt(PREFERENCE_COORD_PRECISION_DMM_COPY),
            min: 1,
            max: 20,
            onChanged: (int value) {
              setState(() {
                Prefs.setInt(PREFERENCE_COORD_PRECISION_DMM_COPY, value);
              });
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_map_precision'),
          child: GCWDropDown<String>(
            suppressTopSpace: true,
            suppressBottomSpace: true,
            value: _currentMapPrecision,
            items: [
              GCWDropDownMenuItem(
                value: MapPrecision.LOW.toString(),
                child: i18n(context, 'settings_coordinates_map_precision_low'),
              ),
              GCWDropDownMenuItem(
                value: MapPrecision.HIGH.toString(),
                child: i18n(context, 'settings_coordinates_map_precision_high'),
              ),
            ],
            onChanged: (String newValue) {
              setState(() {
                _currentMapPrecision = newValue;
                Prefs.setString(PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES, _currentMapPrecision.toString());
              });
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_defaultrotationellipsoid'),
          child: _EllipsoidPicker(
            onChanged: (ells) {
              _currentDefaultEllipsoid = ells;

              switch (_currentDefaultEllipsoid.type) {
                case EllipsoidType.STANDARD:
                  Prefs.setString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE, EllipsoidType.STANDARD.toString());
                  Prefs.setString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_NAME, ells.name);
                  break;
                case EllipsoidType.USER_DEFINED:
                  Prefs.setString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE, EllipsoidType.USER_DEFINED.toString());
                  Prefs.setDouble(PREFERENCE_COORD_DEFAULT_ELLIPSOID_A, ells.a);
                  Prefs.setDouble(PREFERENCE_COORD_DEFAULT_ELLIPSOID_INVF, ells.invf);
                  break;
              }
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_mock_location_altitude'),
          child: GCWIntegerSpinner(
            value: Prefs.getInt(PREFERENCE_COORD_MOCK_LOCATION_ALTITUDE),
            min: 0,
            max: 5000,
            onChanged: (int value) {
              setState(() {
                Prefs.setInt(PREFERENCE_COORD_MOCK_LOCATION_ALTITUDE, value);
              });
            },
          ),
        ),
      ],
    );
  }
}
