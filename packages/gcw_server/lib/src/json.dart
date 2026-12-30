/// JSON-Abbildung: Ausgaben, Fehler, HTTP-Status (ADR-0020, ERR-012, BUILD-010).
///
/// Diese Datei ist die **einzige** Stelle, die weiß, wie ein `AppException`
/// zu einem HTTP-Status wird. Der Kern kennt kein HTTP.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

import 'jobs.dart';

/// Tool-Ausgabe → JSON. Der `switch` über die sealed `ToolOutput` erzwingt
/// einen Fall je Ausgabeart; eine neue Art ohne JSON kompiliert nicht.
///
/// `value` ist immer der exakte `copy`-Wert (OUT-008; Zahlen bleiben JSON-Zahl).
/// `display` kommt nur dazu, wenn er vom Kopierwert abweicht. Tabellen und
/// Abschnitte liefern exakte Zellen und kein `display`.
Map<String, Object?> outputJson(ToolOutput output) => {
  'type': outputType(output),
  'value': switch (output) {
    TextOutput(:final value) => value,
    NumberOutput(:final value) => value,
    // Tabelle: Spaltenköpfe bleiben Textschlüssel (der Client übersetzt).
    // Zellen in `translatedColumns` sind ebenfalls Textschlüssel.
    TableOutput(
      :final columnKeys,
      :final rows,
      :final translatedColumns,
      :final colorColumns,
      :final images,
    ) =>
      {
        'columns': columnKeys,
        'rows': rows,
        if (translatedColumns.isNotEmpty)
          'translatedColumns': [...translatedColumns],
        if (colorColumns.isNotEmpty) 'colorColumns': [...colorColumns],
        if (images.isNotEmpty)
          'images': {
            for (final MapEntry(:key, :value) in images.entries)
              key: base64Encode(value),
          },
      },
    SectionsOutput(:final sections) => [
      for (final s in sections)
        {'label': s.labelKey, 'output': outputJson(s.output)},
    ],
    CustomOutput(:final copy) => copy,
    // Bytes als Base64 (OUT-012); `copy` ist null (A-33), `display` entfällt.
    BinaryOutput(:final bytes, :final mime, :final name) => fileToJson(
      name,
      mime,
      bytes,
    ),
    SceneOutput(:final scenes) => [for (final s in scenes) _sceneJson(s)],
    CoordinateOutput(:final coordinate) => _coordinateJson(coordinate),
    CoordinateListOutput(:final coordinates, :final details) => [
      for (final (i, c) in coordinates.indexed)
        {..._coordinateJson(c), 'detail': ?details?.values[i]},
    ],
    MapOutput(:final scene) => _mapJson(scene),
  },
  if (output is CustomOutput) ...{'kind': output.kind, 'data': output.data},
  if (_showsDisplay(output)) 'display': output.display,
  // Hinweis als Textschlüssel, der Client übersetzt.
  if (output is TextOutput) 'notice': ?output.noticeKey,
  // Hervorgehobene Stellen in `value`, `end` zählt nicht mehr dazu.
  if (output case TextOutput(marks: [_, ...] && final marks))
    'marks': [
      for (final (:start, :end) in marks) {'start': start, 'end': end},
    ],
};

/// Formen wie im Kern. `tone` sagt nur, ob eine Form leuchtet; `color` (ARGB)
/// steht nur da, wenn die Farbe zum Inhalt gehört.
Map<String, Object?> _sceneJson(PainterScene scene) => {
  'width': scene.width,
  'height': scene.height,
  'shapes': [
    for (final shape in scene.shapes)
      {
        'id': ?shape.id,
        'tone': shape.tone.name,
        'color': ?shape.color,
        ...switch (shape) {
          PainterPolygon(:final points) => {
            'points': [
              for (final (x, y) in points) [x, y],
            ],
          },
          PainterCircle(:final x, :final y, :final radius) => {
            'center': [x, y],
            'radius': radius,
          },
          PainterText(:final x, :final y, :final text, :final size) => {
            'center': [x, y],
            'text': text,
            'size': size,
            if (shape.turned) 'turned': true,
          },
        },
      },
  ],
};

Map<String, double> _coordinateJson(Coordinate c) => {
  'latitude': c.latitude,
  'longitude': c.longitude,
};

/// Punkte und Linien ohne Kartenbild; Linien als `[Breite, Länge]` je Punkt.
Map<String, Object?> _mapJson(MapScene scene) => {
  'points': [
    for (final point in scene.points)
      {
        'label': point.labelKey,
        'number': ?point.number,
        'role': point.role.name,
        ..._coordinateJson(point.coordinate),
      },
  ],
  'lines': [
    for (final line in scene.lines)
      [
        for (final c in line.path) [c.latitude, c.longitude],
      ],
  ],
};

bool _showsDisplay(ToolOutput output) =>
    ((output is TextOutput && output.marks.isEmpty) ||
        output is SceneOutput ||
        output is NumberOutput ||
        output is CustomOutput) &&
    output.display != output.copy;

/// Typname und JSON-Schema je Ausgabeart – **eine** Stelle für Antwort und
/// OpenAPI (BUILD-015). Der `switch` ist erschöpfend: Eine neue
/// `ToolOutput`-Art kompiliert erst, wenn sie hier steht.
String outputType(ToolOutput output) => switch (output) {
  TextOutput() => 'text',
  NumberOutput() => 'number',
  TableOutput() => 'table',
  SectionsOutput() => 'sections',
  CustomOutput() => 'custom',
  BinaryOutput() => 'binary',
  SceneOutput() => 'scenes',
  CoordinateOutput() => 'coordinate',
  CoordinateListOutput() => 'coordinates',
  MapOutput() => 'map',
};

/// Beispiel je Ausgabeart, damit `openapi.dart` die Varianten aufzählen kann.
/// Der Test `api_test` prüft, dass jede Art genau einmal vorkommt.
final List<ToolOutput> outputSamples = [
  const TextOutput(''),
  const NumberOutput(0),
  TableOutput(const [], const []),
  const SectionsOutput([]),
  const CustomOutput(kind: '', data: {}),
  BinaryOutput(Uint8List(0), mime: ''),
  const SceneOutput([], name: '', display: ''),
  const CoordinateOutput(Coordinate(0, 0)),
  const CoordinateListOutput([]),
  const MapOutput(MapScene(points: [])),
];

/// JSON-Schema des Werts je Typname.
Map<String, Object?> outputValueSchema(ToolOutput output) => switch (output) {
  TextOutput() => {'type': 'string'},
  NumberOutput() => {'type': 'number'},
  TableOutput() => {
    'type': 'object',
    'properties': {
      'columns': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'rows': {
        'type': 'array',
        'items': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
      'translatedColumns': {
        'type': 'array',
        'items': {'type': 'integer'},
      },
      'images': {
        'type': 'object',
        'description': 'Bilder zur ersten Spalte (Base64)',
        'additionalProperties': {'type': 'string', 'format': 'byte'},
      },
    },
  },
  SectionsOutput() => {
    'type': 'array',
    'items': {
      'type': 'object',
      'properties': {
        'label': {'type': 'string'},
        'output': {r'$ref': '#/components/schemas/ToolOutput'},
      },
    },
  },
  // Exakter Kopierwert; `null`, wenn die Ausgabe keinen Text hat (OUT-006).
  CustomOutput() => {'type': 'string', 'nullable': true},
  BinaryOutput() => {
    'type': 'object',
    'required': ['mime', 'size', 'data'],
    'properties': {
      'name': {'type': 'string'},
      'mime': {'type': 'string'},
      'size': {'type': 'integer'},
      'data': {'type': 'string', 'format': 'byte'},
    },
  },
  SceneOutput() => {
    'type': 'array',
    'items': {
      'type': 'object',
      'required': ['width', 'height', 'shapes'],
      'properties': {
        'width': {'type': 'number'},
        'height': {'type': 'number'},
        // Vieleck (`points`), Kreis (`center`, `radius`) oder Text (`center`,
        // `text`, `size`).
        'shapes': {
          'type': 'array',
          'items': {
            'type': 'object',
            'required': ['tone'],
            'properties': {
              'id': {'type': 'string'},
              'tone': _enumOf(PainterTone.values),
              'color': {'type': 'integer'},
              'points': _pointsSchema,
              'center': _pointSchema,
              'radius': {'type': 'number'},
              'text': {'type': 'string'},
              'size': {'type': 'number'},
              'turned': {'type': 'boolean'},
            },
          },
        },
      },
    },
  },
  CoordinateOutput() => {
    'type': 'object',
    'required': ['latitude', 'longitude'],
    'properties': _coordinateProperties,
  },
  CoordinateListOutput() => {
    'type': 'array',
    'items': {
      'type': 'object',
      'properties': {
        ..._coordinateProperties,
        'detail': {'type': 'string'},
      },
    },
  },
  MapOutput() => {
    'type': 'object',
    'required': ['points', 'lines'],
    'properties': {
      'points': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['label', 'role', 'latitude', 'longitude'],
          'properties': {
            'label': {'type': 'string'},
            'role': _enumOf(MapPointRole.values),
            'number': {'type': 'integer'},
            ..._coordinateProperties,
          },
        },
      },
      'lines': {'type': 'array', 'items': _pointsSchema},
    },
  },
};

Map<String, Object> _enumOf(List<Enum> values) => {
  'type': 'string',
  'enum': [for (final value in values) value.name],
};

const _coordinateProperties = {
  'latitude': {'type': 'number'},
  'longitude': {'type': 'number'},
};

const _pointSchema = {
  'type': 'array',
  'items': {'type': 'number'},
  'minItems': 2,
  'maxItems': 2,
};
const _pointsSchema = {'type': 'array', 'items': _pointSchema};

/// Fehlerart → HTTP-Status.
int statusFor(AppException error) => switch (error.kind) {
  ErrorKind.input => HttpStatus.unprocessableEntity,
  ErrorKind.capability => HttpStatus.badRequest,
  ErrorKind.io => HttpStatus.badGateway,
  // Zeit → 504; Größe (z. B. Datei zu groß) → 413 (BUILD-029).
  ErrorKind.limit =>
    error.limitKind == LimitKind.size
        ? HttpStatus.requestEntityTooLarge
        : HttpStatus.gatewayTimeout,
  ErrorKind.internal => HttpStatus.internalServerError,
};

/// `AppException` → problem+json (RFC 9457). Keine Stacktraces, keine Interna.
Map<String, Object?> problemJson(AppException error) => {
  'type': 'about:blank',
  'title': error.code,
  'code': error.code,
  'kind': error.kind.name,
  if (error.limitKind != null) 'limit': error.limitKind!.name,
  if (error.fields.isNotEmpty) 'fields': error.fields,
};

Map<String, Object?> jobJson(Job job) => {
  'id': job.id,
  'state': job.state.name,
  'done': job.done,
  'total': job.total,
  // Teilergebnis (RUN-033): getrennt vom Endergebnis, damit ein Client nie ein
  // Zwischenergebnis für das Ergebnis hält.
  if (job.partial != null) 'partial': outputJson(job.partial!),
  if (job.output != null) 'output': outputJson(job.output!),
  if (job.error != null) 'problem': problemJson(job.error!),
};

/// Schreibt JSON und schließt die Antwort.
void writeJson(HttpResponse response, int status, Map<String, Object?> body) {
  response
    ..statusCode = status
    ..headers.contentType = status >= 400
        ? ContentType('application', 'problem+json', charset: 'utf-8')
        : ContentType.json
    ..write(jsonEncode(body))
    ..close();
}

/// Kleine Fehlerantwort für Routing und Protokoll (kein Tool-Fehler).
void writeProblem(
  HttpResponse response,
  int status,
  String code,
  String detail,
) => writeJson(response, status, {
  'type': 'about:blank',
  'title': code,
  'code': code,
  'detail': detail,
});
