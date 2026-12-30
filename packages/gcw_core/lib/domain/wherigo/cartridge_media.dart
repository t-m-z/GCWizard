/// Dateien aus einer Cartridge zum Anzeigen und Speichern.
library;

import 'dart:typed_data';

import '../../src/files.dart';
import '../files/file_type.dart';
import 'cartridge.dart';

/// Die Datei zu einem Medium, `null` wenn die Cartridge keine enthält.
FileValue? cartridgeMedia(Uint8List cartridge, CartridgeEntry entry) {
  final object = entry.object;
  if (object == null || object.length == 0) return null;
  final bytes = Uint8List.sublistView(
    cartridge,
    object.offset,
    object.offset + object.length,
  );
  // Der Typ in der Cartridge stimmt nicht immer.
  final type = fileTypeOf(bytes);
  return FileValue(_fileName(entry, type.extension), bytes, mime: type.mime);
}

String _fileName(CartridgeEntry entry, String found) {
  final row = entry.details.where((row) => row.name == 'file_name').firstOrNull;
  final number = entry.details.where((row) => row.name == 'number').firstOrNull;
  final name = (row?.value ?? '')
      .split(RegExp(r'[/\\]'))
      .last
      .replaceAll(RegExp(r'[\x00-\x1F<>:"|?*]'), '_')
      .trim();
  if (name.isNotEmpty && !name.startsWith('.')) return name;
  final extension = entry.object?.type ?? '';
  return '${number?.value ?? 'media'}.${extension.isEmpty ? found : extension}';
}

/// Alle Medien als ZIP-Datei. Gleiche Namen bekommen eine Nummer.
FileValue cartridgeMediaZip(Uint8List cartridge, CartridgeContent content) {
  final names = <String>{};
  final files = <({String name, Uint8List bytes})>[];
  for (final entry in content.sections[CartridgeSection.media]!) {
    final file = cartridgeMedia(cartridge, entry);
    if (file == null) continue;
    var name = file.name;
    final dot = name.lastIndexOf('.');
    for (var i = 2; !names.add(name.toLowerCase()); i++) {
      name = dot < 1
          ? '${file.name} ($i)'
          : '${file.name.substring(0, dot)} ($i)${file.name.substring(dot)}';
    }
    files.add((name: name, bytes: file.bytes));
  }
  return FileValue('media.zip', zipFiles(files), mime: 'application/zip');
}

/// Der übersetzte Lua-Code, wie er in der Cartridge steht.
FileValue? cartridgeBytecode(Uint8List cartridge, CartridgeContent content) {
  final code = content.bytecode;
  if (code == null) return null;
  return FileValue(
    'cartridge.luac',
    Uint8List.sublistView(cartridge, code.offset, code.offset + code.length),
    mime: 'application/octet-stream',
  );
}
