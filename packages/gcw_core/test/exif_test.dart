/// Metadaten aus Bildern: Exif, XMP, Kommentare, Position.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show ZLibEncoder;
import 'package:gcw_core/domain/image_metadata/xmp.dart';
import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<Map<String, ToolOutput>> _show(FileValue file) async {
  final output = await runOk('exif', {'file': file});
  return {
    for (final (:labelKey, :output) in (output as SectionsOutput).sections)
      labelKey: output,
  };
}

Map<String, String> _rows(ToolOutput? output) => {
  for (final row in (output! as TableOutput).rows) row[0]: row[1],
};

FileValue _resource(String name) =>
    FileValue(name, File('test/resources/metadata/$name').readAsBytesSync());

final _small = cellsPng('a.png', 2, 2, [0, 1, 1, 0], [0, 0xFFFFFF], scale: 1);

List<int> _long(int value) => [
  value >> 24 & 0xFF,
  value >> 16 & 0xFF,
  value >> 8 & 0xFF,
  value & 0xFF,
];

/// PNG mit weiteren Abschnitten vor dem Bild.
FileValue _png(List<(String, List<int>)> chunks) => FileValue(
  'a.png',
  Uint8List.fromList([
    ..._small.bytes.take(33),
    for (final (type, content) in chunks) ...[
      ..._long(content.length),
      ...ascii.encode(type),
      ...content,
      0, 0, 0, 0, //
    ],
    ..._small.bytes.skip(33),
  ]),
);

/// JPEG-Anfang mit [content] im Abschnitt [marker].
FileValue _jpeg(int marker, List<int> content) => FileValue(
  'a.jpg',
  Uint8List.fromList([
    0xFF, 0xD8, 0xFF, marker, //
    content.length + 2 >> 8, content.length + 2 & 0xFF, ...content,
    0xFF, 0xD9,
  ]),
);

void main() {
  test('Fotos mit Position', () async {
    final photo = await _show(_resource('test1.jpg'));
    final position = (photo['exif.position']! as CoordinateOutput).coordinate;
    expect(position.latitude, closeTo(37.885, 1e-9));
    expect(position.longitude, closeTo(-122.6225, 1e-9));
    expect(photo['result.map'], isA<MapOutput>());
    expect((photo['exif.thumbnail']! as BinaryOutput).bytes, hasLength(10430));
    expect(_rows(photo['exif.section_file']), {
      'exif.name': 'test1.jpg',
      'exif.type': 'image/jpeg',
      'exif.bytes': '27521',
      'exif.width': '180',
      'exif.height': '135',
    });
    expect(
      _rows(photo['exif.section_gps'])['GPSLatitude'],
      '37, 531/10 (53.1), 0',
    );

    final nikon = await _show(_resource('DSCN0010.jpg'));
    final place = (nikon['exif.position']! as CoordinateOutput).coordinate;
    expect(place.latitude, closeTo(43.467448, 1e-6));
    expect(_rows(nikon['exif.section_xmp']), {'MicrosoftPhoto:Rating': '0'});
    expect(_rows(nikon['exif.section_exif'])['MakerNote'], '3298 Bytes');
  });

  test('Angaben zur Aufnahme', () async {
    final photo = await _show(_resource('test2.jpg'));
    final image = _rows(photo['exif.section_image']);
    expect(image['Make'], 'Apple');
    expect(image['Model'], 'iPhone 4S');
    expect(image['DateTime'], '2012:12:23 14:47:49');
    final exif = _rows(photo['exif.section_exif']);
    expect(exif['ExposureTime'], '1/120 (0.00833333)');
    expect(exif['ApertureValue'], '4312/1707 (2.52607)');
    expect(exif['FocalLengthIn35mmFilm'], '35');
    expect(exif['ExifImageWidth'], '1319');
    expect(exif['ExifVersion'], '0221');
    expect(exif['Flash'], '16 (Flash did not fire, compulsory flash mode)');
  });

  test('nennt Bytes hinter dem Bildende', () async {
    final rows = _rows(
      (await _show(_resource('zip_bg.jpg')))['exif.section_file'],
    );
    expect(rows['exif.appended'], '11729');
  });

  test('Texte in PNG', () async {
    final shown = await _show(
      _png([
        ('tEXt', latin1.encode('Title\x00Grün')),
        (
          'zTXt',
          [
            ...latin1.encode('Comment\x00\x00'),
            ...const ZLibEncoder().encodeBytes(utf8.encode('N 51 12.345')),
          ],
        ),
        ('iTXt', utf8.encode('Author\x00\x00\x00de\x00Autor\x00Jürgen €')),
        ('tIME', [7, 232, 2, 3, 4, 5, 6]),
      ]),
    );
    expect(_rows(shown['exif.section_texts']), {
      'Title': 'Grün',
      'Comment': 'N 51 12.345',
      'Author': 'Jürgen €',
    });
    expect(_rows(shown['exif.section_format']), {
      'tIME': '2024-02-03 04:05:06',
    });
  });

  test('Kommentare in JPEG und GIF', () async {
    final jpeg = await _show(_jpeg(0xFE, utf8.encode('Größe\r\n5\x00')));
    expect(jpeg['exif.comment']!.display, 'Größe\n5');
    final gif = FileValue(
      'a.gif',
      Uint8List.fromList([
        ...ascii.encode('GIF89a'), 1, 0, 1, 0, 0, 0, 0, //
        0x21, 0xFE, 3, ...ascii.encode('Hal'), 2, ...ascii.encode('lo'), 0,
        0x3B,
      ]),
    );
    expect((await _show(gif))['exif.comment']!.display, 'Hallo');
  });

  test('XMP: Listen, Attribute, Position', () async {
    const xml = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/"><rdf:RDF>
<!-- <dc:nichts>x</dc:nichts> -->
<rdf:Description rdf:about="" xmlns:dc="http://purl.org/dc" xmp:Rating='3'
 exif:GPSLatitude="51,30,36N" exif:GPSLongitude="7,27.5W">
<dc:title><rdf:Alt><rdf:li xml:lang="x-default">Fuchs &amp; Hase &#x20AC;</rdf:li></rdf:Alt></dc:title>
<dc:subject><rdf:Bag><rdf:li>eins</rdf:li><rdf:li>zwei</rdf:li></rdf:Bag></dc:subject>
<xmpMM:History><rdf:Seq><rdf:li stEvt:action="saved"/></rdf:Seq></xmpMM:History>
</rdf:Description></rdf:RDF></x:xmpmeta>''';
    final entries = {for (final e in readXmp(xml)) e.name: e.value};
    expect(entries, {
      'xmp:Rating': '3',
      'exif:GPSLatitude': '51,30,36N',
      'exif:GPSLongitude': '7,27.5W',
      'dc:title': 'Fuchs & Hase €',
      'dc:subject': 'eins, zwei',
      'stEvt:action': 'saved',
    });
    final shown = await _show(
      _jpeg(0xE1, utf8.encode('http://ns.adobe.com/xap/1.0/\x00$xml')),
    );
    final place = (shown['exif.position']! as CoordinateOutput).coordinate;
    expect(place.latitude, closeTo(51.51, 1e-9));
    expect(place.longitude, closeTo(-7.458333333, 1e-9));
    // Auch der Ortsname kann eine Koordinate sein.
    final named = await _show(
      _jpeg(
        0xE1,
        utf8.encode(
          '<x:xmpmeta><Iptc4xmpCore:Location>N 51° 30.600 E 007° 27.500'
          '</Iptc4xmpCore:Location></x:xmpmeta>',
        ),
      ),
    );
    expect(named, contains('exif.position'));
  });

  group('beschädigte Dateien', () {
    /// Exif mit einem Verzeichnis, big endian.
    FileValue exif(List<List<int>> entries, {int next = 0}) => _jpeg(0xE1, [
      ...ascii.encode('Exif\x00\x00MM\x00*'), 0, 0, 0, 8, //
      0, entries.length,
      for (final entry in entries) ...entry,
      ..._long(next),
    ]);

    test('Verweise ins Leere und im Kreis', () async {
      final shown = await _show(
        exif([
          [1, 15, 0, 2, 0, 0, 0, 3, ...ascii.encode('ab\x00\x00')], // Make
          [1, 16, 0, 2, 0, 0, 0, 99, 0, 0, 99, 99], // Model, zu weit
          [0x87, 0x69, 0, 4, 0, 0, 0, 1, 0, 0, 0, 8], // Exif → sich selbst
        ], next: 8),
      );
      expect(_rows(shown['exif.section_image']), {'Make': 'ab'});
      expect(shown, isNot(contains('exif.section_exif')));
    });

    test('jede Länge des Fotos', () async {
      final bytes = _resource('test2.jpg').bytes;
      for (var length = 12; length < 1200; length += 7) {
        final event = await runTool('exif', {
          'file': FileValue('a.jpg', Uint8List.sublistView(bytes, 0, length)),
        });
        expect(event, isA<RunDone>(), reason: '$length');
      }
    });

    test('kein Bild', () async {
      final error = await runErr('exif', {
        'file': FileValue('a.txt', utf8.encode('Hallo')),
      });
      expect(error.code, 'error_file_type');
    });
  });
}
