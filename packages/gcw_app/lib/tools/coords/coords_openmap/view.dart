/// View des Tools `coords_openmap` (`CustomBody`, ADR-0047/0051): Listen der
/// Punkte und Linien, die Karte über die ganze Seite, Einfügen und Speichern.
library;

import 'dart:async';
import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/file_problem.dart';
import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/tool_view.dart';
import 'details.dart';
import 'lengths.dart';
import 'dialogs.dart';
import 'map_editor.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const CoordsOpenmapView();

final class CoordsOpenmapView extends ToolViewBuilder {
  const CoordsOpenmapView();

  @override
  Widget? build(BuildContext context, ToolViewController c) =>
      _Page(key: const ValueKey('view.coords_openmap'), controller: c);

  /// Die Listen der Eingabe zeigen schon alles.
  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) => const SizedBox.shrink();

  @override
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) {
    final drawing = readMap('${values['content'] ?? ''}');
    if (drawing == null) return null;
    return TabPreview(
      title,
      subtitle: '${drawing.points.length} · ${drawing.lines.length}',
      lines: [
        for (final point in drawing.points.take(3))
          point.name.isEmpty ? coordinateText(point) : point.name,
      ],
    );
  }
}

/// Alles, was man einfügen kann. `null`, wenn der Text nichts davon ist.
MapDrawing? readMap(String text) =>
    readDrawingText(text) ??
    readDrawnCoordinates(text, catalogs.coordinateFormats);

/// Der Text einer Karte; eine leere ist ein leerer Text.
String _textOf(MapDrawing drawing) =>
    drawing.isEmpty ? '' : writeDrawing(drawing);

/// So viele Einträge zeigt eine Liste zuerst.
const _listStart = 50;

class _Page extends StatefulWidget {
  const _Page({super.key, required this.controller});

  final ToolViewController controller;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  /// Die gespeicherte Karte des Nutzers; `null`, bis sie gelesen ist. Eine
  /// Karte aus einem Link steht nur im Tab, bis er sie speichert.
  String? _saved;
  bool _failed = false;
  Future<void> _last = Future.value();

  bool _allPoints = false, _allLines = false;

  /// Zuletzt gelesener Text und seine Karte.
  (String, MapDrawing?)? _read;

  ToolViewController get _c => widget.controller;
  String get _locale => _c.locale;
  String get _content => '${_c.values['content'] ?? ''}';
  String _t(String name) => openmapText(_locale, name);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<String> _stored() async => switch (await _c.data.read()) {
    null => '',
    final data => _textOf(
      readDrawing(data) ?? (throw const FormatException('coords_openmap')),
    ),
  };

  Future<void> _load() async {
    try {
      final saved = await _stored();
      if (!mounted) return;
      setState(() => _saved = saved);
      if (_content.trim().isEmpty && saved.isNotEmpty) _set(saved);
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _set(String text) => _c.setValue('content', text);

  MapDrawing? _parse(String text) {
    if (_read case (final known, final drawing) when known == text) {
      return drawing;
    }
    final drawing = text.trim().isEmpty ? MapDrawing() : readMap(text);
    _read = (text, drawing);
    return drawing;
  }

  /// Eine Karte zum Bearbeiten; [_read] bleibt unverändert.
  MapDrawing get _drawing {
    final text = _content;
    return (text.trim().isEmpty ? null : readMap(text)) ?? MapDrawing();
  }

  bool get _isSaved {
    final drawing = _parse(_content);
    return _saved != null && drawing != null && _textOf(drawing) == _saved;
  }

  /// Übernimmt [drawing] ins Feld und, wenn es die eigene Karte ist, auch in
  /// den Speicher.
  void _store(MapDrawing drawing, {bool own = false}) {
    final mine = own || _isSaved;
    final text = _textOf(drawing);
    final before = _saved;
    if (mine) _saved = text;
    _set(text);
    setState(() {});
    if (mine) unawaited(_write(own ? null : before, text));
  }

  /// Steht im Speicher nicht mehr [before], hat ein anderer Tab die Karte
  /// geändert. Dann bleibt sie so, und diese gilt als ungespeichert.
  Future<void> _write(String? before, String text) {
    return _last = _last.then((_) async {
      try {
        if (before != null) {
          final now = await _stored();
          if (now != before) {
            if (mounted) setState(() => _saved = now);
            return;
          }
        }
        await _c.data.write(jsonDecode(text.isEmpty ? _empty : text) as Object);
        if (mounted && _failed) setState(() => _failed = false);
      } on Object {
        // Gemeldet wird es auf der Seite; die Karte selbst steht im Tab.
        if (mounted) setState(() => _failed = true);
      }
    });
  }

  static final _empty = writeDrawing(MapDrawing());

  void _change(void Function(MapDrawing drawing) change) {
    final drawing = _drawing;
    change(drawing);
    _store(drawing);
  }

  void _say(String text, [VoidCallback? undo]) {
    ScaffoldMessenger.maybeOf(context)
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: undo == null
              ? null
              : SnackBarAction(label: _t('undo'), onPressed: undo),
        ),
      );
  }

  /// Löscht mit der Möglichkeit, es zurückzunehmen.
  void _delete(void Function(MapDrawing drawing) change) {
    final before = _drawing;
    _change(change);
    _say(_t('deleted'), () {
      if (mounted) _store(before);
    });
  }

  void _add(MapDrawing added) {
    _change((drawing) => drawing.addAll(added));
    _say(
      _t('added')
          .replaceAll('{n}', '${added.points.length}')
          .replaceAll('{m}', '${added.lines.length}'),
    );
  }

  Future<void> _openMap() {
    final drawing = _drawing;
    return showMapEditor(
      context,
      controller: _c,
      drawing: drawing,
      onChanged: () {
        if (mounted) _store(drawing);
      },
    );
  }

  Future<void> _paste() async {
    final text = await askMapText(
      context,
      locale: _locale,
      check: (text) => readMap(text)?.isEmpty ?? true
          ? tr(_locale, 'error_coords_openmap_data')
          : null,
    );
    if (text != null && mounted) _add(readMap(text)!);
  }

  Future<void> _openFile() async {
    try {
      final file = await _c.filePicker.pick(extensions: drawingExtensions);
      if (file == null || !mounted) return;
      final drawing = readDrawingFile(file);
      if (drawing == null || drawing.isEmpty) {
        return _say(tr(_locale, 'error_coords_openmap_file'));
      }
      _add(drawing);
    } on Object catch (error, stack) {
      if (mounted) {
        reportFileProblem(
          context,
          tr(_locale, 'error_coords_openmap_file'),
          error,
          stack,
        );
      }
    }
  }

  Future<void> _export(String extension) async {
    final drawing = _drawing;
    final text = switch (extension) {
      'gpx' => writeGpx(drawing, title: 'GC Wizard'),
      'kml' => writeKml(drawing),
      'geojson' => writeGeoJson(drawing),
      _ => writeDrawing(drawing),
    };
    try {
      await _c.saveFile!(
        FileValue(
          'gcw_map.$extension',
          utf8.encode(text),
          mime: switch (extension) {
            'gpx' => 'application/gpx+xml',
            'kml' => 'application/vnd.google-earth.kml+xml',
            'geojson' => 'application/geo+json',
            _ => 'application/json',
          },
        ),
      );
    } on Object catch (error, stack) {
      if (mounted) {
        reportFileProblem(context, _t('export_failed'), error, stack);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawing = _parse(_content);
    return Column(
      key: const ValueKey('field:content'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GcwMetrics.space8,
      children: [
        if (_failed)
          Text(
            _t('storage_failed'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (drawing == null) ...[
          _c.field('content'),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const ValueKey('coords_openmap.reset'),
              onPressed: () => _set(_saved ?? ''),
              child: Text(_t('open_saved')),
            ),
          ),
        ] else ...[
          if (_saved != null && !drawing.isEmpty && !_isSaved) _foreign(),
          _actions(drawing),
          if (drawing.isEmpty) Text(_t('none')),
          if (drawing.points.isNotEmpty)
            ..._list(
              'points',
              drawing.points,
              (i) => _pointTile(drawing, i),
              all: _allPoints,
              onAll: () => setState(() => _allPoints = true),
            ),
          if (drawing.lines.isNotEmpty)
            ..._list(
              'lines',
              drawing.lines,
              (i) => _lineTile(drawing, i),
              all: _allLines,
              onAll: () => setState(() => _allLines = true),
            ),
        ],
      ],
    );
  }

  /// Hinweis auf eine Karte, die nicht die gespeicherte ist.
  Widget _foreign() => Card(
    key: const ValueKey('coords_openmap.foreign'),
    margin: EdgeInsets.zero,
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t('foreign')),
          Wrap(
            children: [
              if (_saved!.isEmpty)
                TextButton(
                  key: const ValueKey('coords_openmap.keep'),
                  onPressed: () => _store(_drawing, own: true),
                  child: Text(_t('keep')),
                )
              else ...[
                TextButton(
                  key: const ValueKey('coords_openmap.keep'),
                  onPressed: () =>
                      _store(readMap(_saved!)!..addAll(_drawing), own: true),
                  child: Text(_t('add_to_saved')),
                ),
                TextButton(
                  key: const ValueKey('coords_openmap.replace'),
                  onPressed: _replace,
                  child: Text(_t('replace_saved')),
                ),
                TextButton(
                  key: const ValueKey('coords_openmap.reset'),
                  onPressed: () => _set(_saved!),
                  child: Text(_t('open_saved')),
                ),
              ],
            ],
          ),
        ],
      ),
    ),
  );

  Future<void> _replace() async {
    final sure = await ask(
      context,
      locale: _locale,
      text: 'replace_question',
      actions: {'replace': true},
    );
    if (sure != null && mounted) _store(_drawing, own: true);
  }

  Widget _actions(MapDrawing drawing) => Wrap(
    spacing: GcwMetrics.space8,
    runSpacing: GcwMetrics.space8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      FilledButton.icon(
        key: const ValueKey('coords_openmap.open'),
        onPressed: _openMap,
        icon: const Icon(Icons.map),
        label: Text(_t('open')),
      ),
      FilledButton.tonalIcon(
        key: const ValueKey('coords_openmap.paste'),
        onPressed: _paste,
        icon: const Icon(Icons.content_paste),
        label: Text(_t('paste')),
      ),
      if (_c.filePicker.isWired)
        FilledButton.tonalIcon(
          key: const ValueKey('coords_openmap.file'),
          onPressed: _openFile,
          icon: const Icon(Icons.file_open),
          label: Text(_t('file')),
        ),
      if (_c.saveFile != null && !drawing.isEmpty)
        PopupMenuButton<String>(
          key: const ValueKey('coords_openmap.export'),
          tooltip: _t('export'),
          icon: const Icon(Icons.save_alt),
          onSelected: _export,
          itemBuilder: (context) => [
            for (final (extension, name) in const [
              ('gpx', 'GPX'),
              ('kml', 'KML'),
              ('geojson', 'GeoJSON'),
              ('json', 'JSON (GC Wizard)'),
            ])
              PopupMenuItem(value: extension, child: Text(name)),
          ],
        ),
    ],
  );

  List<Widget> _list(
    String title,
    List<Object> items,
    Widget Function(int index) tile, {
    required bool all,
    required VoidCallback onAll,
  }) => [
    Text(
      '${_t(title)} (${items.length})',
      style: Theme.of(context).textTheme.titleMedium,
    ),
    for (var i = 0; i < items.length && (all || i < _listStart); i++) tile(i),
    if (!all && items.length > _listStart)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          key: ValueKey('coords_openmap.all_$title'),
          onPressed: onAll,
          child: Text(_t('show_all').replaceAll('{n}', '${items.length}')),
        ),
      ),
  ];

  Widget _pointTile(MapDrawing drawing, int index) {
    final point = drawing.points[index];
    final coordinate = coordinateText(point, _c.coordinateFormat, _c.ellipsoid);
    return ListTile(
      key: ValueKey('coords_openmap.point.$index'),
      contentPadding: EdgeInsets.zero,
      leading: _Dot(color: colorOf(point.color), icon: Icons.location_on),
      title: Text(pointTitle(drawing, point, _locale)),
      subtitle: Text(
        [
          coordinate,
          if (point.radius case final radius?)
            '${_t('radius')}: ${lengthText(radius, _c.lengthUnit)}',
          if (!point.visible) _t('hidden'),
        ].join('\n'),
      ),
      onTap: () => _editPoint(index),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: _t('action_copy'),
            icon: const Icon(Icons.copy),
            onPressed: () =>
                copyResultText(context, _locale, _c.clipboard, coordinate),
          ),
          IconButton(
            key: ValueKey('coords_openmap.point.$index.delete'),
            tooltip: _t('delete'),
            icon: const Icon(Icons.delete),
            onPressed: () => _delete(
              (drawing) => drawing.removePoint(drawing.points[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lineTile(MapDrawing drawing, int index) {
    final line = drawing.lines[index];
    return ListTile(
      key: ValueKey('coords_openmap.line.$index'),
      contentPadding: EdgeInsets.zero,
      leading: _Dot(color: colorOf(line.color), icon: Icons.timeline),
      title: Text('${_t('line')} ${index + 1}'),
      subtitle: Text(
        '${lengthText(line.length(_c.ellipsoid), _c.lengthUnit)}\n'
        '${_t('sections').replaceAll('{n}', '${line.points.length - 1}')}',
      ),
      onTap: () => _editLine(index),
      trailing: IconButton(
        key: ValueKey('coords_openmap.line.$index.delete'),
        tooltip: _t('delete'),
        icon: const Icon(Icons.delete),
        onPressed: () async {
          final changed = _drawing;
          if (await deleteLine(
                context,
                _locale,
                changed,
                changed.lines[index],
              ) &&
              mounted) {
            _store(changed);
          }
        },
      ),
    );
  }

  Future<void> _editPoint(int index) async {
    final drawing = _drawing;
    final done = await editPoint(
      context,
      locale: _locale,
      clipboard: _c.clipboard,
      format: _c.coordinateFormat,
      ellipsoid: _c.ellipsoid,
      lengthUnit: _c.lengthUnit,
      point: drawing.points[index],
    );
    if (done && mounted) _store(drawing);
  }

  Future<void> _editLine(int index) async {
    final drawing = _drawing;
    final done = await editLine(
      context,
      locale: _locale,
      line: drawing.lines[index],
    );
    if (done && mounted) _store(drawing);
  }
}

/// Symbol in der Farbe des Eintrags; der Rand hält helle Farben sichtbar.
class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: Theme.of(context).colorScheme.outline,
    radius: 17,
    child: CircleAvatar(
      backgroundColor: color,
      radius: 16,
      child: Icon(
        icon,
        size: 18,
        color: color.computeLuminance() > 0.4 ? Colors.black : Colors.white,
      ),
    ),
  );
}
