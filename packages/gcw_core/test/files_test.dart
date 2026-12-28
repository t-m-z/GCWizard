// Dateien, Bilder und der Dateispeicher (ADR-0052, TOOL-054…057, NAV-035…037, OUT-010…012, NAV-029).
//
// Alles ohne Flutter und ohne Plattform: Bytes rein, Bytes raus.
import 'dart:convert';
import 'dart:typed_data';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/images/checker_image/png.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

FileValue file(String name, List<int> bytes, {String? mime}) =>
    FileValue(name, Uint8List.fromList(bytes), mime: mime);

const _spec = FieldSpec('f', 'f.label', FileFieldKind());

Result<FieldValues> check(Object? value, [FieldSpec spec = _spec]) =>
    validateValues([spec], {'f': ?value});

String? errorCode(Result<FieldValues> r) => switch (r) {
  Err(:final error) => error.code,
  Ok() => null,
};

void main() {
  group('FileValue', () {
    test('Endung klein ohne Punkt; leer ohne Endung', () {
      expect(file('Bild.PNG', []).extension, 'png');
      expect(file('a.tar.gz', []).extension, 'gz');
      expect(file('README', []).extension, '');
      expect(file('ende.', []).extension, '');
    });

    test('toJson enthält nur Metadaten, nie Bytes (NAV-035)', () {
      final json = file('a.bin', [1, 2, 3], mime: 'x/y').toJson();
      expect(json, {'name': 'a.bin', 'size': 3, 'mime': 'x/y'});
      expect(
        jsonEncode({'f': file('a.bin', List.filled(1000, 7))}).length,
        lessThan(60),
      );
    });
  });

  group('AssetStore und AssetRef (NAV-029, A-37)', () {
    test('put → resolve; der Verweis trägt nur Metadaten', () {
      final store = AssetStore(namespace: 't1');
      final ref = store.put(file('a.bin', [1, 2], mime: 'x/y'));
      expect(ref.size, 2);
      expect(ref.name, 'a.bin');
      expect(store.resolve(ref)!.bytes, [1, 2]);
      expect(jsonEncode(ref), contains('"asset"'));
      expect(jsonEncode(ref), isNot(contains('bytes')));
    });

    test('JSON-Form (nach Neustart) lässt sich lesen und auflösen', () {
      final store = AssetStore(namespace: 't1');
      final ref = store.put(file('a.bin', [9]));
      final json = jsonDecode(jsonEncode(ref)) as Map<String, Object?>;
      expect(AssetRef.tryParse(json), ref);
      expect(AssetRef.tryParse({'name': 'x'}), isNull);
      expect(AssetRef.tryParse('text'), isNull);
      expect(store.load({'f': json})['f'], isA<FileValue>());
    });

    test('anderer Speicher / geleerter Speicher: nicht auflösbar', () {
      final a = AssetStore(namespace: 'a');
      final b = AssetStore(namespace: 'b');
      final ref = a.put(file('x', [1]));
      expect(b.resolve(ref), isNull);
      a.clear();
      expect(a.resolve(ref), isNull);
      expect(a.count, 0);
    });

    test('ein veralteter Verweis löst nie in eine andere Datei auf', () {
      final store = AssetStore(namespace: 'n');
      final ref = store.put(file('a.bin', [1, 2, 3]));
      final fake = AssetRef(ref.id, name: 'b.bin', size: 3);
      final wrongSize = AssetRef(ref.id, name: 'a.bin', size: 4);
      expect(store.resolve(fake), isNull);
      expect(store.resolve(wrongSize), isNull);
    });

    test('keep: FileValue → AssetRef; load: AssetRef → FileValue', () {
      final store = AssetStore();
      final kept = store.keep({
        'f': file('a', [1]),
        'n': 5,
      });
      expect(kept['f'], isA<AssetRef>());
      expect(kept['n'], 5);
      expect(jsonEncode(kept), isNot(contains('"data"')));
      final loaded = store.load(kept);
      expect((loaded['f']! as FileValue).bytes, [1]);
    });

    test('load lässt Unauflösbares als AssetRef stehen', () {
      final gone = const AssetRef('x-0', name: 'a', size: 1);
      expect(AssetStore().load({'f': gone})['f'], gone);
    });

    test('adopt: Kopie bekommt eigene Exemplare im neuen Speicher', () {
      final from = AssetStore(namespace: 'from');
      final to = AssetStore(namespace: 'to');
      final kept = from.keep({
        'f': file('a', [1, 2]),
      });
      final adopted = to.adopt(kept, from);
      final ref = adopted['f']! as AssetRef;
      expect(ref.id, startsWith('to-'));
      expect(to.resolve(ref)!.bytes, [1, 2]);
      from.clear(); // Quelle weg, Kopie bleibt
      expect(to.resolve(ref), isNotNull);
    });
  });

  group('FileFieldKind in validateValues (TOOL-055…057, BUILD-029)', () {
    test('FileValue und Server-JSON (Base64) ergeben dieselbe Datei', () {
      final direct = check(file('a.txt', [104, 105]));
      final json = check({
        'name': 'a.txt',
        'data': base64Encode([104, 105]),
      });
      for (final r in [direct, json]) {
        final f = (r as Ok<FieldValues>).value.file('f');
        expect(f.name, 'a.txt');
        expect(f.bytes, [104, 105]);
      }
    });

    test('fehlend → error_field_missing; falscher Typ → error_field_type', () {
      expect(errorCode(check(null)), 'error_field_missing');
      expect(errorCode(check('text')), 'error_field_type');
      expect(errorCode(check({'name': 'a'})), 'error_field_type'); // ohne data
      expect(errorCode(check({'name': '', 'data': ''})), 'error_field_type');
      expect(
        errorCode(check({'name': 'a', 'data': '%%%kein-base64'})),
        'error_field_type',
      );
    });

    test('unaufgelöster Verweis → error_file_gone mit Feldnamen (NAV-037)', () {
      final gone = const AssetRef('x-0', name: 'a', size: 1);
      final r = check(gone);
      expect(errorCode(r), 'error_file_gone');
      expect((r as Err).error.fields, {'field': 'f'});
      expect(errorCode(check(gone.toJson())), 'error_file_gone');
    });

    test('maxBytes → error_file_too_large (limit/size)', () {
      const spec = FieldSpec('f', 'l', FileFieldKind(maxBytes: 3));
      expect(errorCode(check(file('a', [1, 2, 3]), spec)), isNull);
      final r = check(file('a', [1, 2, 3, 4]), spec) as Err<FieldValues>;
      expect(r.error.code, 'error_file_too_large');
      expect(r.error.kind, ErrorKind.limit);
      expect(r.error.limitKind, LimitKind.size);
    });

    test('Filter wie `accept`: Endung ODER MIME; ohne Filter alles', () {
      const spec = FieldSpec(
        'f',
        'l',
        FileFieldKind(extensions: ['png'], mimeTypes: ['image/jpeg', 'text/*']),
      );
      expect(errorCode(check(file('a.PNG', []), spec)), isNull);
      expect(errorCode(check(file('x', [], mime: 'image/jpeg'), spec)), isNull);
      expect(errorCode(check(file('x', [], mime: 'text/plain'), spec)), isNull);
      expect(
        errorCode(check(file('x.bin', [], mime: 'application/zip'), spec)),
        'error_file_type',
      );
      expect(errorCode(check(file('x.bin', []), spec)), 'error_file_type');
      expect(errorCode(check(file('x.bin', []))), isNull); // kein Filter
    });
  });

  group('BinaryOutput (OUT-010, OUT-006, A-33)', () {
    test('copy == null; display beschreibt, ohne Locale', () {
      final out = BinaryOutput(
        Uint8List(123),
        mime: 'image/png',
        name: 'a.png',
      );
      expect(out.copy, isNull);
      expect(out.display, 'a.png · 123 B');
      expect(out.isImage, isTrue);
      expect(BinaryOutput(Uint8List(0), mime: 'x/y').display, 'x/y · 0 B');
      expect(BinaryOutput(Uint8List(0), mime: 'x/y').isImage, isFalse);
    });

    test('toFile gibt Name, Bytes und MIME weiter', () {
      final f = BinaryOutput(
        Uint8List.fromList([1]),
        mime: 'image/png',
        name: 'a.png',
      ).toFile();
      expect(
        [f.name, f.mime, f.bytes],
        [
          'a.png',
          'image/png',
          [1],
        ],
      );
    });

    test('in SectionsOutput fehlt der Abschnitt im Kopiertext', () {
      final out = SectionsOutput([
        (labelKey: 'a', output: const TextOutput('x')),
        (labelKey: 'b', output: BinaryOutput(Uint8List(1), mime: 'a/b')),
      ]);
      expect(out.copy, 'x');
    });
  });

  group('hex_dump (Datei → Text)', () {
    test('Kopfzeile, Offset, Hex und ASCII', () async {
      final out = await runOk('hex_dump', {
        'file': file('a.txt', 'Hello, World!\n'.codeUnits),
      });
      final lines = (out as TextOutput).value.split('\n');
      expect(lines.first, 'a.txt · 14 B');
      expect(lines[1], startsWith('00000000  48 65 6c 6c 6f 2c 20 57'));
      expect(lines[1], endsWith('|Hello, World!.|'));
    });

    test('leere Datei und Kürzung ab 1024 Bytes', () async {
      final empty = await runOk('hex_dump', {'file': file('e', [])});
      expect((empty as TextOutput).value, 'e · 0 B');
      final big = await runOk('hex_dump', {
        'file': file('b', List.filled(2000, 1)),
      });
      final lines = (big as TextOutput).value.split('\n');
      expect(lines, hasLength(1 + 64 + 1));
      expect(lines.last, '… +976 B');
    });

    test('über 1 MiB: error_file_too_large, Tool läuft nicht', () async {
      final e = await runErr('hex_dump', {
        'file': file('big', List.filled(1048577, 0)),
      });
      expect(e.code, 'error_file_too_large');
    });

    test('Datei per Server-JSON (Base64) und weg gewesener Verweis', () async {
      final ok = await runOk('hex_dump', {
        'file': {
          'name': 'x',
          'data': base64Encode([65]),
        },
      });
      expect((ok as TextOutput).value, contains('41'));
      final gone = await runErr('hex_dump', {
        'file': const AssetRef('t-0', name: 'x', size: 1),
      });
      expect(gone.code, 'error_file_gone');
      expect(gone.fields['field'], 'file');
    });
  });

  group('checker_image (Bild-Ausgabe, Tool → Tool)', () {
    test('liefert ein gültiges PNG als BinaryOutput', () async {
      final out = await runOk('checker_image', {
        'cells': 2,
        'scale': 3,
      }) as BinaryOutput;
      expect(out.mime, 'image/png');
      expect(out.name, 'checker-2x2.png');
      expect(out.copy, isNull);
      final problems = pngProblems(out.bytes);
      expect(problems, isEmpty, reason: problems.join('; '));
      final header = ByteData.sublistView(out.bytes, 16, 24);
      expect([header.getUint32(0), header.getUint32(4)], [6, 6]);
    });

    test('Standardwerte 8 × 8 Felder, Grenzen werden geprüft', () async {
      final out = await runOk('checker_image', {}) as BinaryOutput;
      expect(ByteData.sublistView(out.bytes, 16, 20).getUint32(0), 64);
      final e = await runErr('checker_image', {'cells': 0});
      expect(e.code, 'error_field_range');
    });

    test('große Bilder: mehrere Deflate-Blöcke bleiben gültig', () async {
      final out = await runOk('checker_image', {
        'cells': 32,
        'scale': 16,
      }) as BinaryOutput;
      expect(out.bytes.length, greaterThan(65535));
      expect(pngProblems(out.bytes), isEmpty);
    });

    test('Aktion „In Hex-Dump öffnen“ gibt die Datei mit (NAV-029)', () async {
      final entry = toolEntries.firstWhere((e) => e.id == 'checker_image');
      final out = await runOk('checker_image', {'cells': 1, 'scale': 1});
      final actions = entry.openActionsFor({'cells': 1, 'scale': 1}, out);
      expect(actions.map((a) => a.toolId), ['hex_dump']);
      final handed = actions.single.values['file']! as FileValue;
      expect(handed.name, 'checker-1x1.png');
      // …und das Ziel nimmt sie an.
      final dump = await runOk('hex_dump', actions.single.values);
      expect((dump as TextOutput).value, contains('89 50 4e 47'));
    });
  });
}

/// Prüft Signatur, Blocklängen, CRCs und die Adler-Summe eines PNG.
List<String> pngProblems(Uint8List png) {
  final problems = <String>[];
  const signature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  if (!png
      .take(8)
      .toList()
      .asMap()
      .entries
      .every((e) => e.value == signature[e.key])) {
    problems.add('Signatur');
  }
  final data = ByteData.sublistView(png);
  var offset = 8;
  final types = <String>[];
  final idat = BytesBuilder();
  while (offset < png.length) {
    final length = data.getUint32(offset);
    final type = String.fromCharCodes(png.sublist(offset + 4, offset + 8));
    final body = png.sublist(offset + 8, offset + 8 + length);
    final crc = data.getUint32(offset + 8 + length);
    if (crc32(Uint8List.fromList([...type.codeUnits, ...body])) != crc) {
      problems.add('CRC $type');
    }
    types.add(type);
    if (type == 'IDAT') idat.add(body);
    offset += 12 + length;
  }
  if (types.join(',') != 'IHDR,IDAT,IEND') problems.add('Blöcke $types');
  // zlib: Kopf, Blöcke, Adler-32 der entpackten Daten.
  final z = idat.takeBytes();
  final raw = BytesBuilder();
  var p = 2;
  var last = false;
  while (!last && p < z.length - 4) {
    last = z[p] == 1;
    final len = z[p + 1] | (z[p + 2] << 8);
    if ((len ^ 0xffff) != (z[p + 3] | (z[p + 4] << 8))) problems.add('NLEN');
    raw.add(z.sublist(p + 5, p + 5 + len));
    p += 5 + len;
  }
  final unpacked = raw.takeBytes();
  if (ByteData.sublistView(z).getUint32(p) != adler32(unpacked)) {
    problems.add('Adler');
  }
  return problems;
}
