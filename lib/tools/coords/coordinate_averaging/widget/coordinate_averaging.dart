import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/permissions/user_location.dart';
import 'package:gc_wizard/application/theme/fixed_colors.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/tools/coords/_common/logic/default_coord_getter.dart';
import 'package:gc_wizard/tools/coords/_common/widget/coordinate_text_formatter.dart';
import 'package:gc_wizard/tools/coords/coordinate_averaging/logic/coordinate_averaging.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_geometries.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/gcw_mapview.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/logic/default_units_getter.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/logic/length.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';

class CoordinateAveraging extends StatefulWidget {
  const CoordinateAveraging({super.key});

  @override
  State<CoordinateAveraging> createState() => _CoordinateAveragingState();
}

class _CoordinateAveragingState extends State<CoordinateAveraging> {
  final CoordinateAveragingLogic _logic = CoordinateAveragingLogic();

  final Location _currentLocation = Location();

  StreamSubscription<LocationData>? _locationSubscription;

  bool? _currentLocationPermissionGranted;
  bool _isMeasuring = false;

  final Length _defaultLengthUnit = defaultLengthUnit;

  @override
  void dispose() {
    _cancelLocationSubscription();
    super.dispose();
  }

  void _cancelLocationSubscription() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _isMeasuring = false;
  }

  String _formatLength(double value) {
    return '${NumberFormat('0.00').format(_defaultLengthUnit.fromMeter(value))} '
        '${_defaultLengthUnit.symbol}';
  }

  Future<void> _startStopMeasurement() async {
    if (_currentLocationPermissionGranted == null) {
      final permissionGranted = await checkLocationPermission(_currentLocation);

      if (!mounted) return;

      _currentLocationPermissionGranted = permissionGranted;
    }

    _toggleLocationListening();
  }

  void _toggleLocationListening() {
    if (_currentLocationPermissionGranted == false) {
      showSnackBar(
        i18n(context, 'coords_common_location_permissiondenied'),
        context,
      );
      return;
    }

    if (_locationSubscription == null) {
      _locationSubscription = _currentLocation.onLocationChanged
          .listen(
        _onLocationChanged,
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _cancelLocationSubscription();
          });
        },
      );

      _locationSubscription!.pause();
    }

    setState(() {
      if (_locationSubscription!.isPaused) {
        _logic.clear();
        _isMeasuring = true;
        _locationSubscription!.resume();
      } else {
        _cancelLocationSubscription();
      }
    });
  }

  void _onLocationChanged(LocationData location) {
    if (!mounted) return;

    final coord = LatLng(
      location.latitude,
      location.longitude,
    );

    setState(() {
      _logic.addMeasurement(coord, location.accuracy);
    });
  }

  void _openMap() {
    final mapPoints = _logic.measuredValues.map((measured) {
      return GCWMapPoint(
        point: measured.coord,
        color: COLOR_MAP_POINT,
        isEditable: false,
        isVisible: true,
        markerText: i18n(context, 'coords_averaging_measurepoint'),
        circle: GCWMapCircle(
          centerPoint: measured.coord,
          radius: measured.accuracy,
          color: COLOR_MAP_POINT,
        ),
      );
    }).toList();

    final averaged = _logic.averagedLocations.last;

    mapPoints.add(
      GCWMapPoint(
        point: averaged.coord,
        color: COLOR_MAP_CALCULATEDPOINT,
        isEditable: false,
        isVisible: true,
        markerText: i18n(context, 'coords_averaging_averaged'),
        circle: GCWMapCircle(
          centerPoint: averaged.coord,
          radius: averaged.accuracy,
          color: COLOR_MAP_CALCULATEDPOINT,
        ),
      ),
    );

    openInMap(context, mapPoints);
  }

  @override
  Widget build(BuildContext context) {
    final averagedLocations = _logic.averagedLocations;

    return Column(
      children: <Widget>[
        GCWButton(
          text: _isMeasuring
              ? i18n(context, 'coords_averaging_stop')
              : i18n(context, 'coords_averaging_start'),
          onPressed: _startStopMeasurement,
        ),
        GCWDefaultOutput(
          trailing: _logic.hasMeasurements
              ? GCWIconButton(
            icon: Icons.my_location,
            size: IconButtonSize.SMALL,
            onPressed: _openMap,
          )
              : Container(),
          child: GCWColumnedMultilineOutput(
            data: [
              <Object?>[
                null,
                i18n(
                  context,
                  'coords_averaging_averagedcoordinate',
                  parameters: [averagedLocations.length],
                ),
                i18n(context, 'coords_averaging_calculatedaccuracy'),
              ],
              ...averagedLocations.asMap().entries.map((entry) {
                final index = entry.key;
                final location = entry.value;

                final coord = formatCoordOutput(
                  location.coord,
                  defaultCoordinateFormat,
                  defaultEllipsoid,
                );

                final accuracy = _formatLength(location.accuracy);

                return [index + 1, coord, accuracy];
              }).toList().reversed,
            ],
            flexValues: const [1, 6, 4],
            copyColumn: 1,
            hasHeader: true,
          ),
        ),
      ],
    );
  }
}
