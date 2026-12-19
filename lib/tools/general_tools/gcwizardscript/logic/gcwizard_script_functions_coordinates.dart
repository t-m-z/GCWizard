part of 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';

Map<String, int> _GCWIZARDSCRIPT_MAPS_CONST = {
  'FINAL': 0,
  'PARKING': 2,
  'PUZZLE': 3,
  'STAGE': 4,
  'TRAILHEAD': 5,
  'REFERENCE': 6,
  'LAB': 7,
  'EARTH': 11,
  'EVENT': 12,
  'GIGA': 15,
  'LETTERBOX': 18,
  'MAZE': 19,
  'MEGA': 20,
  'MULTI': 21,
  'MYSTERY': 22,
  'TRADITIONAL': 24,
  'VIRTUAL': 26,
  'WEBCAM': 27,
  'WHERIGO': 28,
};

String _wgs84(Object x, Object y) {
  if (_isNotANumber(x) || _isNotANumber(y)) {
    _handleError(_INVALIDTYPECAST);
    return '';
  }
  if (_invalidLatLon(x, y)) return '';
  var coord = LatLng(_toDouble(x), _toDouble(y));
  DMMCoordinate result = DMMCoordinate.fromLatLon(coord);

  return result.toString();
}

bool _invalidLatLon(Object lat, Object lon) {
  if ((lat as num).abs() > 90) {
    _handleError(_INVALIDLATITUDE);
    return true;
  }
  if ((lon as num).abs() > 180) {
    _handleError(_INVALIDLONGITUDE);
    return true;
  }
  return false;
}

double _getLon() {
  return _state.GCWizardScript_LON;
}

double _getLat() {
  return _state.GCWizardScript_LAT;
}

void _setLon(Object x) {
  if (_isNotANumber(x)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if ((x as num).abs() > 180) {
    _handleError(_INVALIDLONGITUDE);
    _state.GCWizardScript_LON = 0;
  } else {
    _state.GCWizardScript_LON = x.toDouble();
  }
}

void _setLat(Object x) {
  if (_isNotANumber(x)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if ((x as num).abs() > 90) {
    _handleError(_INVALIDLATITUDE);
    _state.GCWizardScript_LAT = 0;
  } else {
    _state.GCWizardScript_LAT = x.toDouble();
  }
}

_GCWList _convertTo(Object target) {
  _GCWList targetData = _GCWList();

  if (_isNotAInt(target)) {
    _handleError(_INVALIDTYPECAST);
    return targetData;
  }

  LatLng coord = LatLng(_getLat(), _getLon());

  if (_GCW_SCRIPT_COORD_CONVERTER[target as int] == null) {
    _handleError(_INVALIDCOORDINATEFORMAT);
    return targetData;
  }

  switch (target) {
    case _COORD_DMM: //= 1;
      // DMM = Degree Minute.Minute
      // [0] => Coordinate as String
      // [1] => Latitude
      // [2] => N/S
      // [3] => degree as integer
      // [4] => minute as double
      // [5] => Longitude
      // [6] => E/W
      // [7] => degree as integer
      // [8] => minute as double

      DMMCoordinate result = DMMCoordinate.fromLatLon(coord);
      String latText =
          _dmmText(_latSign(result.dmmLatitude.sign), result.dmmLatitude.degrees, result.dmmLatitude.minutes);
      String lonText =
          _dmmText(_lonSign(result.dmmLongitude.sign), result.dmmLongitude.degrees, result.dmmLongitude.minutes);

      _listAdd(targetData, latText + ' ' + lonText);
      _listAdd(targetData, latText);
      _listAdd(targetData, _latSign(result.dmmLatitude.sign));
      _listAdd(targetData, result.dmmLatitude.degrees);
      _listAdd(targetData, result.dmmLatitude.minutes);
      _listAdd(targetData, lonText);
      _listAdd(targetData, _lonSign(result.dmmLongitude.sign));
      _listAdd(targetData, result.dmmLongitude.degrees);
      _listAdd(targetData, result.dmmLongitude.minutes);
      break;

    case _COORD_DMS: //= 2;
      // DMM = Degree Minute Seconds
      // [0] => Coordinate as String
      // [1] => Latitude
      // [2] => N/S
      // [3] => degree as integer
      // [4] => minute as integer
      // [5] => seconds as double
      // [6] => Longitude
      // [7] => E/W
      // [8] => degree as integer
      // [9] => minute as integer
      // [10] => seconds as double
      DMSCoordinate result = DMSCoordinate.fromLatLon(coord);
      String latText = _dmsText(_latSign(result.dmsLatitude.sign), result.dmsLatitude.degrees,
          result.dmsLatitude.minutes, result.dmsLatitude.seconds);
      String lonText = _dmsText(_lonSign(result.dmsLongitude.sign), result.dmsLongitude.degrees,
          result.dmsLongitude.minutes, result.dmsLongitude.seconds);

      _listAdd(targetData, latText + ' ' + lonText);
      _listAdd(targetData, latText);
      _listAdd(targetData, _latSign(result.dmsLatitude.sign));
      _listAdd(targetData, result.dmsLatitude.degrees);
      _listAdd(targetData, result.dmsLatitude.minutes);
      _listAdd(targetData, result.dmsLatitude.seconds);
      _listAdd(targetData, lonText);
      _listAdd(targetData, _lonSign(result.dmsLongitude.sign));
      _listAdd(targetData, result.dmsLongitude.degrees);
      _listAdd(targetData, result.dmsLongitude.minutes);
      _listAdd(targetData, result.dmsLongitude.seconds);
      break;

    case _COORD_UTM: //= 3;
      UTMREFCoordinate result = UTMREFCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(
          targetData,
          result.zone.lonZoneRegular.toString() +
              result.zone.latZone +
              ' ' +
              result.easting.toString() +
              ' ' +
              result.northing.toString());
      _listAdd(targetData, result.zone.lonZoneRegular);
      _listAdd(targetData, result.zone.latZone);
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_MGRS: //= 4;
      MGRSCoordinate result = MGRSCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(
          targetData,
          result.utmZone.lonZoneRegular.toString() +
              result.utmZone.latZone +
              ' ' +
              result.digraph +
              ' ' +
              result.easting.toString() +
              ' ' +
              result.northing.toString());
      _listAdd(targetData, result.utmZone.lonZoneRegular);
      _listAdd(targetData, result.utmZone.latZone);
      _listAdd(targetData, result.digraph);
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_XYZ: //= 5;
      XYZCoordinate result = XYZCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(targetData, 'X: ' + result.x.toString() + '\nY: ' + result.y.toString() + '\nZ: ' + result.z.toString());
      _listAdd(targetData, result.x);
      _listAdd(targetData, result.y);
      _listAdd(targetData, result.z);
      break;

    case _COORD_SWISS_GRID: //= 6;
      SwissGridCoordinate result = SwissGridCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(targetData, result.easting.toString() + ' ' + result.northing.toString());
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_SWISS_GRID_PLUS: //= 7;
      SwissGridPlusCoordinate result = SwissGridPlusCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(targetData, result.easting.toString() + ' ' + result.northing.toString());
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_DUTCH_GRID: //= 8;
      DutchGridCoordinate result = DutchGridCoordinate.fromLatLon(coord);
      _listAdd(targetData, 'X: ' + result.x.toString() + '\nY: ' + result.y.toString());
      _listAdd(targetData, result.x);
      _listAdd(targetData, result.y);
      break;

    case _COORD_GAUSS_KRUEGER_GK1: //= 901;
    case _COORD_GAUSS_KRUEGER_GK2: //= 902;
    case _COORD_GAUSS_KRUEGER_GK3: //= 903;
    case _COORD_GAUSS_KRUEGER_GK4: //= 904;
    case _COORD_GAUSS_KRUEGER_GK5: //= 905;
      GaussKruegerCoordinate result =
          GaussKruegerCoordinate.fromLatLon(coord, _GCW_SCRIPT_COORD_CONVERTER[target]!, Ellipsoid.WGS84);
      _listAdd(targetData, result.easting.toString() + ' ' + result.northing.toString());
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_LAMBERT2008: //= 1008;
    case _COORD_LAMBERT93: //= 1093;
    case _COORD_ETRS89LCC: //= 1089;
    case _COORD_LAMBERT72: //= 1072;
    case _COORD_LAMBERT93_CC42: //= 1042;
    case _COORD_LAMBERT93_CC43: //= 1043;
    case _COORD_LAMBERT93_CC44: //= 1044;
    case _COORD_LAMBERT93_CC45: //= 1045;
    case _COORD_LAMBERT93_CC46: //= 1046;
    case _COORD_LAMBERT93_CC47: //= 1047;
    case _COORD_LAMBERT93_CC48: //= 1048;
    case _COORD_LAMBERT93_CC49: //= 1049;
    case _COORD_LAMBERT93_CC50: //= 1050;
      LambertCoordinate result =
          LambertCoordinate.fromLatLon(coord, _GCW_SCRIPT_COORD_CONVERTER[target]!, Ellipsoid.WGS84);
      _listAdd(targetData, result.easting.toString() + ' ' + result.northing.toString());
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_MAIDENHEAD: //= 11;
      MaidenheadCoordinate result = MaidenheadCoordinate.fromLatLon(coord);
      _listAdd(targetData, result.text);
      break;

    case _COORD_MERCATOR: //= 12;
      MercatorCoordinate result = MercatorCoordinate.fromLatLon(coord, Ellipsoid.WGS84);
      _listAdd(targetData, result.easting.toString() + ' ' + result.northing.toString());
      _listAdd(targetData, result.easting);
      _listAdd(targetData, result.northing);
      break;

    case _COORD_NATURAL_AREA_CODE: //= 13;
      NaturalAreaCodeCoordinate result = NaturalAreaCodeCoordinate.fromLatLon(coord);
      _listAdd(targetData, 'X: ' + result.x.toString() + '\nY: ' + result.y.toString());
      _listAdd(targetData, result.x);
      _listAdd(targetData, result.y);
      break;

    case _COORD_SLIPPYMAP_0: //= 1400;
    case _COORD_SLIPPYMAP_1: //= 1401;
    case _COORD_SLIPPYMAP_2: //= 1402;
    case _COORD_SLIPPYMAP_3: //= 1403;
    case _COORD_SLIPPYMAP_4: //= 1404;
    case _COORD_SLIPPYMAP_5: //= 1405;
    case _COORD_SLIPPYMAP_6: //= 1406;
    case _COORD_SLIPPYMAP_7: //= 1407;
    case _COORD_SLIPPYMAP_8: //= 1408;
    case _COORD_SLIPPYMAP_9: //= 1409;
    case _COORD_SLIPPYMAP_10: //= 1410;
    case _COORD_SLIPPYMAP_11: //= 1411;
    case _COORD_SLIPPYMAP_12: //= 1412;
    case _COORD_SLIPPYMAP_13: //= 1413;
    case _COORD_SLIPPYMAP_14: //= 1414;
    case _COORD_SLIPPYMAP_15: //= 1415;
    case _COORD_SLIPPYMAP_16: //= 1416;
    case _COORD_SLIPPYMAP_17: //= 1417;
    case _COORD_SLIPPYMAP_18: //= 1418;
    case _COORD_SLIPPYMAP_19: //= 1419;
    case _COORD_SLIPPYMAP_20: //= 1420;
    case _COORD_SLIPPYMAP_21: //= 1421;
    case _COORD_SLIPPYMAP_22: //= 1422;
    case _COORD_SLIPPYMAP_23: //= 1423;
    case _COORD_SLIPPYMAP_24: //= 1424;
    case _COORD_SLIPPYMAP_25: //= 1425;
    case _COORD_SLIPPYMAP_26: //= 1426;
    case _COORD_SLIPPYMAP_27: //= 1427;
    case _COORD_SLIPPYMAP_28: //= 1428;
    case _COORD_SLIPPYMAP_29: //= 1429;
    case _COORD_SLIPPYMAP_30: //= 1430;
      SlippyMapCoordinate result = SlippyMapCoordinate.fromLatLon(coord, _GCW_SCRIPT_COORD_CONVERTER[target]!);
      _listAdd(targetData, result.x.toString() + ' ' + result.y.toString());
      _listAdd(targetData, result.x);
      _listAdd(targetData, result.y);
      break;

    case _COORD_GEOHASH: //= 15;
      GeohashCoordinate result = GeohashCoordinate.fromLatLon(coord, 14);
      _listAdd(targetData, result.text);
      break;

    case _COORD_GEO3X3: //= 16;
      Geo3x3Coordinate result = Geo3x3Coordinate.fromLatLon(coord, 20);
      _listAdd(targetData, result.text);
      break;

    case _COORD_GEOHEX: //= 17;
      GeoHexCoordinate result = GeoHexCoordinate.fromLatLon(coord, 20);
      _listAdd(targetData, result.text);
      break;

    case _COORD_OPEN_LOCATION_CODE: //= 18;
      OpenLocationCodeCoordinate result = OpenLocationCodeCoordinate.fromLatLon(coord);
      _listAdd(targetData, result.text);
      break;

    case _COORD_MAKANEY: //= 19;
      MakaneyCoordinate result = MakaneyCoordinate.fromLatLon(coord);
      _listAdd(targetData, result.text);
      break;

    case _COORD_QUADTREE: //= 20;
      QuadtreeCoordinate result = QuadtreeCoordinate.fromLatLon(coord);
      _GCWList digits = _GCWList();
      for (var digit in result.coords) {
        _listAdd(digits, digit);
      }
      _listAdd(targetData, result.coords.join(' '));
      _listAdd(targetData, digits);
      break;

    case _COORD_REVERSE_WIG_WALDMEISTER: //= 21;
      ReverseWherigoWaldmeisterCoordinate result = ReverseWherigoWaldmeisterCoordinate.fromLatLon(coord);
      _listAdd(targetData, result.a.toString() + ' ' + result.b.toString() + ' ' + result.c.toString());
      _listAdd(targetData, result.a);
      _listAdd(targetData, result.b);
      _listAdd(targetData, result.c);
      break;

    case _COORD_REVERSE_WIG_DAY1976: //= 22;
      ReverseWherigoDay1976Coordinate result = ReverseWherigoDay1976Coordinate.fromLatLon(coord);
      _listAdd(targetData, result.s.toString() + ' ' + result.t.toString());
      _listAdd(targetData, result.s);
      _listAdd(targetData, result.t);
      break;

    case _COORD_MAPCODE_LOCAL: // 2301
    case _COORD_MAPCODE_INTERNATIONAL: // 2302
      MapCode result = MapCode.fromLatLon(coord, _GCW_SCRIPT_COORD_CONVERTER[target]!);
      _listAdd(
          targetData,
          result.coords[0].mapcode +
              ' ' +
              result.coords[0].territoryAlphaCode +
              ' ' +
              result.coords[0].fullmapcode +
              ' ' +
              result.coords[0].territoryNumber.toString());
      _listAdd(targetData, result.coords[0].mapcode);
      _listAdd(targetData, result.coords[0].territoryAlphaCode);
      _listAdd(targetData, result.coords[0].fullmapcode);
      _listAdd(targetData, result.coords[0].territoryNumber);
      break;

    default:
      _handleError(_INVALIDCOORDINATEFORMAT);
  }

  return targetData;
}

String _dmmText(String hemisphere, int degrees, double minutes) {
  var roundedMinutes = double.parse(minutes.toStringAsFixed(3));
  if (roundedMinutes >= 60) {
    roundedMinutes -= 60;
    degrees++;
  }
  return hemisphere + ' ' + degrees.toString() + '° ' + roundedMinutes.toStringAsFixed(3) + "'";
}

String _dmsText(String hemisphere, int degrees, int minutes, double seconds) {
  var roundedSeconds = double.parse(seconds.toStringAsFixed(3));
  if (roundedSeconds >= 60) {
    roundedSeconds -= 60;
    minutes++;
  }
  if (minutes >= 60) {
    minutes -= 60;
    degrees++;
  }
  return hemisphere +
      ' ' +
      degrees.toString() +
      '° ' +
      minutes.toString() +
      "' " +
      roundedSeconds.toStringAsFixed(3) +
      '"';
}

int? _hemisphereSign(Object? value, String positive) {
  if (value is! String) return null;
  return value.trim().toUpperCase() == positive ? 1 : -1;
}

double _toDouble(Object? value) {
  return (value as num).toDouble();
}

bool _invalidParameterCount(_GCWList parameter, int count) {
  if (_listLength(parameter) != count) {
    _handleError(_INVALIDNUMBEROFPARAMETER);
    return true;
  }
  return false;
}

bool _invalidParameterTypes(List<bool> invalid) {
  if (invalid.contains(true)) {
    _handleError(_INVALIDTYPECAST);
    return true;
  }
  return false;
}

List<int>? _quadtreeDigits(Object? value) {
  Iterable<Object> digits;
  if (value is _GCWList) {
    digits = value._contents;
  } else if (value is String) {
    var text = value.replaceAll(RegExp(r'[\s,]'), '');
    if (text.isEmpty) return null;
    digits = text.split('');
  } else {
    return null;
  }
  var result = <int>[];
  for (var digit in digits) {
    var number = digit is int ? digit : int.tryParse(digit.toString());
    if (number == null || number < 0 || number > 3) return null;
    result.add(number);
  }
  return result.isEmpty ? null : result;
}

void _convertFrom(Object source, _GCWList parameter) {
  if (_isNotANumber(source)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  LatLng? coord;
  Object? parameter_1;
  Object? parameter_2;
  Object? parameter_3;
  Object? parameter_4;
  Object? parameter_5;
  Object? parameter_6;
  Object? parameter_7;
  Object? parameter_8;

  switch (source as num) {
    case _COORD_DMM: //= 1;
      if (_invalidParameterCount(parameter, 6)) {
        return;
      }
      var latSign = _hemisphereSign(_listGet(parameter, 0), 'N');
      var lonSign = _hemisphereSign(_listGet(parameter, 3), 'E');
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      parameter_5 = _listGet(parameter, 4);
      parameter_6 = _listGet(parameter, 5);
      if (_invalidParameterTypes([
        latSign == null,
        lonSign == null,
        _isNotAInt(parameter_2),
        _isNotANumber(parameter_3),
        _isNotAInt(parameter_5),
        _isNotANumber(parameter_6),
      ])) {
        return;
      }
      coord = DMMCoordinate(
        DMMLatitude(latSign!, parameter_2 as int, _toDouble(parameter_3)),
        DMMLongitude(lonSign!, parameter_5 as int, _toDouble(parameter_6)),
      ).toLatLng();
      break;

    case _COORD_DMS: //= 2;
      if (_invalidParameterCount(parameter, 8)) {
        return;
      }
      var latSign = _hemisphereSign(_listGet(parameter, 0), 'N');
      var lonSign = _hemisphereSign(_listGet(parameter, 4), 'E');
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      parameter_4 = _listGet(parameter, 3);
      parameter_6 = _listGet(parameter, 5);
      parameter_7 = _listGet(parameter, 6);
      parameter_8 = _listGet(parameter, 7);
      if (_invalidParameterTypes([
        latSign == null,
        lonSign == null,
        _isNotAInt(parameter_2),
        _isNotAInt(parameter_3),
        _isNotANumber(parameter_4),
        _isNotAInt(parameter_6),
        _isNotAInt(parameter_7),
        _isNotANumber(parameter_8),
      ])) {
        return;
      }
      coord = DMSCoordinate(
        DMSLatitude(latSign!, parameter_2 as int, parameter_3 as int, _toDouble(parameter_4)),
        DMSLongitude(lonSign!, parameter_6 as int, parameter_7 as int, _toDouble(parameter_8)),
      ).toLatLng();
      break;

    case _COORD_UTM: //= 3;
      if (_invalidParameterCount(parameter, 4)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      parameter_4 = _listGet(parameter, 3);
      if (_invalidParameterTypes([
        _isNotAInt(parameter_1),
        _isNotAString(parameter_2),
        _isNotANumber(parameter_3),
        _isNotANumber(parameter_4),
      ])) {
        return;
      }
      coord = UTMREFCoordinate(UTMZone(parameter_1 as int, parameter_1, parameter_2 as String), _toDouble(parameter_3),
              _toDouble(parameter_4))
          .toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_MGRS: //= 4;
      if (_invalidParameterCount(parameter, 5)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      parameter_4 = _listGet(parameter, 3);
      parameter_5 = _listGet(parameter, 4);
      if (_invalidParameterTypes([
        _isNotAInt(parameter_1),
        _isNotAString(parameter_2),
        _isNotAString(parameter_3),
        _isNotANumber(parameter_4),
        _isNotANumber(parameter_5),
      ])) {
        return;
      }
      coord = MGRSCoordinate(UTMZone(parameter_1 as int, parameter_1, parameter_2 as String), parameter_3 as String,
              _toDouble(parameter_4), _toDouble(parameter_5))
          .toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_XYZ: //= 5;
      if (_invalidParameterCount(parameter, 3)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      if (_invalidParameterTypes([
        _isNotANumber(parameter_1),
        _isNotANumber(parameter_2),
        _isNotANumber(parameter_3),
      ])) {
        return;
      }
      coord = XYZCoordinate(_toDouble(parameter_1), _toDouble(parameter_2), _toDouble(parameter_3))
          .toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_SWISS_GRID: //= 6;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = SwissGridCoordinate(_toDouble(parameter_1), _toDouble(parameter_2)).toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_SWISS_GRID_PLUS: //= 7;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = SwissGridPlusCoordinate(_toDouble(parameter_1), _toDouble(parameter_2)).toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_DUTCH_GRID: //= 8;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = DutchGridCoordinate(_toDouble(parameter_1), _toDouble(parameter_2)).toLatLng();
      break;

    case _COORD_GAUSS_KRUEGER_GK1: //= 901;
    case _COORD_GAUSS_KRUEGER_GK2: //= 902;
    case _COORD_GAUSS_KRUEGER_GK3: //= 903;
    case _COORD_GAUSS_KRUEGER_GK4: //= 904;
    case _COORD_GAUSS_KRUEGER_GK5: //= 905;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = GaussKruegerCoordinate(
              _toDouble(parameter_1), _toDouble(parameter_2), _GCW_SCRIPT_COORD_CONVERTER[source.toInt()]!)
          .toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_LAMBERT93: //= 1093;
    case _COORD_LAMBERT2008: //= 1008;
    case _COORD_ETRS89LCC: //= 1089;
    case _COORD_LAMBERT72: //= 1072;
    case _COORD_LAMBERT93_CC42: //= 1042;
    case _COORD_LAMBERT93_CC43: //= 1043;
    case _COORD_LAMBERT93_CC44: //= 1044;
    case _COORD_LAMBERT93_CC45: //= 1045;
    case _COORD_LAMBERT93_CC46: //= 1046;
    case _COORD_LAMBERT93_CC47: //= 1047;
    case _COORD_LAMBERT93_CC48: //= 1048;
    case _COORD_LAMBERT93_CC49: //= 1049;
    case _COORD_LAMBERT93_CC50: //= 1050;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = LambertCoordinate(
              _toDouble(parameter_1), _toDouble(parameter_2), _GCW_SCRIPT_COORD_CONVERTER[source.toInt()]!)
          .toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_MAIDENHEAD: //= 11;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = MaidenheadCoordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_MERCATOR: //= 12;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = MercatorCoordinate(_toDouble(parameter_1), _toDouble(parameter_2)).toLatLng(ells: Ellipsoid.WGS84);
      break;

    case _COORD_NATURAL_AREA_CODE: //= 13;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotAString(parameter_1), _isNotAString(parameter_2)])) {
        return;
      }
      coord = NaturalAreaCodeCoordinate(parameter_1 as String, parameter_2 as String).toLatLng();
      break;

    case _COORD_SLIPPYMAP_0: //= 1400;
    case _COORD_SLIPPYMAP_1: //= 1401;
    case _COORD_SLIPPYMAP_2: //= 1402;
    case _COORD_SLIPPYMAP_3: //= 1403;
    case _COORD_SLIPPYMAP_4: //= 1404;
    case _COORD_SLIPPYMAP_5: //= 1405;
    case _COORD_SLIPPYMAP_6: //= 1406;
    case _COORD_SLIPPYMAP_7: //= 1407;
    case _COORD_SLIPPYMAP_8: //= 1408;
    case _COORD_SLIPPYMAP_9: //= 1409;
    case _COORD_SLIPPYMAP_10: //= 1410;
    case _COORD_SLIPPYMAP_11: //= 1411;
    case _COORD_SLIPPYMAP_12: //= 1412;
    case _COORD_SLIPPYMAP_13: //= 1413;
    case _COORD_SLIPPYMAP_14: //= 1414;
    case _COORD_SLIPPYMAP_15: //= 1415;
    case _COORD_SLIPPYMAP_16: //= 1416;
    case _COORD_SLIPPYMAP_17: //= 1417;
    case _COORD_SLIPPYMAP_18: //= 1418;
    case _COORD_SLIPPYMAP_19: //= 1419;
    case _COORD_SLIPPYMAP_20: //= 1420;
    case _COORD_SLIPPYMAP_21: //= 1421;
    case _COORD_SLIPPYMAP_22: //= 1422;
    case _COORD_SLIPPYMAP_23: //= 1423;
    case _COORD_SLIPPYMAP_24: //= 1424;
    case _COORD_SLIPPYMAP_25: //= 1425;
    case _COORD_SLIPPYMAP_26: //= 1426;
    case _COORD_SLIPPYMAP_27: //= 1427;
    case _COORD_SLIPPYMAP_28: //= 1428;
    case _COORD_SLIPPYMAP_29: //= 1429;
    case _COORD_SLIPPYMAP_30: //= 1430;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotANumber(parameter_1), _isNotANumber(parameter_2)])) {
        return;
      }
      coord = SlippyMapCoordinate(
              _toDouble(parameter_1), _toDouble(parameter_2), _GCW_SCRIPT_COORD_CONVERTER[source.toInt()]!)
          .toLatLng();
      break;

    case _COORD_GEOHASH: //= 15;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = GeohashCoordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_GEO3X3: //= 16;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = Geo3x3Coordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_GEOHEX: //= 17;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = GeoHexCoordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_OPEN_LOCATION_CODE: //= 18;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = OpenLocationCodeCoordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_MAKANEY: //= 19;
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      if (_invalidParameterTypes([_isNotAString(parameter_1)])) {
        return;
      }
      coord = MakaneyCoordinate(parameter_1 as String).toLatLng();
      break;

    case _COORD_QUADTREE: //= 20;
      // [0] => list of digits 0..3 or a string like "1 2 0 2"
      if (_invalidParameterCount(parameter, 1)) {
        return;
      }
      var digits = _quadtreeDigits(_listGet(parameter, 0));
      if (_invalidParameterTypes([digits == null])) {
        return;
      }
      coord = QuadtreeCoordinate(digits!).toLatLng();
      break;

    case _COORD_REVERSE_WIG_WALDMEISTER: //= 21;
      if (_invalidParameterCount(parameter, 3)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      if (_invalidParameterTypes([
        _isNotAInt(parameter_1),
        _isNotAInt(parameter_2),
        _isNotAInt(parameter_3),
      ])) {
        return;
      }
      coord =
          ReverseWherigoWaldmeisterCoordinate(parameter_1 as int, parameter_2 as int, parameter_3 as int).toLatLng();
      break;

    case _COORD_REVERSE_WIG_DAY1976: //= 22;
      if (_invalidParameterCount(parameter, 2)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      if (_invalidParameterTypes([_isNotAString(parameter_1), _isNotAString(parameter_2)])) {
        return;
      }
      coord = ReverseWherigoDay1976Coordinate(parameter_1 as String, parameter_2 as String).toLatLng();
      break;

    case _COORD_MAPCODE_LOCAL: // 2301
    case _COORD_MAPCODE_INTERNATIONAL: // 2302
      // [0] => mapcode, [1] => territory alpha code, [2] => full mapcode, [3] => territory number
      if (_invalidParameterCount(parameter, 4)) {
        return;
      }
      parameter_1 = _listGet(parameter, 0);
      parameter_2 = _listGet(parameter, 1);
      parameter_3 = _listGet(parameter, 2);
      parameter_4 = _listGet(parameter, 3);
      int? territoryNumber = parameter_4 is int ? parameter_4 : int.tryParse(parameter_4.toString());
      if (_invalidParameterTypes([
        _isNotAString(parameter_1),
        _isNotAString(parameter_2),
        _isNotAString(parameter_3),
        territoryNumber == null,
      ])) {
        return;
      }
      McInfo mcInfo = McInfo();
      mcInfo.mapcode = parameter_1 as String;
      mcInfo.territoryAlphaCode = parameter_2 as String;
      mcInfo.fullmapcode = parameter_3 as String;
      mcInfo.territoryNumber = territoryNumber!;
      coord = MapCode([mcInfo], _GCW_SCRIPT_COORD_CONVERTER[source.toInt()]!).toLatLng();
      break;

    default:
      _handleError(_INVALIDCOORDINATEFORMAT);
      return;
  }

  if (coord == null) {
    _handleError(_INVALIDCOORDINATEFORMAT);
    return;
  }
  _setLat(coord.latitude);
  _setLon(coord.longitude);
}

double _distance(Object lat1, Object lon1, Object lat2, Object lon2) {
  if (_isNotANumber(lat1) || _isNotANumber(lon1) || _isNotANumber(lat2) || _isNotANumber(lon2)) {
    _handleError(_INVALIDTYPECAST);
    return 0.0;
  }
  if (_invalidLatLon(lat1, lon1) || _invalidLatLon(lat2, lon2)) return 0.0;
  return distanceBearing(LatLng(_toDouble(lat1), _toDouble(lon1)), LatLng(_toDouble(lat2), _toDouble(lon2)),
          const Ellipsoid(ELLIPSOID_NAME_WGS84, 6378137.0, 298.257223563))
      .distance;
}

double _bearing(Object lat1, Object lon1, Object lat2, Object lon2) {
  if (_isNotANumber(lat1) || _isNotANumber(lon1) || _isNotANumber(lat2) || _isNotANumber(lon2)) {
    _handleError(_INVALIDTYPECAST);
    return 0.0;
  }
  if (_invalidLatLon(lat1, lon1) || _invalidLatLon(lat2, lon2)) return 0.0;
  return distanceBearing(
          LatLng(_toDouble(lat1), _toDouble(lon1)), LatLng(_toDouble(lat2), _toDouble(lon2)), Ellipsoid.WGS84)
      .bearingAToB;
}

void _projection(Object lat, Object lon, Object distance, Object bearing) {
  if (_isNotANumber(lat) || _isNotANumber(lon) || _isNotANumber(distance) || _isNotANumber(bearing)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if (_invalidLatLon(lat, lon)) return;
  LatLng _currentValues =
      projection(LatLng(_toDouble(lat), _toDouble(lon)), _toDouble(bearing), _toDouble(distance), Ellipsoid.WGS84);
  _state.GCWizardScript_LAT = _currentValues.latitude;
  _state.GCWizardScript_LON = _currentValues.longitude;
}

void _centerThreePoints(Object lat1, Object lon1, Object lat2, Object lon2, Object lat3, Object lon3) {
  if (_isNotANumber(lat1) ||
      _isNotANumber(lon1) ||
      _isNotANumber(lat2) ||
      _isNotANumber(lon2) ||
      _isNotANumber(lat3) ||
      _isNotANumber(lon3)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if (_invalidLatLon(lat1, lon1) || _invalidLatLon(lat2, lon2) || _invalidLatLon(lat3, lon3)) return;

  var p1 = LatLng(_toDouble(lat1), _toDouble(lon1));
  var p2 = LatLng(_toDouble(lat2), _toDouble(lon2));
  var p3 = LatLng(_toDouble(lat3), _toDouble(lon3));
  CenterPointDistance center;
  if (p1 == p2 && p1 == p3) {
    center = CenterPointDistance(p1, 0.0);
  } else if (p1 == p2 || p1 == p3) {
    // only two different points: the center lies in the middle of them
    center = centerPointTwoPoints(p1, p1 == p2 ? p3 : p2, Ellipsoid.WGS84);
  } else if (p2 == p3) {
    center = centerPointTwoPoints(p1, p2, Ellipsoid.WGS84);
  } else {
    center = centerPointThreePoints(p1, p2, p3, Ellipsoid.WGS84);
  }
  if (center.centerPoint.latitude.isNaN || center.centerPoint.longitude.isNaN) {
    _handleError(_RANGEERROR);
    return;
  }
  _state.GCWizardScript_LAT = center.centerPoint.latitude;
  _state.GCWizardScript_LON = center.centerPoint.longitude;
}

void _centerTwoPoints(Object lat1, Object lon1, Object lat2, Object lon2) {
  if (_isNotANumber(lat1) || _isNotANumber(lon1) || _isNotANumber(lat2) || _isNotANumber(lon2)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if (_invalidLatLon(lat1, lon1) || _invalidLatLon(lat2, lon2)) return;
  CenterPointDistance coord = centerPointTwoPoints(
      LatLng(_toDouble(lat1), _toDouble(lon1)), LatLng(_toDouble(lat2), _toDouble(lon2)), Ellipsoid.WGS84);
  _state.GCWizardScript_LAT = coord.centerPoint.latitude;
  _state.GCWizardScript_LON = coord.centerPoint.longitude;
}

double _dmmtodec(Object? dec, Object? min) {
  if (_isNotAInt(dec) || _isNotANumber(min)) {
    _handleError(_INVALIDTYPECAST);
    return 0.0;
  }
  int degrees = dec as int;
  double minutes = _toDouble(min);
  if (minutes.abs() >= 60) {
    _handleError(_RANGEERROR);
    return 0.0;
  }
  // the sign of the value is the sign of the degrees (or of the minutes for 0 degrees)
  int sign = (degrees < 0 || (degrees == 0 && minutes < 0)) ? -1 : 1;
  return sign * (degrees.abs() + minutes.abs() / 60);
}

double _dmstodec(Object? dec, Object? min, Object? sec) {
  if (_isNotAInt(dec) || _isNotAInt(min) || _isNotANumber(sec)) {
    _handleError(_INVALIDTYPECAST);
    return 0.0;
  }
  int degrees = dec as int;
  int minutes = min as int;
  double seconds = _toDouble(sec);
  if (minutes.abs() >= 60 || seconds.abs() >= 60) {
    _handleError(_RANGEERROR);
    return 0.0;
  }
  // the sign of the value is the sign of the first part that is not 0
  int sign = (degrees < 0 || (degrees == 0 && (minutes < 0 || (minutes == 0 && seconds < 0)))) ? -1 : 1;
  return sign * (degrees.abs() + minutes.abs() / 60 + seconds.abs() / 3600);
}

String _dectodmm(Object? dec) {
  if (_isNotANumber(dec)) {
    _handleError(_INVALIDTYPECAST);
    return '';
  }
  double value = _toDouble(dec);
  // thousandths of a minute, rounded once to avoid 60.000'
  int milliMinutes = (value.abs() * 60000).round();
  int degrees = milliMinutes ~/ 60000;
  double minutes = (milliMinutes % 60000) / 1000;
  String sign = (value < 0 && milliMinutes > 0) ? '-' : '';

  return sign + degrees.toString() + '° ' + minutes.toStringAsFixed(3) + "' ";
}

String _dectodms(Object? dec) {
  if (_isNotANumber(dec)) {
    _handleError(_INVALIDTYPECAST);
    return '';
  }
  double value = _toDouble(dec);
  // thousandths of a second, rounded once to avoid 60.000"
  int milliSeconds = (value.abs() * 3600000).round();
  int degrees = milliSeconds ~/ 3600000;
  int minutes = (milliSeconds % 3600000) ~/ 60000;
  double seconds = (milliSeconds % 60000) / 1000;
  String sign = (value < 0 && milliSeconds > 0) ? '-' : '';

  return sign + degrees.toString() + '° ' + minutes.toString() + "' " + seconds.toStringAsFixed(3) + '"';
}

String _dmmtodms(Object? dec, Object? min) {
  if (_isNotAInt(dec) || _isNotANumber(min)) {
    _handleError(_INVALIDTYPECAST);
    return '';
  }
  double value = _dmmtodec(dec, min);
  if (_state.halt) return '';
  return _dectodms(value);
}

String _dmstodmm(Object? dec, Object? min, Object? sec) {
  if (_isNotAInt(dec) || _isNotAInt(min) || _isNotANumber(sec)) {
    _handleError(_INVALIDTYPECAST);
    return '';
  }
  double value = _dmstodec(dec, min, sec);
  if (_state.halt) return '';
  return _dectodmm(value);
}

String _latSign(int sign) {
  if (sign == 1) {
    return 'N';
  }
  return 'S';
}

String _lonSign(int sign) {
  if (sign == 1) {
    return 'E';
  }
  return 'W';
}
