import 'package:gc_wizard/tools/coords/_common/logic/default_coord_getter.dart';
import 'package:gc_wizard/tools/coords/distance_and_bearing/logic/distance_and_bearing.dart';
import 'package:gc_wizard/utils/coordinate_utils.dart';
import 'package:latlong2/latlong.dart';

class CoordinateAveragingLogic {
  final List<AveragedLocation> _averagedLocations = [];
  final List<MeasuredLocation> _measuredValues = [];

  double _weightedLatSum = 0.0;
  double _weightedLonSum = 0.0;
  double _invertedAccuracySum = 0.0;
  double _distanceFromAverageCoordsSum = 0.0;

  List<AveragedLocation> get averagedLocations =>
      List.unmodifiable(_averagedLocations);

  List<MeasuredLocation> get measuredValues =>
      List.unmodifiable(_measuredValues);

  double get averageAccuracy =>
      _averagedLocations.isEmpty ? 0.0 : _averagedLocations.last.accuracy;

  bool get hasMeasurements => _averagedLocations.isNotEmpty;

  void clear() {
    _averagedLocations.clear();
    _measuredValues.clear();

    _weightedLatSum = 0.0;
    _weightedLonSum = 0.0;
    _invertedAccuracySum = 0.0;
    _distanceFromAverageCoordsSum = 0.0;
  }

  static double _normalizeLon(double lon) {
    if (lon > 180) return lon - 360;
    if (lon < -180) return lon + 360;
    return lon;
  }

  bool addMeasurement(LatLng coord, double? accuracy) {
    if (accuracy == null || !isValidLatLng(coord)) {
      return false;
    }

    if (coord.latitude == 0 && coord.longitude == 0) {
      return false;
    }

    _measuredValues.add(MeasuredLocation(coord, accuracy));

    final invertedAccuracy = 1 / (accuracy == 0 ? 1 : accuracy);

    _weightedLatSum += coord.latitude * invertedAccuracy;
    // relative to the first point, otherwise 179°E and 179°W would result in 0°
    final reference = _measuredValues.first.coord.longitude;
    _weightedLonSum += _normalizeLon(coord.longitude - reference) * invertedAccuracy;
    _invertedAccuracySum += invertedAccuracy;

    final averagedCoord = LatLng(
      _weightedLatSum / _invertedAccuracySum,
      _normalizeLon(reference + _weightedLonSum / _invertedAccuracySum),
    );

    var distance = distanceBearing(
      coord,
      averagedCoord,
      defaultEllipsoid,
    ).distance;

    if (distance == 0) {
      distance = accuracy == 0 ? 2 : accuracy;
    }

    _distanceFromAverageCoordsSum += distance;

    final newAverageAccuracy =
        _distanceFromAverageCoordsSum / (_averagedLocations.length + 1);

    _averagedLocations.add(
      AveragedLocation(averagedCoord, newAverageAccuracy),
    );

    return true;
  }
}

class AveragedLocation {
  final LatLng coord;
  final double accuracy;

  const AveragedLocation(this.coord, this.accuracy);
}

class MeasuredLocation {
  final LatLng coord;
  final double accuracy;

  const MeasuredLocation(this.coord, this.accuracy);
}
