/// Server-Tests ohne Prozessstart.
///
/// Warum so? `startServer(port: 0)` lässt das Betriebssystem einen freien Port
/// wählen. Der Test spricht den Server über echtes HTTP an – also inklusive
/// JSON, Statuscodes und Job-Zuständen, nicht nur der reinen Funktion.
///
/// Sprachliche Hinweise:
/// - `setUpAll` / `tearDownAll` laufen einmal für die ganze Testgruppe.
/// - `expect(..., equals(...))` vergleicht; `anyOf(...)` erlaubt mehrere Werte.
/// - `await` in Tests wartet auf echte Netzwerkantworten.
library;

import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_server/file_asset_source.dart';
import 'package:gcw_server/server.dart';
import 'package:gcw_server/src/json.dart' show outputJson;
import 'package:test/test.dart';

import 'support/slow_counter.dart';

late HttpServer _server;
late HttpClient _client;

/// Schickt JSON und liest die Antwort als Karte.
///
/// Der HTTP-Status steht bewusst unter `httpStatus`, damit ein JSON-Feld
/// namens `status` (z. B. `{"status":"ok"}`) ihn nicht überschreibt.
Future<Map<String, Object?>> _call(
  String method,
  String path, [
  Map<String, Object?>? body,
]) async {
  final request = await _client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${_server.port}$path'),
  );
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  final raw = await response.transform(utf8.decoder).join();
  final decoded = raw.isEmpty ? <String, Object?>{} : jsonDecode(raw) as Map;
  return {
    'httpStatus': response.statusCode,
    ...decoded.cast<String, Object?>(),
  };
}

/// Wie `_call`, aber mit rohem Body (für kaputtes JSON).
Future<Map<String, Object?>> _callRaw(
  String method,
  String path,
  String raw,
) async {
  final request = await _client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${_server.port}$path'),
  );
  request.headers.contentType = ContentType.json;
  request.write(raw);
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  final decoded = text.isEmpty ? <String, Object?>{} : jsonDecode(text) as Map;
  return {
    'httpStatus': response.statusCode,
    ...decoded.cast<String, Object?>(),
  };
}

void main() {
  setUpAll(() async {
    // Kurze Wartezeit, damit der Test eines langen Laufs schnell ist (RUN-028).
    _server = await startServer(
      port: 0,
      config: const ServerConfig(runSyncWait: Duration(milliseconds: 100)),
      catalog: testCatalog,
    );
    _client = HttpClient();
  });

  tearDownAll(() async {
    _client.close(force: true);
    await _server.close(force: true);
  });

  test('GET /health antwortet', () async {
    final response = await _call('GET', '/health');
    expect(response['httpStatus'], 200);
    expect(response['status'], 'ok');
  });

  test('GET /tools listet genau die exponierten Tools', () async {
    final response = await _call('GET', '/tools');
    expect(response['httpStatus'], 200);
    // Erwartung aus der Registry ableiten, nicht fest verdrahten: Ein neues
    // Tool soll sonst die Pipeline rot machen, obwohl alles korrekt ist.
    final expected = testCatalog()
        .where((e) => e.definition.server == ServerExposure.exposed)
        .length;
    expect(response['tools'] as List, hasLength(expected));
  });

  test('GET /tools/<id> liefert Metadaten', () async {
    final response = await _call('GET', '/tools/rotation_rot13');
    expect(response['httpStatus'], 200);
    expect(response['id'], 'rotation_rot13');
    expect(response['titleKey'], 'tool.rotation_rot13');
  });

  test('GET /tools/<id> unbekannt → 404', () async {
    final response = await _call('GET', '/tools/gibt_es_nicht');
    expect(response['httpStatus'], 404);
  });

  test('kaputtes JSON → 400 problem+json', () async {
    final response = await _callRaw('POST', '/tools/rotation_rot13', '{');
    expect(response['httpStatus'], 400);
    expect(response['code'], 'invalid_json');
    expect(response['detail'], isNot(contains('FormatException')));
  });

  test('falscher Feldtyp → 422', () async {
    final response = await _call('POST', '/tools/quadratic_equation', {
      'a': 'eins',
    });
    expect(response['httpStatus'], 422);
    expect(response['code'], 'error_field_type');
  });

  // BODY-011, ADR-0030: Symboltabellen haben keinen Serverweg (omitted).
  test('Beispiele für Symboltabellen sind omitted: überall 404', () async {
    final post = await _call('POST', '/tools/symboltablesexamples', {
      'input': 'A',
    });
    expect(post['httpStatus'], 404);
    expect(post['code'], 'unknown_tool');
    expect(
      (await _call('GET', '/tools/symboltablesexamples'))['httpStatus'],
      404,
    );
    final list = await _call('GET', '/tools');
    final ids = [for (final t in list['tools'] as List) (t as Map)['id']];
    expect(ids, isNot(contains('symboltablesexamples')));
    final doc = await _call('GET', '/openapi.json');
    expect(
      (doc['paths'] as Map).keys,
      isNot(contains('/tools/symboltablesexamples')),
    );
  });

  // Der Asset-Port des Servers bleibt belegt, auch ohne Symboltabelle (T6).
  test('FileAssetSource liest ein Asset aus dem Dateisystem', () async {
    // Der Standardpfad gilt ab `packages/`; `dart test` läuft im Paket.
    final root = const ServerConfig().assetRoot;
    final source = FileAssetSource(
      Directory(root).existsSync() ? root : '../$root',
    );
    final text = await source.loadString(
      'lib/domain/symbol_recognition/assets/prints.json',
    );
    expect(jsonDecode(text), isNotEmpty);
  });

  test('GET /openapi.json enthält exponierte Tools', () async {
    final response = await _call('GET', '/openapi.json');
    expect(response['httpStatus'], 200);
    final paths = response['paths'] as Map;
    expect(paths.keys, contains('/tools/rotation_rot13'));
  });

  test('kurzes Tool: ROT-13 über JSON', () async {
    final response = await _call('POST', '/tools/rotation_rot13', {
      'input': 'abc',
    });
    expect(response['httpStatus'], 200);
    // Zwei Abschnitte: Ergebnistext und Tabelle aller Rotationen.
    expect(response['type'], 'sections');
    final sections = response['value']! as List;
    final first = (sections[0] as Map)['output'] as Map;
    expect(first, {'type': 'text', 'value': 'nop'});
    final table = ((sections[1] as Map)['output'] as Map)['value'] as Map;
    expect((table['rows'] as List), hasLength(26));
    expect((table['rows'] as List)[13], ['13', 'nop']);
  });

  test('Fehlerpfad: Gleichung ohne Lösung → 422 + problem+json', () async {
    final response = await _call('POST', '/tools/quadratic_equation', {
      'a': 0,
      'b': 0,
    });
    expect(response['httpStatus'], 422);
    expect(response['code'], 'error_quadratic_equation_no_solution');
    expect(response['kind'], 'input');
  });

  // RUN-028: derselbe Endpunkt für jedes Tool; die Laufzeit entscheidet.
  test('schneller Lauf eines „langsamen“ Tools → 200 direkt', () async {
    final response = await _call('POST', '/tools/test_slow_counter', {
      'limit': 1000,
    });
    expect(response['httpStatus'], 200);
    expect(response['type'], 'number');
    expect(response['value'], 1000);
  });

  test('langer Lauf → 202, Fortschritt, Abbruch, 409 beim 2. DELETE', () async {
    final created = await _call('POST', '/tools/test_slow_counter', {
      'limit': 2000000000,
    });
    expect(created['httpStatus'], 202);
    final id = created['id'] as String;
    expect(created['statusUrl'], '/jobs/$id');

    final status = await _call('GET', '/jobs/$id');
    expect(status['httpStatus'], 200);
    expect(status['state'], 'running');

    final cancelled = await _call('DELETE', '/jobs/$id');
    expect(cancelled['httpStatus'], 200);
    expect(cancelled['state'], 'cancelled');

    final second = await _call('DELETE', '/jobs/$id');
    expect(second['httpStatus'], 409);
  });

  test('Endpunkt /tools/<id>/jobs existiert nicht mehr (RUN-029)', () async {
    final response = await _call('POST', '/tools/test_slow_counter/jobs', {
      'limit': 1,
    });
    expect(response['httpStatus'], 404);
  });

  test('Hinweis steht neben dem Text', () {
    expect(
      outputJson(const TextOutput('A', noticeKey: 'crypto.key_too_short')),
      {'type': 'text', 'value': 'A', 'notice': 'crypto.key_too_short'},
    );
  });

  test('Hervorgehobene Stellen stehen neben dem Text', () {
    expect(outputJson(TextOutput.marked('acht', const [(start: 0, end: 4)])), {
      'type': 'text',
      'value': 'acht',
      'marks': [
        {'start': 0, 'end': 4},
      ],
    });
  });

  // OUT-008: `value` ist der exakte Kopierwert, `display` nur bei Abweichung.
  test('Zahl: value exakt, display nur wenn gerundet', () async {
    final rounded = await _call('POST', '/tools/unit_converter', {
      'category': 'temperature',
      'value': 100,
      'from': 'celsius',
      'to': 'fahrenheit',
    });
    expect(rounded['value'], closeTo(212, 1e-9));
    expect(rounded['display'], '212');
    final exact = await _call('POST', '/tools/test_slow_counter', {'limit': 5});
    expect(exact.containsKey('display'), isFalse);
  });

  test('CustomOutput → type custom mit kind, data und value (OUT-008)', () {
    final json = outputJson(
      const CustomOutput(
        kind: 'hanoi',
        data: {'moves': 3},
        copy: '1→3',
        display: 'Zug 1: 1→3',
      ),
    );
    expect(json, {
      'type': 'custom',
      'value': '1→3',
      'kind': 'hanoi',
      'data': {'moves': 3},
      'display': 'Zug 1: 1→3',
    });
    expect(
      outputJson(const CustomOutput(kind: 'k', data: {}))['value'],
      isNull,
    );
  });

  test('unbekanntes Tool → 404', () async {
    final response = await _call('POST', '/tools/nope', {});
    expect(response['httpStatus'], 404);
  });

  // TOOL-041: nichts still annehmen, nichts still abschneiden.
  test('unbekanntes Feld → 422 error_field_unknown', () async {
    final response = await _call('POST', '/tools/rotation_rot13', {
      'input': 'abc',
      'extra': 1,
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_field_unknown');
    expect(response['fields'], {'field': 'extra'});
  });

  test('Kommazahl als Index → 422 statt Abschneiden', () async {
    final response = await _call('POST', '/tools/numbersequence_nth', {
      'member': 'primes',
      'position': 1.5,
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_field_integer');
    expect(response['fields'], {'field': 'position'});
  });

  test('Einheiten über REST: 0 °C = 273.15 K', () async {
    final response = await _call('POST', '/tools/unit_converter', {
      'category': 'temperature',
      'value': 0,
      'from': 'celsius',
      'to': 'kelvin',
    });
    expect(response['httpStatus'], 200);
    expect(response['value'], closeTo(273.15, 1e-9));
  });

  test('ServerConfig liest die Variablen aus BUILD-013', () {
    final config = ServerConfig.fromEnvironment({
      'HOST': '0.0.0.0',
      'GCW_JOB_MAX': '5',
      'GCW_JOB_TIMEOUT_MS': '1500',
      'GCW_RUN_SYNC_MS': '300',
      'GCW_ASSET_ROOT': 'x',
    });
    expect(config.host, '0.0.0.0');
    expect(config.maxConcurrentJobs, 5);
    expect(config.jobTimeout, const Duration(milliseconds: 1500));
    expect(config.assetRoot, 'x');
    expect(config.runSyncWait, const Duration(milliseconds: 300));
  });

  test('jede Ausgabeart steht genau einmal im OpenAPI (BUILD-015)', () async {
    final doc = await _call('GET', '/openapi.json');
    final schemas = (doc['components']! as Map)['schemas'] as Map;
    final variants = (schemas['ToolOutput'] as Map)['oneOf'] as List;
    final types = [
      for (final v in variants)
        (((v as Map)['properties'] as Map)['type'] as Map)['enum'],
    ];
    expect(types, [
      ['text'],
      ['number'],
      ['table'],
      ['sections'],
      ['custom'],
      ['binary'],
      ['scenes'],
      ['coordinate'],
      ['coordinates'],
      ['map'],
    ]);
  });

  test('OpenAPI: Feldarten werden zu Typen, Startwerte zu default', () async {
    final doc = await _call('GET', '/openapi.json');
    Map<String, Object?> props(String id) {
      final post = ((doc['paths']! as Map)['/tools/$id'] as Map)['post'] as Map;
      final body = post['requestBody'] as Map;
      final schema = ((body['content'] as Map)['application/json'] as Map);
      return ((schema['schema'] as Map)['properties'] as Map)
          .cast<String, Object?>();
    }

    final seq = props('numbersequence_nth');
    expect(seq['position'], {'type': 'integer', 'minimum': 1, 'default': 1});
    expect((props('affine')['key_b']! as Map)['maximum'], 25);
    final rot = props('rotation_rot13');
    expect((rot['mode']! as Map)['default'], 'encode');
    final alphabet = props('alphabet_values')['alphabet']! as Map;
    expect(alphabet['enum'], containsAll(['az', 'de']));
  });

  test('unbekannter Decoder im Multitool → 422', () async {
    final response = await _call('POST', '/tools/multi_tool', {
      'input': 'abc',
      'decoders': 'rot5\nzzz',
    });
    expect(response['httpStatus'], HttpStatus.unprocessableEntity);
    expect(response['code'], 'error_choice_unknown');
    expect(response['fields'], {'field': 'decoders', 'value': 'zzz'});
  });

  test('OpenAPI beschreibt Eingabe, Ausgabe, Fehler und Jobs', () async {
    final doc = await _call('GET', '/openapi.json');
    final paths = doc['paths']! as Map<String, Object?>;
    final sequences =
        paths['/tools/numbersequence_nth']! as Map<String, Object?>;
    final post = sequences['post']! as Map<String, Object?>;
    final schema =
        (((post['requestBody']! as Map)['content'] as Map)['application/json']
                as Map)['schema']
            as Map;
    expect(schema['additionalProperties'], isFalse);
    expect((schema['properties'] as Map).containsKey('member'), isTrue);
    expect(
      (post['responses']! as Map).keys,
      containsAll(['200', '400', '422']),
    );
    expect(paths.containsKey('/tools/test_slow_counter'), isTrue);
    expect(paths.containsKey('/tools/test_slow_counter/jobs'), isFalse);
    expect(paths.containsKey('/jobs/{id}'), isTrue);
  });
}
