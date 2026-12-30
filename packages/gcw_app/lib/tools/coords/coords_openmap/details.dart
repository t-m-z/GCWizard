/// Angaben zu einem Punkt oder einer Linie, darunter was man damit tun kann.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/tokens.dart';
import 'dialogs.dart';

enum PointAction {
  edit(Icons.edit),
  line(Icons.timeline),
  copy(Icons.copy),
  delete(Icons.delete);

  const PointAction(this.icon);
  final IconData icon;
}

enum LineAction {
  edit(Icons.edit),
  delete(Icons.delete);

  const LineAction(this.icon);
  final IconData icon;
}

/// Name oder Nummer.
String pointTitle(MapDrawing drawing, DrawnPoint point, String locale) =>
    point.name.isNotEmpty
    ? point.name
    : '${openmapText(locale, 'point')} ${drawing.points.indexOf(point) + 1}';

String lengthText(double meters) => meters < 1000
    ? '${meters.toStringAsFixed(2)} m'
    : '${(meters / 1000).toStringAsFixed(3)} km';

String _bearing(double degrees) => '${degrees.toStringAsFixed(2)}°';

Future<PointAction?> showPointDetails(
  BuildContext context, {
  required MapDrawing drawing,
  required DrawnPoint point,
  required String locale,
  required CoordinateFormatInfo? format,
  required Ellipsoid ellipsoid,
}) => _show(
  context,
  locale: locale,
  title: pointTitle(drawing, point, locale),
  lines: [
    coordinateText(point, format, ellipsoid),
    if (point.radius case final radius?)
      '${openmapText(locale, 'radius')}: ${lengthText(radius)}',
  ],
  actions: PointAction.values,
  icon: (action) => action.icon,
);

/// So viele Abschnitte zeigt eine Linie; eine Aufzeichnung hat Tausende.
const _maxSections = 100;

Future<LineAction?> showLineDetails(
  BuildContext context, {
  required MapDrawing drawing,
  required DrawnLine line,
  required String locale,
  required Ellipsoid ellipsoid,
}) {
  final sections = line.sections(ellipsoid);
  final total = sections.fold(0.0, (sum, section) => sum + section.distance);
  return _show(
    context,
    locale: locale,
    title:
        '${openmapText(locale, 'line')} ${drawing.lines.indexOf(line) + 1}'
        ' · ${lengthText(total)}',
    lines: [
      for (final (i, section) in sections.take(_maxSections).indexed)
        '${pointTitle(drawing, line.points[i], locale)} → '
            '${pointTitle(drawing, line.points[i + 1], locale)}: '
            '${lengthText(section.distance)}, '
            '${_bearing(section.bearingAToB)} '
            '(← ${_bearing(section.bearingBToA)})',
      if (sections.length > _maxSections) '…',
    ],
    actions: LineAction.values,
    icon: (action) => action.icon,
  );
}

Future<T?> _show<T extends Enum>(
  BuildContext context, {
  required String locale,
  required String title,
  required List<String> lines,
  required List<T> actions,
  required IconData Function(T action) icon,
}) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: GcwMetrics.space16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: GcwMetrics.space4,
                children: [
                  Text(title, style: Theme.of(sheet).textTheme.titleLarge),
                  for (final line in lines) SelectableText(line),
                ],
              ),
            ),
          ),
          for (final action in actions)
            ListTile(
              key: ValueKey('coords_openmap.action.${action.name}'),
              leading: Icon(icon(action)),
              title: Text(openmapText(locale, 'action_${action.name}')),
              onTap: () => Navigator.of(sheet).pop(action),
            ),
        ],
      ),
    ),
  ),
);

/// Löscht [line], auf Wunsch mit ihren Punkten; `false` = abgebrochen.
Future<bool> deleteLine(
  BuildContext context,
  String locale,
  MapDrawing drawing,
  DrawnLine line,
) async {
  final withPoints = await ask(
    context,
    locale: locale,
    text: 'delete_line_question',
    actions: {'keep_points': false, 'delete_points': true},
  );
  if (withPoints == null) return false;
  drawing.removeLine(line, withPoints: withPoints);
  return true;
}
