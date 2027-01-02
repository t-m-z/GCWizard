/// Dialoge der Kartenansicht: Punkt und Linie bearbeiten, Rückfragen.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/fields/field_renderer.dart';
import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/tool_form.dart';
import '../../../src/ui_kit/gcw_choice.dart';
import 'lengths.dart';

String openmapText(String locale, String name) =>
    tr(locale, 'coords_openmap.$name');

Color colorOf(int rgb) => Color(0xFF000000 | rgb);

String hexOf(int rgb) =>
    '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Das Format des Punkts, sonst [standard] aus den Einstellungen.
CoordinateFormatInfo formatOf(
  DrawnPoint point,
  CoordinateFormatInfo? standard,
) => point.format == standard?.key
    ? standard ?? catalogs.defaultFormat!
    : coordinateFormatByKey(point.format ?? '') ??
          standard ??
          catalogs.defaultFormat!;

String coordinateText(
  DrawnPoint point, [
  CoordinateFormatInfo? standard,
  Ellipsoid ellipsoid = Ellipsoid.wgs84,
]) {
  final format = formatOf(point, standard);
  return format.format(point.coordinate, format.options(null, ellipsoid));
}

/// Farben zum Antippen, mit ihren Namen.
const markerColors = {
  0x000000: 'common_color_black',
  0xF44336: 'common_color_red',
  0xFF9800: 'common_color_orange',
  0xFFEB3B: 'common_color_yellow',
  0x4CAF50: 'common_color_green',
  0x2196F3: 'common_color_blue',
  0x9C27B0: 'common_color_purple',
  0x795548: 'common_color_brown',
  0x9E9E9E: 'common_color_grey',
  0xFFFFFF: 'common_color_white',
};

/// Neue Punkte wechseln die Farbe, damit man sie unterscheiden kann.
int colorForPoint(int index) =>
    const [0x2196F3, 0x4CAF50, 0x9C27B0, 0xFF9800, 0x795548][index % 5];

/// Rückfrage mit einer Antwort je Eintrag; `null` = abgebrochen.
Future<T?> ask<T>(
  BuildContext context, {
  required String locale,
  required String text,
  required Map<String, T> actions,
}) => showDialog<T>(
  context: context,
  builder: (dialog) => AlertDialog(
    content: Text(openmapText(locale, text)),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialog).pop(),
        child: Text(tr(locale, 'cancel')),
      ),
      for (final MapEntry(:key, :value) in actions.entries)
        FilledButton(
          key: ValueKey('coords_openmap.$key'),
          onPressed: () => Navigator.of(dialog).pop(value),
          child: Text(openmapText(locale, key)),
        ),
    ],
  ),
);

/// Fragt nach Text zum Einfügen; [check] liefert eine Fehlermeldung.
Future<String?> askMapText(
  BuildContext context, {
  required String locale,
  required String? Function(String text) check,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(locale, check),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog(this.locale, this.check);

  final String locale;
  final String? Function(String text) check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final error = widget.check(_text.text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(_text.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(openmapText(widget.locale, 'paste')),
    content: TextField(
      key: const ValueKey('coords_openmap.text'),
      controller: _text,
      autofocus: true,
      autocorrect: false,
      minLines: 3,
      maxLines: 8,
      decoration: InputDecoration(
        labelText: openmapText(widget.locale, 'content'),
        helperText: openmapText(widget.locale, 'paste_help'),
        helperMaxLines: 4,
        errorText: _error,
        errorMaxLines: 3,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(widget.locale, 'cancel')),
      ),
      FilledButton(
        key: const ValueKey('coords_openmap.done'),
        onPressed: _done,
        child: Text(openmapText(widget.locale, 'paste')),
      ),
    ],
  );
}

/// Dialog mit Feldern, der auch Auswahllisten verträgt.
class _EditDialog extends StatelessWidget {
  const _EditDialog({
    required this.locale,
    required this.title,
    required this.onDone,
    required this.children,
  });

  final String locale, title;
  final VoidCallback onDone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: GcwMetrics.dialogMaxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              GcwMetrics.space24,
              GcwMetrics.space24,
              GcwMetrics.space24,
              GcwMetrics.space8,
            ),
            child: Text(
              openmapText(locale, title),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: GcwMetrics.space24,
                vertical: GcwMetrics.space8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: GcwMetrics.space12,
                children: children,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(GcwMetrics.space16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: GcwMetrics.space8,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr(locale, 'cancel')),
                ),
                FilledButton(
                  key: const ValueKey('coords_openmap.done'),
                  onPressed: onDone,
                  child: Text(openmapText(locale, 'done')),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Die Felder eines Punkts, mit den Standard-Widgets gezeichnet.
const _pointFields = ToolDefinition(
  id: 'coords_openmap',
  titleKey: 'coords_openmap.point',
  category: 'coords',
  body: FormBody([
    FieldSpec('name', 'coords_openmap.name', TextFieldKind()),
    FieldSpec('point', 'coords_openmap.coordinate', CoordinateFieldKind()),
    FieldSpec(
      'has_circle',
      'coords_openmap.has_circle',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec('radius', 'coords_openmap.radius', DecimalFieldKind()),
    FieldSpec('unit', 'coords_openmap.unit', UnitFieldKind(category: 'length')),
    FieldSpec(
      'same_color',
      'coords_openmap.same_color',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'movable',
      'coords_openmap.movable',
      FlagFieldKind(),
      defaultValue: true,
    ),
    FieldSpec(
      'visible',
      'coords_openmap.visible',
      FlagFieldKind(),
      defaultValue: true,
    ),
  ]),
);

/// Bearbeitet [point] und liefert, ob sich etwas geändert haben kann.
Future<bool> editPoint(
  BuildContext context, {
  required String locale,
  required ClipboardService clipboard,
  required DrawnPoint point,
  required CoordinateFormatInfo? format,
  required Ellipsoid ellipsoid,
  required UnitInfo lengthUnit,
  bool isNew = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _PointDialog(
        locale,
        clipboard,
        point,
        format,
        ellipsoid,
        lengthUnit,
        isNew,
      ),
    ) ??
    false;

class _PointDialog extends StatefulWidget {
  const _PointDialog(
    this.locale,
    this.clipboard,
    this.point,
    this.format,
    this.ellipsoid,
    this.lengthUnit,
    this.isNew,
  );

  final String locale;
  final ClipboardService clipboard;
  final DrawnPoint point;
  final CoordinateFormatInfo? format;
  final Ellipsoid ellipsoid;
  final UnitInfo lengthUnit;
  final bool isNew;

  @override
  State<_PointDialog> createState() => _PointDialogState();
}

class _PointDialogState extends State<_PointDialog> {
  late final ToolForm _form;
  late final String _start;
  late int _color = widget.point.color;
  late int _circleColor = widget.point.shownCircleColor;
  AppException? _error;

  /// Der Radius, wie das Feld ihn anfangs zeigt. Ein neuer Kreis beginnt mit
  /// dem Mindestabstand zweier Geocaches.
  late final _radiusText = switch (widget.point.radius) {
    null => lengthNumber(161, widget.lengthUnit),
    final radius => lengthNumber(radius, widget.lengthUnit, extraDigits: 4),
  };

  @override
  void initState() {
    super.initState();
    final point = widget.point;
    final format = formatOf(point, widget.format);
    _form = ToolForm(
      _pointFields,
      initial: {
        'name': point.name,
        'point': format.format(
          point.coordinate,
          format.options(null, widget.ellipsoid),
        ),
        'format': format.key,
        'subtype': ?format.options().subtype,
        'has_circle': point.radius != null,
        'radius': _radiusText,
        'unit': widget.lengthUnit.key,
        'same_color': point.circleColor == null,
        'movable': point.movable,
        'visible': point.visible,
      },
    );
    _start = _coordinateText;
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  bool _flag(String id) => _form.picked(id)! as bool;

  String get _coordinateText =>
      '${_form.coordinateFormat('point').key} '
      '${_form.coordinateSubtype('point')} ${_form.values()['point']}';

  void _done() {
    final format = _form.coordinateFormat('point');
    final read = parseCoordinate(
      format,
      '${_form.values()['point'] ?? ''}'.trim(),
      format.options(_form.coordinateSubtype('point'), widget.ellipsoid),
    );
    if (read == null) {
      return setState(
        () =>
            _error = AppException(format.errorKey, fields: {'field': 'point'}),
      );
    }
    double? radius;
    if (_flag('has_circle')) {
      final value = double.tryParse(
        _form.textController('radius').text.trim().replaceAll(',', '.'),
      );
      final unit = catalogs.unitCategories
          .firstWhere((category) => category.key == 'length')
          .units
          .firstWhere((unit) => unit.key == _form.picked('unit'));
      // Unverändert bleibt der genaue Wert, nicht der gerundete.
      final same =
          _form.textController('radius').text == _radiusText &&
          unit.key == widget.lengthUnit.key;
      radius = same && widget.point.radius != null
          ? widget.point.radius
          : value == null
          ? null
          : value * unit.factor;
      if (radius == null || !radius.isFinite || radius <= 0) {
        return setState(
          () => _error = const AppException(
            'error_coords_openmap_radius',
            fields: {'field': 'radius'},
          ),
        );
      }
    }
    final point = widget.point
      ..name = _form.textController('name').text.trim()
      ..format = format.key
      ..color = _color
      ..radius = radius
      ..circleColor = radius == null || _flag('same_color')
          ? null
          : _circleColor
      ..movable = _flag('movable')
      ..visible = _flag('visible');
    // Der Text ist gerundet; unverändert bleibt die genaue Stelle.
    if (_coordinateText != _start || widget.isNew) point.coordinate = read;
    Navigator.of(context).pop(true);
  }

  Widget _field(String id) => buildField(
    FieldRenderContext(
      field: _pointFields.body.fields.firstWhere((field) => field.id == id),
      form: _form,
      locale: widget.locale,
      clipboard: widget.clipboard,
      error: _error?.fields['field'] == id ? _error : null,
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (context, _) => _EditDialog(
      locale: widget.locale,
      title: widget.isNew ? 'point_add' : 'point_edit',
      onDone: _done,
      children: [
        _field('name'),
        _field('point'),
        _ColorField(
          label: 'color',
          locale: widget.locale,
          color: _color,
          onChanged: (color) => setState(() => _color = color),
        ),
        _field('has_circle'),
        if (_flag('has_circle')) ...[
          _field('radius'),
          _field('unit'),
          _field('same_color'),
          if (!_flag('same_color'))
            _ColorField(
              label: 'circle_color',
              locale: widget.locale,
              color: _circleColor,
              onChanged: (color) => setState(() => _circleColor = color),
            ),
        ],
        _field('movable'),
        _field('visible'),
      ],
    ),
  );
}

/// Bearbeitet [line] und liefert, ob sich etwas geändert haben kann.
Future<bool> editLine(
  BuildContext context, {
  required String locale,
  required DrawnLine line,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _LineDialog(locale, line),
    ) ??
    false;

class _LineDialog extends StatefulWidget {
  const _LineDialog(this.locale, this.line);

  final String locale;
  final DrawnLine line;

  @override
  State<_LineDialog> createState() => _LineDialogState();
}

class _LineDialogState extends State<_LineDialog> {
  late int _color = widget.line.color;
  late Course _course = widget.line.course;

  @override
  Widget build(BuildContext context) {
    String text(String name) => openmapText(widget.locale, name);
    return _EditDialog(
      locale: widget.locale,
      title: 'line_edit',
      onDone: () {
        widget.line
          ..color = _color
          ..course = _course;
        Navigator.of(context).pop(true);
      },
      children: [
        GcwChoice<Course>(
          key: const ValueKey('coords_openmap.course'),
          label: text('course'),
          options: [
            for (final course in Course.values) (course, text(course.name)),
          ],
          value: _course,
          onChanged: (course) => setState(() => _course = course),
        ),
        Text(
          text('${_course.name}_hint'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        _ColorField(
          label: 'color',
          locale: widget.locale,
          color: _color,
          onChanged: (color) => setState(() => _color = color),
        ),
      ],
    );
  }
}

/// Feste Farben zum Antippen und ein Feld für jede andere (`#FF8000`).
class _ColorField extends StatefulWidget {
  const _ColorField({
    required this.label,
    required this.locale,
    required this.color,
    required this.onChanged,
  });

  final String label, locale;
  final int color;
  final ValueChanged<int> onChanged;

  @override
  State<_ColorField> createState() => _ColorFieldState();
}

class _ColorFieldState extends State<_ColorField> {
  late final _hex = TextEditingController(text: hexOf(widget.color));

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  static int? _read(String text) {
    final digits = text.trim().replaceFirst('#', '');
    return RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(digits)
        ? int.parse(digits, radix: 16)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GcwMetrics.space4,
      children: [
        Text(
          openmapText(widget.locale, widget.label),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Wrap(
          children: [
            for (final MapEntry(key: color, value: name)
                in markerColors.entries)
              IconButton(
                key: ValueKey('coords_openmap.${widget.label}.${hexOf(color)}'),
                tooltip: tr(widget.locale, name),
                isSelected: color == widget.color,
                onPressed: () {
                  _hex.text = hexOf(color);
                  widget.onChanged(color);
                },
                icon: Container(
                  width: GcwMetrics.space24,
                  height: GcwMetrics.space24,
                  decoration: BoxDecoration(
                    color: colorOf(color),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color == widget.color
                          ? scheme.primary
                          : scheme.outline,
                      width: color == widget.color ? 4 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        TextField(
          key: ValueKey('coords_openmap.${widget.label}.hex'),
          controller: _hex,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: openmapText(widget.locale, 'color_hex'),
            errorText: _read(_hex.text) == null
                ? openmapText(widget.locale, 'color_invalid')
                : null,
          ),
          onChanged: (text) {
            final color = _read(text);
            if (color != null) widget.onChanged(color);
            setState(() {});
          },
        ),
      ],
    );
  }
}
