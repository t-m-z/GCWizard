/// Was die Seiten von `wherigo` gemeinsam brauchen: Inhalt, Dateien, Texte.
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/file_problem.dart';
import '../../../src/l10n.dart';
import '../../../src/views/tool_view.dart';

/// Feste Werte aus dem Lua-Code, die es übersetzt gibt.
const _values = {
  'true',
  'false',
  'Text',
  'MultipleChoice',
  'TrueFalse',
  'Countdown',
  'Interval',
  'Male',
  'Female',
  'It',
  'Player',
  'OnEnter',
  'Always',
  'OnProximity',
  'Number',
  'String',
  'Flag',
};

/// Angaben, in denen solche Werte stehen. In Namen und Texten bleibt alles, wie
/// es ist.
const _translatedRows = {
  'visible',
  'active',
  'logging',
  'locked',
  'opened',
  'complete',
  'type',
  'input_type',
  'gender',
  'show_objects',
  'container',
};

/// Angaben mit Namen anderer Einträge.
const _references = {'container', 'medium', 'icon', 'location'};

/// Der Inhalt einer Cartridge samt ihrer Datei.
final class CartridgeReading {
  CartridgeReading(this.content, this._file, this.controller);

  final CartridgeContent content;
  final FileValue? _file;
  final ToolViewController controller;

  /// Ob auch technische Angaben zu sehen sind; gilt für alle Seiten.
  final technical = ValueNotifier(false);

  final _media = <String, FileValue?>{};

  late final _entries = {
    for (final entries in content.sections.values)
      for (final entry in entries)
        if (entry.name.isNotEmpty) entry.lua: entry,
  };

  late final _mediaByLua = {
    for (final entry in entries(CartridgeSection.media)) entry.lua: entry,
  };

  String get locale => controller.locale;

  String text(String name) => tr(locale, 'wherigo.$name');

  List<CartridgeEntry> entries(CartridgeSection section) =>
      content.sections[section] ?? const [];

  /// Die Bytes der Cartridge; `null`, wenn sie nicht mehr da ist, etwa nach
  /// einem Neustart, oder inzwischen eine andere gewählt ist.
  late final Uint8List? bytes = switch (_file) {
    final file? when file.size == content.size => file.bytes,
    _ => null,
  };

  /// Der Name im Spiel zu einem Namen im Code.
  String nameOf(String lua) => _entries[lua]?.name ?? lua;

  CartridgeEntry? mediumOf(String lua) => _mediaByLua[lua];

  /// Die Datei eines Mediums. Immer dasselbe Objekt, damit ein Bild beim Rollen
  /// nicht neu entpackt wird.
  FileValue? file(CartridgeEntry entry) => switch (bytes) {
    final bytes? => _media['${entry.object?.offset}'] ??= cartridgeMedia(
      bytes,
      entry,
    ),
    null => null,
  };

  String value(CartridgeRow row) {
    if (_translatedRows.contains(row.name) && _values.contains(row.value)) {
      return text('value_${row.value}');
    }
    if (_references.contains(row.name)) return nameOf(row.value);
    return row.value;
  }

  String coordinate(CartridgePoint point) {
    final format =
        coordinateFormatByKey(controller.coordinateFormat ?? '') ??
        catalogs.defaultFormat!;
    return format.format(
      Coordinate(point.latitude, point.longitude),
      format.options(),
    );
  }

  Future<void> save(BuildContext context, FileValue file) async {
    try {
      await controller.saveFile?.call(file);
    } on Object catch (error, stack) {
      if (context.mounted) {
        reportFileProblem(
          context,
          tr(locale, 'file_save_failed'),
          error,
          stack,
        );
      }
    }
  }
}
