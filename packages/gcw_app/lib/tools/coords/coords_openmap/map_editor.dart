/// Die Karte über die ganze Seite: Punkte setzen, verschieben und verbinden.
library;

import 'dart:async';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../platform/map/map_surface.dart';
import '../../../src/l10n.dart';
import '../../../src/location_port.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_map.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/tool_view.dart';
import 'details.dart';
import 'lengths.dart';
import 'dialogs.dart';

/// Öffnet die Karte. Erst dann lädt sie Kacheln: Vorher erfährt kein fremder
/// Server etwas über die Koordinaten. [onChanged] meldet jede Änderung an
/// [drawing].
Future<void> showMapEditor(
  BuildContext context, {
  required ToolViewController controller,
  required MapDrawing drawing,
  required VoidCallback onChanged,
}) => showDialog<void>(
  context: context,
  builder: (_) => Dialog.fullscreen(
    child: ScaffoldMessenger(child: _MapEditor(controller, drawing, onChanged)),
  ),
);

/// Ab dieser Zahl verdecken Beschriftungen die Karte.
const _maxLabels = 60;

class _MapEditor extends StatefulWidget {
  const _MapEditor(this.controller, this.drawing, this.onChanged);

  final ToolViewController controller;
  final MapDrawing drawing;
  final VoidCallback onChanged;

  @override
  State<_MapEditor> createState() => _MapEditorState();
}

class _MapEditorState extends State<_MapEditor> {
  final _surface = MapSurfaceController();

  /// Berechnete Linien und Kreise. Beim Ziehen ändern sich nur wenige.
  final _paths = Map<Object, List<Coordinate>>.identity();

  /// Die Linie, die gerade entsteht. Sie steht erst in der Karte, wenn sie
  /// zwei Punkte hat.
  DrawnLine? _line;

  StreamSubscription<LocationReading>? _readings;
  LocationReading? _own;

  MapDrawing get _drawing => widget.drawing;
  ToolViewController get _c => widget.controller;
  String get _locale => _c.locale;
  String _t(String name) => openmapText(_locale, name);

  @override
  void dispose() {
    _readings?.cancel();
    super.dispose();
  }

  void _changed() {
    _paths.clear();
    setState(() {});
    widget.onChanged();
  }

  DrawnPoint _addPoint(Coordinate coordinate) {
    final point = DrawnPoint(
      coordinate,
      color: colorForPoint(_drawing.points.length),
    );
    _drawing.points.add(point);
    return point;
  }

  /// Neuer Punkt in der Mitte der Karte; auch ohne langes Drücken erreichbar.
  Future<void> _newPoint() async {
    final point = DrawnPoint(
      _surface.center?.call() ?? const Coordinate(0, 0),
      color: colorForPoint(_drawing.points.length),
    );
    final done = await editPoint(
      context,
      locale: _locale,
      clipboard: _c.clipboard,
      format: _c.coordinateFormat,
      ellipsoid: _c.ellipsoid,
      lengthUnit: _c.lengthUnit,
      point: point,
      isNew: true,
    );
    if (!done || !mounted) return;
    _drawing.points.add(point);
    _changed();
    _surface.moveTo?.call(point.coordinate);
  }

  void _move(DrawnPoint point, Coordinate coordinate, {required bool done}) {
    point.coordinate = coordinate;
    _paths.remove(point);
    for (final line in _drawing.lines) {
      if (line.points.contains(point)) _paths.remove(line);
    }
    setState(() {});
    if (done) widget.onChanged();
  }

  void _startLine([DrawnPoint? from]) =>
      setState(() => _line = DrawnLine([?from]));

  void _extend(DrawnPoint point) {
    final line = _line!;
    if (line.points.isNotEmpty && identical(line.points.last, point)) return;
    line.points.add(point);
    if (line.points.length == 2) _drawing.lines.add(line);
    _changed();
  }

  Future<void> _tapPoint(DrawnPoint point) async {
    if (_line != null) return _extend(point);
    final action = await showPointDetails(
      context,
      drawing: _drawing,
      point: point,
      locale: _locale,
      format: _c.coordinateFormat,
      ellipsoid: _c.ellipsoid,
      lengthUnit: _c.lengthUnit,
    );
    if (!mounted) return;
    switch (action) {
      case PointAction.edit:
        final done = await editPoint(
          context,
          locale: _locale,
          clipboard: _c.clipboard,
          format: _c.coordinateFormat,
          ellipsoid: _c.ellipsoid,
          lengthUnit: _c.lengthUnit,
          point: point,
        );
        if (done && mounted) _changed();
      case PointAction.line:
        _startLine(point);
      case PointAction.copy:
        await copyResultText(
          context,
          _locale,
          _c.clipboard,
          coordinateText(point, _c.coordinateFormat, _c.ellipsoid),
        );
      case PointAction.delete:
        _drawing.removePoint(point);
        _changed();
      case null:
        break;
    }
  }

  Future<void> _tapLine(DrawnLine line) async {
    if (_line != null) return;
    final action = await showLineDetails(
      context,
      drawing: _drawing,
      line: line,
      locale: _locale,
      ellipsoid: _c.ellipsoid,
      lengthUnit: _c.lengthUnit,
    );
    if (!mounted) return;
    switch (action) {
      case LineAction.edit:
        if (await editLine(context, locale: _locale, line: line) && mounted) {
          _changed();
        }
      case LineAction.delete:
        if (await deleteLine(context, _locale, _drawing, line) && mounted) {
          _changed();
        }
      case null:
        break;
    }
  }

  void _toggleLocation() {
    if (_readings != null) {
      _readings!.cancel();
      return setState(() => _readings = _own = null);
    }
    setState(() {
      _readings = _c.location.readings().listen(
        (reading) {
          if (_own == null) _surface.moveTo?.call(reading.point);
          setState(() => _own = reading);
        },
        onError: (Object error) {
          _say(
            _t(
              'location_${error is LocationException ? error.problem.name : LocationProblem.failed.name}',
            ),
          );
          setState(() => _readings = _own = null);
        },
        cancelOnError: true,
      );
    });
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _deleteAll() async {
    final sure = await ask(
      context,
      locale: _locale,
      text: 'delete_all_question',
      actions: {'delete': true},
    );
    if (sure == null || !mounted) return;
    _drawing.points.clear();
    _drawing.lines.clear();
    _line = null;
    _changed();
  }

  void _merge() {
    final count = _drawing.mergeClose();
    if (count > 0) _changed();
    _say(_t('merged').replaceAll('{n}', '$count'));
  }

  void _showPoints(bool visible) {
    for (final point in _drawing.points) {
      point.visible = visible;
    }
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final anyVisible = _drawing.points.any((point) => point.visible);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('map.close'),
          tooltip: tr(_locale, 'map.close'),
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        title: Text(tr(_locale, 'tool.coords_openmap')),
        actions: [
          PopupMenuButton<VoidCallback>(
            key: const ValueKey('coords_openmap.map_menu'),
            tooltip: _t('more'),
            enabled: _drawing.points.isNotEmpty,
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              for (final (name, action) in [
                (
                  anyVisible ? 'hide_points' : 'show_points',
                  () => _showPoints(!anyVisible),
                ),
                ('merge', _merge),
                ('delete_all', _deleteAll),
              ])
                PopupMenuItem(
                  key: ValueKey('coords_openmap.$name'),
                  value: action,
                  child: Text(_t(name)),
                ),
            ],
          ),
        ],
      ),
      body: GcwMapFrame(
        controller: _surface,
        locale: _locale,
        openUrl: _c.map.openUrl,
        buttons: [
          IconButton.filledTonal(
            key: const ValueKey('coords_openmap.location'),
            tooltip: _t('location'),
            isSelected: _readings != null,
            icon: const Icon(Icons.my_location),
            onPressed: _toggleLocation,
          ),
        ],
        child: _c.map.surface.build(
          controller: _surface,
          markers: _markers(),
          paths: _mapPaths(),
          onTap: _line == null ? null : (at) => _extend(_addPoint(at)),
          onLongPress: (at) {
            final point = _addPoint(at);
            _line == null ? _changed() : _extend(point);
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space8),
          child: _line == null ? _toolbar() : _lineBar(),
        ),
      ),
    );
  }

  Widget _toolbar() => Wrap(
    alignment: WrapAlignment.center,
    spacing: GcwMetrics.space8,
    children: [
      FilledButton.tonalIcon(
        key: const ValueKey('coords_openmap.point_add'),
        onPressed: _newPoint,
        icon: const Icon(Icons.add_location_alt),
        label: Text(_t('point_add')),
      ),
      FilledButton.tonalIcon(
        key: const ValueKey('coords_openmap.line_add'),
        onPressed: _startLine,
        icon: const Icon(Icons.timeline),
        label: Text(_t('line_add')),
      ),
    ],
  );

  Widget _lineBar() => Row(
    spacing: GcwMetrics.space8,
    children: [
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            _line!.points.length < 2
                ? _t('line_hint')
                : '${_t('line_hint')} ${lengthText(_line!.length(_c.ellipsoid), _c.lengthUnit)}',
          ),
        ),
      ),
      FilledButton(
        key: const ValueKey('coords_openmap.line_done'),
        onPressed: () => setState(() => _line = null),
        child: Text(_t('done')),
      ),
    ],
  );

  List<MapMarker> _markers() {
    final shown = [
      for (final (i, point) in _drawing.points.indexed)
        if (point.visible || _line != null) (i, point),
    ];
    return [
      if (_own case (:final point, accuracy: _))
        MapMarker(
          coordinate: point,
          size: const Size.square(GcwMetrics.space24),
          centered: true,
          child: Tooltip(
            message: _t('location'),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: GcwMapColors.location,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: GcwMapColors.outline, width: 3),
                ),
              ),
            ),
          ),
        ),
      for (final (i, point) in shown)
        MapMarker(
          key: ObjectKey(point),
          coordinate: point.coordinate,
          size: shown.length > _maxLabels || point.name.isEmpty
              ? const Size(GcwMetrics.minTap, GcwMetrics.minTap)
              : const Size(140, 72),
          onMove: point.movable && _line == null
              ? (at, {required done}) => _move(point, at, done: done)
              : null,
          child: _pin(i, point, label: shown.length <= _maxLabels),
        ),
    ];
  }

  Widget _pin(int index, DrawnPoint point, {required bool label}) {
    final color = colorOf(point.color);
    return Semantics(
      button: true,
      label: pointTitle(_drawing, point, _locale),
      excludeSemantics: true,
      onTap: () => _tapPoint(point),
      child: GestureDetector(
        key: ValueKey('coords_openmap.pin.$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _tapPoint(point),
        // Sonst setzt die Karte hier noch einen Punkt.
        onLongPress: () => _tapPoint(point),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (label && point.name.isNotEmpty)
              Flexible(child: GcwMapLabel(point.name, color: color)),
            GcwMapPin(color: color),
          ],
        ),
      ),
    );
  }

  List<MapPath> _mapPaths() => [
    if (_own case (:final point, :final accuracy) when accuracy > 0)
      MapPath(circlePath(point, accuracy), color: GcwMapColors.location),
    for (final point in _drawing.points)
      if (point.radius case final radius?)
        MapPath(
          _paths[point] ??= circlePath(point.coordinate, radius, _c.ellipsoid),
          color: colorOf(point.shownCircleColor),
        ),
    for (final line in _drawing.lines)
      MapPath(
        _paths[line] ??= line.path(_c.ellipsoid),
        color: colorOf(line.color),
        onTap: () => _tapLine(line),
      ),
  ];
}
