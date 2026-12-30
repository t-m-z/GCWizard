/// OpenAPI-Dokument aus den Tool-Definitionen (BUILD-015, BUILD-026, P2).
///
/// Nichts davon ist handgeschrieben: Pfade, Eingabe-Schema (aus `FieldSpec`),
/// Ausgabe-Schema (aus der sealed `ToolOutput`) und die Fehlerantworten
/// entstehen aus denselben Daten, die auch App und Tests nutzen. Eine neue
/// Feldart erzwingt hier einen neuen Fall (sealed `FieldKind`).
library;

import 'package:gcw_core/gcw_core.dart';

import 'json.dart';

Map<String, Object?> openApi(Iterable<ToolDefinition> tools) {
  final paths = <String, Object?>{};
  for (final tool in tools) {
    if (tool.server != ServerExposure.exposed) continue;
    final request = {
      'required': true,
      'content': {
        'application/json': {'schema': inputSchema(tool)},
      },
    };
    paths['/tools/${tool.id}'] = {
      'post': {
        'summary': tool.titleKey,
        'requestBody': request,
        'responses': {
          '200': {
            'description': 'Tool result',
            'content': {
              'application/json': {
                'schema': {r'$ref': '#/components/schemas/ToolOutput'},
              },
            },
          },
          // Dauert der Lauf länger als GCW_RUN_SYNC_MS, läuft er als Job (RUN-028).
          '202': {
            'description': 'Run continues as job',
            'content': _jobContent,
          },
          '400': _problem('Body is not a JSON object'),
          '413': _problem('Request body or file too large'),
          '422': _problem('Invalid input or tool error'),
          '429': _problem('Too many running jobs'),
          '504': _problem('Time limit reached'),
        },
      },
    };
  }
  paths['/jobs/{id}'] = {
    'get': {
      'summary': 'Job status',
      'responses': {
        '200': {'description': 'Job state', 'content': _jobContent},
        '404': _problem('Unknown job'),
      },
    },
    'delete': {
      'summary': 'Cancel a running job',
      'responses': {
        '200': {'description': 'Cancelled', 'content': _jobContent},
        '409': _problem('Job is not running'),
      },
    },
  };
  return {
    'openapi': '3.0.3',
    'info': {'title': 'GC Wizard API', 'version': '0.2.0'},
    'paths': paths,
    'components': {
      'schemas': {
        'ToolOutput': {
          'oneOf': [
            // Aus derselben Quelle wie die Antworten (json.dart, BUILD-015).
            for (final sample in outputSamples)
              _output(outputType(sample), outputValueSchema(sample)),
          ],
        },
        'Problem': {
          'type': 'object',
          'required': ['type', 'title', 'code'],
          'properties': {
            'type': {'type': 'string'},
            'title': {'type': 'string'},
            'code': {'type': 'string'},
            'kind': {'type': 'string'},
            'detail': {'type': 'string'},
            'fields': {'type': 'object'},
          },
        },
      },
    },
  };
}

/// Eingabe-Schema eines Tools. `additionalProperties: false` spiegelt TOOL-041.
/// Pflicht sind genau die Felder **ohne** sichtbaren Startwert.
Map<String, Object?> inputSchema(ToolDefinition tool) {
  final body = tool.body;
  return {
    'type': 'object',
    'additionalProperties': false,
    'required': [
      for (final field in body.fields)
        // Felder nur einer Richtung kann das Schema nicht als Pflicht zeigen;
        // der Kern prüft sie (422 `error_field_missing`).
        if (field.defaultValue == null &&
            field.mode == null &&
            !switch (field.kind) {
              FileFieldKind(:final optional) ||
              CoordinateFieldKind(:final optional) => optional,
              _ => false,
            })
          field.id,
      if (body is FamilyBody) memberKey,
    ],
    'properties': {
      for (final field in body.fields) field.id: fieldSchema(field),
      if (body is FamilyBody)
        memberKey: _enum([for (final member in body.members) member.id]),
      for (final field in body.fields)
        if (field.kind is CoordinateFieldKind) ..._formatKeys(body, field),
      if (tool.codec)
        modeKey: {
          ..._enum(['encode', 'decode']),
          'default': 'encode',
        },
    },
  };
}

/// Format und Untertyp eines Koordinatenfeldes; jedes Feld hat eigene.
Map<String, Object?> _formatKeys(ToolBody body, FieldSpec field) {
  final keys = coordinateKeys(body.fields, field);
  return {
    keys.format: {
      ..._enum([for (final format in coordinateFormats) format.key]),
      'default': catalogs.defaultFormat!.key,
    },
    keys.subtype: _enum([
      for (final format in coordinateFormats)
        for (final subtype in format.subtypes) subtype.key,
    ]),
  };
}

Map<String, Object?> fieldSchema(FieldSpec field) => {
  ...switch (field.kind) {
    TextFieldKind() || CoordinateFieldKind() => {'type': 'string'},
    DisplayFieldKind() => {
      'type': 'string',
      'description':
          'Lit segments of each character, separated by spaces; '
          '- is a character without segments.',
    },
    BoardFieldKind() => {
      'type': 'string',
      'description': 'Signs of the cells, row by row; . is an empty cell.',
    },
    IntegerFieldKind(:final min, :final max) => {
      'type': 'integer',
      'minimum': ?min,
      'maximum': ?max,
    },
    SeedFieldKind(long: true) => {
      'type': 'string',
      'pattern': r'^[0-9a-fA-F]{32}$',
      'description': 'Seed: the same seed gives the same random values.',
    },
    SeedFieldKind() => {
      'type': 'integer',
      'minimum': 0,
      'maximum': maxSeed,
      'description': 'Seed: the same seed gives the same random values.',
    },
    DecimalFieldKind() => {'type': 'number'},
    FlagFieldKind() => {'type': 'boolean'},
    ChoiceFieldKind(:final options) => _enum([for (final o in options) o.id]),
    MultiFieldKind(:final options) => {
      'type': 'array',
      'items': _enum([for (final o in options) o.id]),
    },
    // Hängt die Kategorie an einem anderen Feld, sind alle Einheiten erlaubt;
    // die genaue Prüfung macht der Kern (422 `error_choice_unknown`).
    UnitFieldKind(:final category) => _enum([
      for (final c in unitCategories)
        if (category == null || c.key == category)
          for (final unit in c.units) unit.key,
    ]),
    AlphabetFieldKind(:final custom) => _enum([
      for (final a in alphabets) a.key,
      if (custom) customAlphabet,
    ]),
    EllipsoidFieldKind() => {
      'type': 'string',
      'description':
          'Name of a reference ellipsoid (WGS84, Bessel 1841, …) or '
          '"<semi-major axis in m> / <inverse flattening>".',
    },
    DateTimeFieldKind(:final time) => {
      'type': 'string',
      'pattern': time
          ? r'^[+-]?\d{4,6}-\d\d-\d\d[T ]\d\d:\d\d:\d\d$'
          : r'^[+-]?\d{4,6}-\d\d-\d\d$',
      'description': [
        time
            ? 'Date and time without time zone, 2023-06-17T20:24:32.'
            : 'Date, 2023-06-17.',
        if (field.mode case final mode?) 'Only with mode $mode.',
      ].join(' '),
    },
    // Datei als JSON-Objekt mit Base64 (BUILD-029). Grenzen stehen im Text,
    // weil OpenAPI dafür kein eigenes Feld hat.
    FileFieldKind(:final extensions, :final mimeTypes, :final maxBytes) => {
      'type': 'object',
      'required': ['name', 'data'],
      'properties': {
        'name': {'type': 'string', 'minLength': 1},
        'mime': {'type': 'string'},
        'data': {'type': 'string', 'format': 'byte'},
      },
      'additionalProperties': false,
      'description': [
        'File as Base64.',
        if (extensions.isNotEmpty) 'Extensions: ${extensions.join(', ')}.',
        if (mimeTypes.isNotEmpty) 'MIME types: ${mimeTypes.join(', ')}.',
        if (maxBytes != null) 'At most $maxBytes bytes (else 413).',
      ].join(' '),
    },
  },
  'default': ?field.defaultValue,
  if (field.mode case final mode? when field.kind is! DateTimeFieldKind)
    'description': 'Only with mode $mode.'
  else if (field.when case ShowWhen(field: final id, :final values))
    'description': 'Only used when $id is ${values.join(' or ')}.',
};

Map<String, Object?> _enum(List<String> values) => {
  'type': 'string',
  'enum': values,
};

const Map<String, Object?> _jobContent = {
  'application/json': {
    'schema': {
      'type': 'object',
      'properties': {
        'id': {'type': 'string'},
        'state': {
          'type': 'string',
          'enum': ['running', 'done', 'failed', 'cancelled'],
        },
        'done': {'type': 'integer'},
        'total': {'type': 'integer', 'nullable': true},
        // Letztes Teilergebnis (RUN-033); `output` nur bei `done`.
        'partial': {r'$ref': '#/components/schemas/ToolOutput'},
        'output': {r'$ref': '#/components/schemas/ToolOutput'},
        'problem': {r'$ref': '#/components/schemas/Problem'},
      },
    },
  },
};

Map<String, Object?> _problem(String description) => {
  'description': description,
  'content': {
    'application/problem+json': {
      'schema': {r'$ref': '#/components/schemas/Problem'},
    },
  },
};

Map<String, Object?> _output(String type, Map<String, Object?> value) => {
  'type': 'object',
  'required': ['type', 'value'],
  'properties': {
    'type': {
      'type': 'string',
      'enum': [type],
    },
    'value': value,
    if (type == 'text')
      'notice': {
        'type': 'string',
        'description': 'Hinweis zum Ergebnis als Textschlüssel',
      },
  },
};
