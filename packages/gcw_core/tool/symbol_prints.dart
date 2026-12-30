/// Schreibt die Fingerabdrücke aller Symboltabellen neu
/// (`lib/domain/symbol_recognition/table_prints.dart`). Dauert etwa eine halbe
/// Minute. Aufruf in `gcw_core`: `dart run tool/symbol_prints.dart`
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/domain/symbol_recognition/symbol_print.dart';
import 'package:gcw_core/domain/symbol_recognition/symbol_split.dart';
import 'package:gcw_core/domain/symbol_recognition/table_prints.dart';
import 'package:gcw_core/gcw_core.dart';

final class _Files implements AssetSource {
  const _Files();

  @override
  Future<String> loadString(String path) => File(path).readAsString();

  @override
  Future<Uint8List> loadBytes(String path) => File(path).readAsBytes();
}

/// Steht in der Datei vor den Symbolen, damit der Test Änderungen bemerkt.
String tableChecksum(SymbolTableBody body) => getCrc32([
  ...File(body.tablePath).readAsBytesSync(),
  ...utf8.encode(jsonEncode(body.config)),
]).toRadixString(16);

Future<void> main() async {
  final lines = <String>[];
  for (final definition in symbolTableDefinitions) {
    final key = definition.id.substring(symbolTablePrefix.length);
    final body = definition.body as SymbolTableBody;
    // Wörter bekommen eine Nummer statt ihres Textes, daran sind sie nachher
    // zu erkennen. Großschreibung ändert sie nicht.
    const word = '\u0001';
    final table = await SymbolTable.load(
      body,
      const _Files(),
      tableKey: key,
      text: (_) => word,
    );
    final symbols = <List<Object>>[];
    for (final entry in table.entries) {
      final image = readImage(
        FileValue(entry.image!, table.images[entry.image]!),
      );
      if (image is! Ok<Picture>) {
        stdout.writeln('$key: ${entry.image} ist nicht lesbar');
        continue;
      }
      final picture = Brightness.of(image.value);
      // Helle Farben gelten sonst als leeres Blatt.
      final black = picture.values.any((value) => value <= 127) ? 127 : 250;
      final print = SymbolPrint.of(
        picture,
        trimSymbol(
          picture,
          SymbolBox(0, 0, picture.width, picture.height),
          black,
        ),
      );
      symbols.add([
        entry.name,
        entry.code == word
            ? entry.name.replaceAll('_', ' ').trim()
            : entry.code,
        print.cells,
        (print.shape * 1000).round(),
      ]);
    }
    lines.add('"$key":${jsonEncode([tableChecksum(body), ...symbols])}');
  }
  File(tablePrintsPath).writeAsStringSync('{\n${lines.join(',\n')}\n}\n');
  stdout.writeln('${lines.length} Tabellen');
}
