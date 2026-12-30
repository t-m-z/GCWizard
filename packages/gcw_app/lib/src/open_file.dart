/// Dateien und Bilder eines Ergebnisses in einem anderen Tool öffnen.
///
/// Ein Tool nennt dafür nur die Ziele in `opensTools` (TOOL-051). Angeboten
/// wird ein Ziel, wenn sein erstes Dateifeld die Datei annimmt; so steht die
/// Datei gleich im richtigen Feld.
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

import 'services.dart';

final class FileOpener {
  const FileOpener(this._from, this._services, this._onOpenTool);

  final ToolDefinition _from;
  final AppServices _services;
  final Future<void> Function(OpenToolAction action) _onOpenTool;

  /// Tools, die eine Datei mit diesem Namen und Typ öffnen können.
  List<ToolDefinition> targets(String name, String? mime) {
    final file = FileValue(name, Uint8List(0), mime: mime);
    return [
      for (final id in _from.opensTools)
        if (_services.toolById(id) case final target?)
          if (_fileField(target) case FieldSpec(:final FileFieldKind kind)
              when kind.accepts(file))
            target,
    ];
  }

  Future<void> open(ToolDefinition target, FileValue file) {
    final field = _fileField(target)!;
    return _onOpenTool(
      OpenToolAction(target.id, {
        // Eine Datei liest man beim Entschlüsseln, außer das Feld sagt es anders.
        if (target.codec) modeKey: field.mode ?? 'decode',
        field.id: file,
      }),
    );
  }

  static FieldSpec? _fileField(ToolDefinition tool) => tool.body.fields
      .where((field) => field.kind is FileFieldKind)
      .firstOrNull;
}
