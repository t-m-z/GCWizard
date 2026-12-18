part of 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';

void _circle(Object x, Object y, Object r) {
  if (_isNotAInt(x) || _isNotAInt(y) || _isNotAInt(r)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('CIRCLE ' + (x as int).toString() + ' ' + (y as int).toString() + ' ' + (r as int).toString());
}

void _line(Object x1, Object y1, Object x2, Object y2) {
  if (_isNotAInt(x1) || _isNotAInt(x2) || _isNotAInt(x2) || _isNotAInt(y2)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('LINE ' +
      (x1 as int).toString() +
      ' ' +
      (y1 as int).toString() +
      ' ' +
      (x2 as int).toString() +
      ' ' +
      (y2 as int).toString());
}

void _dot(Object x, Object y) {
  if (_isNotAInt(x) || _isNotAInt(y)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('POINT ' + (x as int).toString() + ' ' + (y as int).toString());
}

void _arc(Object x, Object y, Object r, Object a1, Object a2) {
  if (_isNotAInt(x) || _isNotAInt(y) || _isNotAInt(r) || _isNotANumber(a1) || _isNotANumber(a2)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  num A1;
  num A2;
  if (a1.runtimeType.toString() == 'int') {
    A1 = (a1 as int) * 1.0;
  } else {
    A1 = (a1 as double);
  }
  if (a2.runtimeType.toString() == 'int') {
    A2 = (a2 as int) * 1.0;
  } else {
    A2 = (a2 as double);
  }
  _state.graphics.add('ARC ' +
      (x as int).toString() +
      ' ' +
      (y as int).toString() +
      ' ' +
      (r as int).toString() +
      ' ' +
      A1.toString() +
      ' ' +
      A2.toString());
}

void _color(Object r, Object g, Object b) {
  if (_isNotAInt(r) || _isNotAInt(g) || _isNotAInt(b)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graficOutput.currentColor = (r as int).toString() + ' ' + (g as int).toString() + ' ' + (b as int).toString();
  _state.graphics.add('COLOR ' + _state.graficOutput.currentColor);
}

void _fill(Object x) {
  if (_isNotAInt(x)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graficOutput.currentFill = (x as int).toString();
  _state.graphics.add('FILL ' + _state.graficOutput.currentFill);
}

void _stroke(Object x) {
  if (_isNotAInt(x)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graficOutput.currentStroke = (x as num).toString();
  _state.graphics.add('STROKE ' + _state.graficOutput.currentStroke);
}

void _antialias(Object x) {
  if (_isNotAInt(x)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('ANTIALIAS ' + (x as num).toString());
}

void _box(Object x1, Object y1, Object x2, Object y2) {
  if (_isNotAInt(x1) || _isNotAInt(y1) || _isNotAInt(x2) || _isNotAInt(y2)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('BOX ' +
      (x1 as int).toString() +
      ' ' +
      (y1 as int).toString() +
      ' ' +
      (x2 as int).toString() +
      ' ' +
      (y2 as int).toString());
}

void _text(Object t, Object x, Object y, Object s) {
  if (_isNotAInt(x) || _isNotAInt(y) || _isNotAInt(s)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  t = (t as String).replaceAll(' ', '⟳');
  _state.graphics
      .add('TEXT ' + t + ' ' + (x as int).toString() + ' ' + (y as int).toString() + ' ' + (s as int).toString());
}

void _oval(Object x1, Object y1, Object x2, Object y2) {
  if (_isNotAInt(x1) || _isNotAInt(y1) || _isNotAInt(x2) || _isNotAInt(y2)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  _state.graphics.add('OVAL ' +
      (x1 as int).toString() +
      ' ' +
      (y1 as int).toString() +
      ' ' +
      (x2 as int).toString() +
      ' ' +
      (y2 as int).toString());
}


// ---------------------------------------------------------------------------
// Virtual map
//
// MAPDRAWPOINT, MAPDRAWLINE and MAPDRAWCIRCLE collect geometries with WGS84
// coordinates on a virtual map. MAPDRAW(zoom) projects the virtual map with
// Web Mercator (same tiling scheme as OpenStreetMap) onto the graphic canvas.
// The canvas renderer loads the OSM tiles named by the MAPTILE commands and
// draws them as background.
// ---------------------------------------------------------------------------

const int _MAP_TILE_SIZE = 256;
const int _MAP_MAX_ZOOM = 19;
const double _MAP_MAX_LATITUDE = 85.0511287798;
const int _MAP_CIRCLE_SEGMENTS = 72;
const double _MAP_POINT_MIN_RADIUS = 4.0;
const double _MAP_MAX_TEXT_SIZE = 500.0;

// text size of the map function that is currently executed (parameter textsize)
double _mapCurrentTextSize = 16.0;

/// validates the parameter textsize (pixels, > 0) of the map functions
bool _mapSetTextSize(Object? textsize) {
  if (_mapIsNotANumber(textsize)) {
    _handleError(_INVALIDTYPECAST);
    return false;
  }
  double size = _mapToDouble(textsize);
  if (size <= 0 || size > _MAP_MAX_TEXT_SIZE) {
    _handleError(_DATAOUTOFRANGE);
    return false;
  }
  _mapCurrentTextSize = size;
  return true;
}

bool _mapIsNotANumber(Object? value) {
  return value is! num;
}

double _mapToDouble(Object? value) {
  return (value as num).toDouble();
}

bool _mapIsNotALabel(Object? value) {
  return value is! String && value is! num;
}

String _mapToLabel(Object? value) {
  return value.toString();
}

bool _mapIsInvalidLatLon(double lat, double lon) {
  if (lat.abs() > 90) {
    _handleError(_INVALIDLATITUDE);
    return true;
  }
  if (lon.abs() > 180) {
    _handleError(_INVALIDLONGITUDE);
    return true;
  }
  return false;
}

void _mapAddElement(GCWizardScriptMapElementType type, List<LatLng> coordinates, String label,
    {LatLng? center, double radius = 0.0, bool measure = false, double length = 0.0, bool orthodrome = false, int symbol = 0}) {
  _state.graficOutput.mapElements.add(GCWizardScriptMapElement(type, coordinates,
      label: label,
      center: center,
      radius: radius,
      measure: measure,
      length: length,
      orthodrome: orthodrome,
      symbol: symbol,
      textSize: _mapCurrentTextSize,
      color: _state.graficOutput.currentColor,
      stroke: _state.graficOutput.currentStroke,
      fill: _state.graficOutput.currentFill));
}

final RegExp _MAP_CODEPOINT = RegExp(r'^(U\+|0X)([0-9A-F]{1,6})$', caseSensitive: false);

/// Interprets the text of a symbol as unicode:
/// - a number is a (decimal) code point, e.g. 128512
/// - code points as U+1F600 or 0x1F600, several separated by blanks (e.g. flags: U+1F1E9 U+1F1EA)
/// - any other text is used as it is (e.g. the emoji itself)
/// Returns null for invalid code points.
String? _mapSymbolText(Object? text) {
  List<int> codePoints = [];
  if (text is num) {
    if (text is! int) return null;
    codePoints.add(text);
  } else {
    var tokens = text.toString().trim().split(RegExp(r'\s+'));
    if (tokens.isNotEmpty && tokens.every((token) => _MAP_CODEPOINT.hasMatch(token))) {
      for (var token in tokens) {
        codePoints.add(int.parse(_MAP_CODEPOINT.firstMatch(token)!.group(2)!, radix: 16));
      }
    } else {
      return text.toString();
    }
  }

  for (var codePoint in codePoints) {
    if (codePoint <= 0 || codePoint > 0x10FFFF || (codePoint >= 0xD800 && codePoint <= 0xDFFF)) return null;
  }
  return String.fromCharCodes(codePoints);
}

void _mapDrawPoint(Object? lat, Object? lon, Object? text, Object? symbol, Object? textsize) {
  if (!_mapSetTextSize(textsize)) return;
  if (_mapIsNotANumber(lat) || _mapIsNotANumber(lon) || _mapIsNotALabel(text) || _mapIsNotANumber(symbol)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  double _lat = _mapToDouble(lat);
  double _lon = _mapToDouble(lon);
  if (_mapIsInvalidLatLon(_lat, _lon)) return;

  if ((symbol as num) == 1) {
    var symbolText = _mapSymbolText(text);
    if (symbolText == null || symbolText.isEmpty) {
      _handleError(_DATAOUTOFRANGE);
      return;
    }
    _mapAddElement(GCWizardScriptMapElementType.POINT, [LatLng(_lat, _lon)], symbolText, symbol: 1);
  } else if (symbol == 2) {
    // text is the index of an image in the symbol list of the widget (drawn if it exists)
    int? index = text is int ? text : (text is String ? int.tryParse(text.trim()) : null);
    if (index == null || index < 0) {
      _handleError(_DATAOUTOFRANGE);
      return;
    }
    _mapAddElement(GCWizardScriptMapElementType.POINT, [LatLng(_lat, _lon)], index.toString(), symbol: 2);
  } else {
    _mapAddElement(GCWizardScriptMapElementType.POINT, [LatLng(_lat, _lon)], _mapToLabel(text));
  }
}

// same step lengths as the map view (map_geometries.dart, GCWMapLine)
const double _MAP_GEODETIC_STEP = 500.0;
const double _MAP_RHUMB_STEP = 10000.0;
const int _MAP_MAX_LINE_POINTS = 2000;

/// Shape of a line as list of coordinates (start, intermediate points, end), like GCWMapLine of the map view:
/// orthodrome = geodetic line (great circle on the ellipsoid), otherwise loxodrome (rhumb line, constant bearing).
/// Returns the shape and the length in meters.
(List<LatLng>, double) _mapLineShape(LatLng start, LatLng end, bool orthodrome) {
  var ellipsoid = Ellipsoid.WGS84;
  double distance, bearing;
  double stepLength;
  LatLng Function(double) pointAt;

  if (orthodrome) {
    var distBear = distanceBearing(start, end, ellipsoid);
    distance = distBear.distance;
    bearing = distBear.bearingAToB;
    stepLength = _MAP_GEODETIC_STEP;
    pointAt = (double s) => projection(start, bearing, s, ellipsoid);
  } else {
    var rhumb = geographiclib.Rhumb(ellipsoid.a, ellipsoid.f);
    var inverse = rhumb.inverse(start.latitude, start.longitude, end.latitude, end.longitude);
    distance = inverse.s12;
    bearing = inverse.azi12.isNaN ? 0.0 : inverse.azi12;
    stepLength = _MAP_RHUMB_STEP;
    pointAt = (double s) {
      var direct = rhumb.direct(start.latitude, start.longitude, bearing, s);
      return LatLng(direct.lat2, direct.lon2.isNaN ? 0.0 : direct.lon2);
    };
  }

  // limit the number of points for very long lines
  if (distance / stepLength > _MAP_MAX_LINE_POINTS) stepLength = distance / _MAP_MAX_LINE_POINTS;

  var shape = <LatLng>[start];
  var steps = (distance / stepLength).floor();
  for (int i = 1; i < steps; i++) {
    shape.add(pointAt(stepLength * i));
  }
  shape.add(end);
  return (shape, distance);
}

void _mapDrawLine(Object? lat1, Object? lon1, Object? lat2, Object? lon2, Object? text, Object? measure,
    Object? textsize, Object? orthodrome) {
  if (!_mapSetTextSize(textsize)) return;
  if (_mapIsNotANumber(lat1) ||
      _mapIsNotANumber(lon1) ||
      _mapIsNotANumber(lat2) ||
      _mapIsNotANumber(lon2) ||
      _mapIsNotALabel(text) ||
      _mapIsNotANumber(measure) ||
      _mapIsNotANumber(orthodrome)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  double _lat1 = _mapToDouble(lat1);
  double _lon1 = _mapToDouble(lon1);
  double _lat2 = _mapToDouble(lat2);
  double _lon2 = _mapToDouble(lon2);
  if (_mapIsInvalidLatLon(_lat1, _lon1) || _mapIsInvalidLatLon(_lat2, _lon2)) return;

  // orthodrome != 0: geodetic line, orthodrome = 0: rhumb line; length on WGS84 along the line
  bool _orthodrome = (orthodrome as num) != 0;
  var (shape, length) = _mapLineShape(LatLng(_lat1, _lon1), LatLng(_lat2, _lon2), _orthodrome);
  _mapAddElement(GCWizardScriptMapElementType.LINE, shape, _mapToLabel(text),
      measure: (measure as num) != 0, length: length, orthodrome: _orthodrome);
}

void _mapDrawCircle(Object? lat, Object? lon, Object? radius, Object? text, Object? textsize) {
  if (!_mapSetTextSize(textsize)) return;
  if (_mapIsNotANumber(lat) || _mapIsNotANumber(lon) || _mapIsNotANumber(radius) || _mapIsNotALabel(text)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  double _lat = _mapToDouble(lat);
  double _lon = _mapToDouble(lon);
  double _radius = _mapToDouble(radius);
  if (_mapIsInvalidLatLon(_lat, _lon)) return;
  if (_radius < 0) {
    _handleError(_DATAOUTOFRANGE);
    return;
  }

  // the circle is stored as geodetic polygon (radius in meters), so it is drawn correctly on every zoom level
  LatLng center = LatLng(_lat, _lon);
  List<LatLng> polygon = [];
  for (int i = 0; i < _MAP_CIRCLE_SEGMENTS; i++) {
    polygon.add(projection(center, 360.0 / _MAP_CIRCLE_SEGMENTS * i, _radius, Ellipsoid.WGS84));
  }
  _mapAddElement(GCWizardScriptMapElementType.CIRCLE, polygon, _mapToLabel(text), center: center, radius: _radius);
}

/// MAPDRAWPOLYLINE(list, text, measure, textsize, orthodrome)
/// list: lat1, lon1, lat2, lon2, ... or a list of lists [lat, lon]
void _mapDrawPolyline(Object? list, Object? text, Object? measure, Object? textsize, Object? orthodrome) {
  if (!_mapSetTextSize(textsize)) return;
  if (_isNotAList(list)) {
    _handleError(_INVALIDLIST);
    return;
  }
  if (_mapIsNotALabel(text) || _mapIsNotANumber(measure) || _mapIsNotANumber(orthodrome)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }

  var values = <Object>[];
  for (var entry in (list as _GCWList)._contents) {
    if (entry is _GCWList) {
      if (entry.length() != 2) {
        _handleError(_DATAOUTOFRANGE);
        return;
      }
      values.addAll(entry._contents);
    } else {
      values.add(entry);
    }
  }
  if (values.length < 4 || values.length.isOdd) {
    _handleError(_DATAOUTOFRANGE);
    return;
  }

  var coordinates = <LatLng>[];
  for (int i = 0; i < values.length; i += 2) {
    if (_mapIsNotANumber(values[i]) || _mapIsNotANumber(values[i + 1])) {
      _handleError(_INVALIDTYPECAST);
      return;
    }
    double lat = _mapToDouble(values[i]);
    double lon = _mapToDouble(values[i + 1]);
    if (_mapIsInvalidLatLon(lat, lon)) return;
    coordinates.add(LatLng(lat, lon));
  }

  // every segment as orthodrome (orthodrome != 0) or loxodrome (orthodrome = 0); length along the segments
  bool _orthodrome = (orthodrome as num) != 0;
  double length = 0.0;
  var shape = <LatLng>[coordinates.first];
  for (int i = 0; i < coordinates.length - 1; i++) {
    var (segment, segmentLength) = _mapLineShape(coordinates[i], coordinates[i + 1], _orthodrome);
    shape.addAll(segment.skip(1));
    length += segmentLength;
  }
  _mapAddElement(GCWizardScriptMapElementType.POLYLINE, shape, _mapToLabel(text),
      measure: (measure as num) != 0, length: length, orthodrome: _orthodrome);
}

void _mapDrawText(Object? lat, Object? lon, Object? text, Object? textsize) {
  if (!_mapSetTextSize(textsize)) return;
  if (_mapIsNotANumber(lat) || _mapIsNotANumber(lon) || _mapIsNotALabel(text)) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  double _lat = _mapToDouble(lat);
  double _lon = _mapToDouble(lon);
  if (_mapIsInvalidLatLon(_lat, _lon)) return;

  _mapAddElement(GCWizardScriptMapElementType.TEXT, [LatLng(_lat, _lon)], _mapToLabel(text));
}

/// label text of a map element; a measured line gets its length in meters as (second) line
String _mapLabelText(GCWizardScriptMapElement element) {
  var lines = <String>[];
  if (element.label.isNotEmpty) lines.add(element.label);
  if ((element.type == GCWizardScriptMapElementType.LINE || element.type == GCWizardScriptMapElementType.POLYLINE) &&
      element.measure) {
    lines.add(element.length.round().toString() + ' m');
  }
  return lines.join('\n');
}

/// clears the virtual map (the drawing style and the graphic canvas are not changed)
void _mapDrawClear() {
  _state.graficOutput.mapElements = [];
}

double _mapWorldSize(int zoom) {
  return _MAP_TILE_SIZE * pow(2, zoom).toDouble();
}

double _mapLonToPixelX(double lon, int zoom) {
  return (lon + 180.0) / 360.0 * _mapWorldSize(zoom);
}

double _mapLatToPixelY(double lat, int zoom) {
  lat = max(-_MAP_MAX_LATITUDE, min(_MAP_MAX_LATITUDE, lat));
  double sinLat = sin(lat * pi / 180.0);
  return (0.5 - log((1 + sinLat) / (1 - sinLat)) / (4 * pi)) * _mapWorldSize(zoom);
}

String _mapFormat(double value) {
  return value.toStringAsFixed(2);
}

/// Returns the largest zoom level on which all coordinates fit on the canvas (with a small margin)
int _mapAutoZoom(List<LatLng> coordinates, int width, int height) {
  for (int zoom = _MAP_MAX_ZOOM; zoom > 0; zoom--) {
    double minX = double.infinity, maxX = double.negativeInfinity;
    double minY = double.infinity, maxY = double.negativeInfinity;
    for (LatLng coord in coordinates) {
      double x = _mapLonToPixelX(coord.longitude, zoom);
      double y = _mapLatToPixelY(coord.latitude, zoom);
      minX = min(minX, x);
      maxX = max(maxX, x);
      minY = min(minY, y);
      maxY = max(maxY, y);
    }
    if (maxX - minX <= width * 0.9 && maxY - minY <= height * 0.9) return zoom;
  }
  return 0;
}

void _mapDraw(Object? zoom) {
  if (zoom is! int) {
    _handleError(_INVALIDTYPECAST);
    return;
  }
  if (!_state.graficOutput.graphic ||
      _state.graficOutput.GCWizardSCriptScreenWidth <= 0 ||
      _state.graficOutput.GCWizardSCriptScreenHeight <= 0) {
    _handleError(_INVALIDSCREEN);
    return;
  }
  int _zoom = zoom;
  if (_zoom < 0 || _zoom > _MAP_MAX_ZOOM) {
    _handleError(_DATAOUTOFRANGE);
    return;
  }
  if (_state.graficOutput.mapElements.isEmpty) {
    _handleError(_MAPEMPTY);
    return;
  }

  _state.graphics.addAll(_mapBuildGraphicCommands(_state.graficOutput, _zoom));
}

/// Converts the virtual map into canvas commands.
/// zoom == 0 chooses the zoom level automatically so that all elements are visible.
List<String> _mapBuildGraphicCommands(GraphicState graphic, int zoom) {
  List<String> commands = [];
  int width = graphic.GCWizardSCriptScreenWidth;
  int height = graphic.GCWizardSCriptScreenHeight;

  List<LatLng> allCoordinates = [];
  for (var element in graphic.mapElements) {
    allCoordinates.addAll(element.coordinates);
  }
  if (zoom == 0) zoom = _mapAutoZoom(allCoordinates, width, height);

  // center of the map = center of the bounding box of all elements
  double minX = double.infinity, maxX = double.negativeInfinity;
  double minY = double.infinity, maxY = double.negativeInfinity;
  for (LatLng coord in allCoordinates) {
    double x = _mapLonToPixelX(coord.longitude, zoom);
    double y = _mapLatToPixelY(coord.latitude, zoom);
    minX = min(minX, x);
    maxX = max(maxX, x);
    minY = min(minY, y);
    maxY = max(maxY, y);
  }
  double originX = (minX + maxX) / 2 - width / 2;
  double originY = (minY + maxY) / 2 - height / 2;

  // background tiles: MAPTILE z x y canvasX canvasY
  int tileCount = pow(2, zoom).toInt();
  int firstTileX = (originX / _MAP_TILE_SIZE).floor();
  int lastTileX = ((originX + width - 1) / _MAP_TILE_SIZE).floor();
  int firstTileY = max(0, (originY / _MAP_TILE_SIZE).floor());
  int lastTileY = min(tileCount - 1, ((originY + height - 1) / _MAP_TILE_SIZE).floor());
  for (int tileY = firstTileY; tileY <= lastTileY; tileY++) {
    for (int tileX = firstTileX; tileX <= lastTileX; tileX++) {
      commands.add('MAPTILE ' +
          zoom.toString() +
          ' ' +
          (tileX % tileCount).toString() +
          ' ' +
          tileY.toString() +
          ' ' +
          _mapFormat(tileX * _MAP_TILE_SIZE - originX) +
          ' ' +
          _mapFormat(tileY * _MAP_TILE_SIZE - originY));
    }
  }

  String toCanvas(LatLng coord) {
    return _mapFormat(_mapLonToPixelX(coord.longitude, zoom) - originX) +
        ' ' +
        _mapFormat(_mapLatToPixelY(coord.latitude, zoom) - originY);
  }

  // map elements, each one with the style that was active when it was created
  for (var element in graphic.mapElements) {
    commands.add('COLOR ' + element.color);
    commands.add('STROKE ' + element.stroke);
    switch (element.type) {
      case GCWizardScriptMapElementType.POINT:
        if (element.symbol == 2) {
          // MAPIMAGE index x y size: image of the symbol list centered at x, y, scaled to the height size
          commands.add('MAPIMAGE ' +
              element.label +
              ' ' +
              toCanvas(element.coordinates.first) +
              ' ' +
              _mapFormat(element.textSize));
          break;
        }
        if (element.symbol == 1) {
          // MAPSYMBOL text x y size: text centered at x, y
          commands.add('MAPSYMBOL ' +
              element.label.replaceAll(' ', '⟳') +
              ' ' +
              toCanvas(element.coordinates.first) +
              ' ' +
              _mapFormat(element.textSize));
          break;
        }
        commands.add('FILL 1');
        double radius = max(_MAP_POINT_MIN_RADIUS, double.tryParse(element.stroke) ?? 1.0);
        commands.add('CIRCLE ' + toCanvas(element.coordinates.first) + ' ' + _mapFormat(radius));
        break;
      case GCWizardScriptMapElementType.LINE:
      case GCWizardScriptMapElementType.POLYLINE:
        for (int i = 0; i < element.coordinates.length - 1; i++) {
          commands.add('LINE ' + toCanvas(element.coordinates[i]) + ' ' + toCanvas(element.coordinates[i + 1]));
        }
        break;
      case GCWizardScriptMapElementType.CIRCLE:
        commands.add('FILL ' + element.fill);
        commands.add('POLYGON ' + element.coordinates.map(toCanvas).join(' '));
        break;
      case GCWizardScriptMapElementType.TEXT: // only a label, drawn below
        break;
    }
  }

  // labels are drawn after all elements, so they are not covered by other elements
  for (var element in graphic.mapElements) {
    if (element.symbol != 0) continue; // the label is the symbol itself
    var labelText = _mapLabelText(element);
    if (labelText.isEmpty) continue;
    var labelLines = '\n'.allMatches(labelText).length + 1;

    double x, y;
    switch (element.type) {
      case GCWizardScriptMapElementType.POINT: // right of the point
        double radius = max(_MAP_POINT_MIN_RADIUS, double.tryParse(element.stroke) ?? 1.0);
        x = _mapLonToPixelX(element.coordinates.first.longitude, zoom) - originX + radius + 3;
        y = _mapLatToPixelY(element.coordinates.first.latitude, zoom) - originY - element.textSize / 2;
        break;
      case GCWizardScriptMapElementType.LINE: // above the middle of the line
      case GCWizardScriptMapElementType.POLYLINE: // above the middle of the middle segment
        var segment = (element.coordinates.length - 2) ~/ 2;
        x = (_mapLonToPixelX(element.coordinates[segment].longitude, zoom) +
                    _mapLonToPixelX(element.coordinates[segment + 1].longitude, zoom)) /
                2 -
            originX +
            3;
        y = (_mapLatToPixelY(element.coordinates[segment].latitude, zoom) +
                    _mapLatToPixelY(element.coordinates[segment + 1].latitude, zoom)) /
                2 -
            originY -
            element.textSize * 1.2 * labelLines -
            3;
        break;
      case GCWizardScriptMapElementType.TEXT: // starts at the coordinate, vertically centered
        x = _mapLonToPixelX(element.coordinates.first.longitude, zoom) - originX;
        y = _mapLatToPixelY(element.coordinates.first.latitude, zoom) - originY - element.textSize / 2;
        break;
      case GCWizardScriptMapElementType.CIRCLE: // at the center of the circle
        x = _mapLonToPixelX(element.center!.longitude, zoom) - originX + 3;
        y = _mapLatToPixelY(element.center!.latitude, zoom) - originY - element.textSize / 2;
        break;
    }
    commands.add('COLOR ' + element.color);
    commands.add('TEXT ' +
        labelText.replaceAll(' ', '⟳') +
        ' ' +
        _mapFormat(x) +
        ' ' +
        _mapFormat(y) +
        ' ' +
        _mapFormat(element.textSize));
  }

  // required attribution for OSM tiles
  commands.add('MAPATTRIBUTION');

  // restore the current drawing style for following graphic commands
  commands.add('COLOR ' + graphic.currentColor);
  commands.add('STROKE ' + graphic.currentStroke);
  commands.add('FILL ' + graphic.currentFill);

  return commands;
}
