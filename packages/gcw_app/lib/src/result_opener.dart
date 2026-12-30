/// Dateien, Bilder, Farben und Zeilen eines Ergebnisses in einem anderen Tool öffnen.
///
/// Ein Tool nennt dafür nur die Ziele in `opensTools` (TOOL-051). Für Dateien
/// wird ein Ziel angeboten, wenn sein erstes Dateifeld die Datei annimmt; so steht die
/// Datei gleich im richtigen Feld.
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

import 'services.dart';

const _colorTool = 'colors';

final class ResultOpener {
  const ResultOpener(this._from, this._services, this._onOpenTool);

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

  /// Das Tool für Farbwerte, wenn das Ergebnis es öffnen darf.
  ToolDefinition? get colorTarget => _from.opensTools.contains(_colorTool)
      ? _services.toolById(_colorTool)
      : null;

  /// Öffnet eine Farbe wie `#FF8000`.
  Future<void> openColor(String hex) =>
      _onOpenTool(OpenToolAction(_colorTool, {'space': 'hex', 'value': hex}));

  /// Das Ziel der Verweise in einer Tabelle, wenn das Ergebnis es öffnen darf.
  ToolDefinition? linkTarget(TableLinks links) =>
      _from.opensTools.contains(links.toolId)
      ? _services.toolById(links.toolId)
      : null;

  Future<void> openLink(TableLinks links, String value) =>
      _onOpenTool(OpenToolAction(links.toolId, {links.field: value}));

  static FieldSpec? _fileField(ToolDefinition tool) => tool.body.fields
      .where((field) => field.kind is FileFieldKind)
      .firstOrNull;
}
