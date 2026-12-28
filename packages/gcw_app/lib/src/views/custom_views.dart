/// Zugriff auf die eigenen Views und Symbol-Maler der Tools (ADR-0047/0051).
///
/// Diese Datei **zählt keine Tools auf** (ARCH-034). Welche Tools eine View
/// oder einen Maler haben, steht in der generierten, deferred
/// `tools/generated/custom_views.g.dart` (NAV-016); der Generator liest dafür
/// die Ordner `gcw_app/lib/tools/<kategorie>/<id>/{view,painter}.dart`.
///
/// Laden ist asynchron (Web: eigenes Teilprogramm je View). Darum gibt es zwei
/// Wege: [ensureCustomView] lädt und merkt sich die View, [customViewFor]
/// liefert die **schon geladene** View sofort oder `null`. Wer `null`
/// bekommt, zeigt den Standard (Formular, Text) oder einen Platzhalter.
library;

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import '../../tools/generated/custom_views.g.dart';
import 'symbol_painter.dart';
import 'tool_view.dart';

final Map<String, ToolViewBuilder> _views = {};
final Map<String, SymbolPainterBuilder> _painters = {};

/// Lader der Module. Tests ersetzen ihn, um „lädt noch“ und Ladefehler zu
/// prüfen (siehe [resetViewCache]).
@visibleForTesting
Future<ToolViewBuilder> Function(String id) viewModuleLoader =
    loadCustomViewModule;

@visibleForTesting
Future<SymbolPainterBuilder> Function(String id) painterModuleLoader =
    loadSymbolPainterModule;

/// Setzt Cache und Lader zurück (nur Tests).
@visibleForTesting
void resetViewCache() {
  _views.clear();
  _painters.clear();
  viewModuleLoader = loadCustomViewModule;
  painterModuleLoader = loadSymbolPainterModule;
}

/// Gibt es für dieses Tool eine eigene View (laut Generator)? Sofort, ohne
/// zu laden. Nur `CustomBody`-Tools können eine View haben.
bool hasCustomView(ToolDefinition definition) =>
    definition.body is CustomBody && customViewIds.contains(definition.id);

/// Gibt es für dieses Tool einen Symbol-Maler (laut Generator)?
bool hasSymbolPainter(ToolDefinition definition) =>
    definition.body is SymbolTableBody &&
    symbolPainterIds.contains(definition.id);

/// Die **bereits geladene** View eines Tools oder `null` (keine View oder noch
/// nicht geladen). Startet kein Laden.
ToolViewBuilder? customViewFor(ToolDefinition definition) =>
    hasCustomView(definition) ? _views[definition.id] : null;

/// Der **bereits geladene** Maler oder `null`.
SymbolPainterBuilder? symbolPainterFor(ToolDefinition definition) =>
    hasSymbolPainter(definition) ? _painters[definition.id] : null;

/// Lädt die View (einmal) und liefert sie; `null`, wenn das Tool keine hat.
/// Ein Ladefehler (z. B. Teilprogramm im Web nicht erreichbar) wird **nicht**
/// verschluckt und nicht gemerkt: Er geht an den Aufrufer, der Standard
/// zeigt und den nächsten Versuch beim erneuten Öffnen zulässt (Q1).
Future<ToolViewBuilder?> ensureCustomView(ToolDefinition definition) async {
  if (!hasCustomView(definition)) return null;
  final known = _views[definition.id];
  if (known != null) return known;
  final view = await viewModuleLoader(definition.id);
  return _views[definition.id] = view;
}

/// Lädt den Maler (einmal) und liefert ihn; `null`, wenn das Tool keinen hat.
Future<SymbolPainterBuilder?> ensureSymbolPainter(
  ToolDefinition definition,
) async {
  if (!hasSymbolPainter(definition)) return null;
  final known = _painters[definition.id];
  if (known != null) return known;
  final painter = await painterModuleLoader(definition.id);
  return _painters[definition.id] = painter;
}
