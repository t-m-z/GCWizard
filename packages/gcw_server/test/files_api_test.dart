/// Server: Dateien als Base64 im JSON, Binär-Ausgabe, Teilergebnisse im Job
/// (ADR-0052, BUILD-029, OUT-012, RUN-033). Echtes HTTP auf Port 0.
library;

import 'dart:convert';
import 'dart:io';

import 'package:gcw_server/server.dart';
import 'package:test/test.dart';

import 'support/slow_counter.dart';

late HttpServer _server;
late HttpClient _client;

/// Antwort als Karte; der HTTP-Status steht unter `httpStatus`.
Future<Map<String, Object?>> _call(
  String method,
  String path, [
  Object? body,
  HttpServer? server,
]) async {
  final request = await _client.openUrl(
    method,
    Uri.parse('http://127.0.0.1:${(server ?? _server).port}$path'),
  );
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(body is String ? body : jsonEncode(body));
  }
  final response = await request.close();
  final raw = await response.transform(utf8.decoder).join();
  final decoded = raw.isEmpty ? <String, Object?>{} : jsonDecode(raw) as Map;
  return {
    'httpStatus': response.statusCode,
    ...decoded.cast<String, Object?>(),
  };
}

Map<String, Object?> _file(String name, List<int> bytes) => {
  'name': name,
  'data': base64Encode(bytes),
};

void main() {
  setUpAll(() async {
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

  group('Datei als Eingabe (BUILD-029)', () {
    test('hex_dump: Base64 im JSON → Text', () async {
      final r = await _call('POST', '/tools/hex_dump', {
        'file': _file('a.txt', 'Hi'.codeUnits),
      });
      expect(r['httpStatus'], 200);
      expect(r['type'], 'text');
      expect(r['value'], contains('a.txt · 2 B'));
      expect(r['value'], contains('48 69'));
    });

    test('Fehler je Fall: kein Base64, fehlende Felder, Datei weg', () async {
      Future<Map<String, Object?>> post(Object? file) =>
          _call('POST', '/tools/hex_dump', {'file': file});
      final bad = await post({'name': 'a', 'data': '%%%'});
      expect([bad['httpStatus'], bad['code']], [422, 'error_field_type']);
      expect(bad['fields'], {'field': 'file'});
      final noData = await post({'name': 'a'});
      expect(noData['code'], 'error_field_type');
      final text = await post('abc');
      expect(text['code'], 'error_field_type');
      final gone = await post({'asset': 'x-0', 'name': 'a', 'size': 1});
      expect([gone['httpStatus'], gone['code']], [422, 'error_file_gone']);
      final missing = await _call('POST', '/tools/hex_dump', {});
      expect(missing['code'], 'error_field_missing');
    });

    test('Datei über der Feldgrenze → 413 error_file_too_large', () async {
      final server = await startServer(
        port: 0,
        config: const ServerConfig(maxBodyBytes: 40000000),
      );
      addTearDown(() => server.close(force: true));
      final r = await _call('POST', '/tools/hex_dump', {
        'file': _file('big', List.filled(26214401, 0)),
      }, server);
      expect(r['httpStatus'], 413);
      expect(r['code'], 'error_file_too_large');
      expect(r['kind'], 'limit');
      expect(r['fields'], {'field': 'file', 'max': 26214400});
    });

    test(
      'Body über maxBodyBytes → 413 payload_too_large, Server lebt',
      () async {
        final small = await startServer(
          port: 0,
          config: const ServerConfig(maxBodyBytes: 1000),
        );
        addTearDown(() => small.close(force: true));
        final r = await _call('POST', '/tools/hex_dump', {
          'file': _file('x', List.filled(2000, 1)),
        }, small);
        expect([r['httpStatus'], r['code']], [413, 'payload_too_large']);
        expect((await _call('GET', '/health', null, small))['httpStatus'], 200);
      },
    );
  });

  group('Binär-Ausgabe (OUT-012)', () {
    // Ein Bild von einem Punkt.
    const flip = {
      'file': {
        'name': 'a.png',
        'data':
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4'
            'nGNoAAAAggCBd81ytgAAAABJRU5ErkJggg==',
      },
    };

    test(
      'image_fliprotate → type binary mit Base64-PNG, ohne display',
      () async {
        final r = await _call('POST', '/tools/image_fliprotate', flip);
        expect(r['httpStatus'], 200);
        expect(r['type'], 'binary');
        expect(r.containsKey('display'), isFalse);
        final value = r['value']! as Map;
        expect(value['mime'], 'image/png');
        expect(value['name'], endsWith('.png'));
        final bytes = base64Decode(value['data']! as String);
        expect(value['size'], bytes.length);
        expect(bytes.take(4), [0x89, 0x50, 0x4e, 0x47]);
      },
    );

    test('Kreislauf: Bild vom Server wieder als Datei einspeisen', () async {
      final image = await _call('POST', '/tools/image_fliprotate', flip);
      final value = image['value']! as Map;
      final dump = await _call('POST', '/tools/hex_dump', {
        'file': {'name': value['name'], 'data': value['data']},
      });
      expect(dump['httpStatus'], 200);
      expect(dump['value'], contains('89 50 4e 47'));
    });

    test('OpenAPI: Datei-Schema, binary-Variante, 413', () async {
      final doc = await _call('GET', '/openapi.json');
      final paths = doc['paths']! as Map;
      final post = (paths['/tools/hex_dump'] as Map)['post'] as Map;
      final schema =
          (((post['requestBody'] as Map)['content'] as Map)['application/json']
                  as Map)['schema']
              as Map;
      final file = (schema['properties'] as Map)['file'] as Map;
      expect(file['type'], 'object');
      expect(((file['properties'] as Map)['data'] as Map)['format'], 'byte');
      expect(file['description'], contains('26214400'));
      expect(schema['required'], ['file']);
      expect((post['responses'] as Map).keys, contains('413'));
    });
  });

  group('Teilergebnisse im Job (RUN-029, RUN-033)', () {
    test(
      '202 und GET liefern `partial`, nie ein vorgezogenes `output`',
      () async {
        final created = await _call('POST', '/tools/test_slow_counter', {
          'limit': 2000000000,
        });
        expect(created['httpStatus'], 202);
        final id = created['id'] as String;
        addTearDown(() => _call('DELETE', '/jobs/$id'));
        expect(created['state'], 'running');
        final partial = created['partial']! as Map;
        expect(partial['type'], 'number');
        expect(created.containsKey('output'), isFalse);

        final status = await _call('GET', '/jobs/$id');
        expect(status['state'], 'running');
        expect((status['partial'] as Map)['type'], 'number');
        expect(status.containsKey('output'), isFalse);
      },
    );

    test('nach Abbruch bleibt das Teilergebnis abrufbar', () async {
      final created = await _call('POST', '/tools/test_slow_counter', {
        'limit': 2000000000,
      });
      final id = created['id'] as String;
      final cancelled = await _call('DELETE', '/jobs/$id');
      expect(cancelled['state'], 'cancelled');
      expect(cancelled['partial'], isA<Map<Object?, Object?>>());
      expect(cancelled.containsKey('output'), isFalse);
      final again = await _call('GET', '/jobs/$id');
      expect(again['partial'], isA<Map<Object?, Object?>>());
    });

    test('schneller Lauf: 200 mit Endergebnis, ohne partial', () async {
      final r = await _call('POST', '/tools/test_slow_counter', {
        'limit': 1000,
      });
      expect(r['httpStatus'], 200);
      expect(r['value'], 1000);
      expect(r.containsKey('partial'), isFalse);
    });

    test('OpenAPI beschreibt partial/output/problem im Job', () async {
      final doc = await _call('GET', '/openapi.json');
      final job = ((doc['paths'] as Map)['/jobs/{id}'] as Map)['get'] as Map;
      final props =
          ((((job['responses'] as Map)['200'] as Map)['content']
                      as Map)['application/json']
                  as Map)['schema']
              as Map;
      expect(
        (props['properties'] as Map).keys,
        containsAll(['partial', 'output', 'problem']),
      );
    });
  });

  test('ServerConfig liest GCW_MAX_BODY_BYTES', () {
    expect(
      ServerConfig.fromEnvironment({'GCW_MAX_BODY_BYTES': '5000'}).maxBodyBytes,
      5000,
    );
    expect(ServerConfig.fromEnvironment({}).maxBodyBytes, 2097152);
  });
}
