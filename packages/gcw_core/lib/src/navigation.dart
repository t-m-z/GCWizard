/// Daten der Navigation: Tool→Tool-Aktion, Frame, Tab-Vorschau, QR-Grenze
/// (ADR-0048, ADR-0049; NAV-023–032). Flutterfrei, nur Datenklassen.
library;

import 'dart:convert';

import 'output.dart';

/// Ein Tool bittet den Rahmen, ein anderes Tool im selben Tab zu öffnen
/// (NAV-023). Reine Daten: kein Tool importiert ein anderes. Das Ziel muss in
/// `ToolDefinition.opensTools` des Quelltools stehen. `values` sind Rohwerte
/// des Ziels (wie im Deeplink) und werden dort wie jede Eingabe geprüft.
final class OpenToolAction {
  final String toolId;
  final Map<String, Object?> values;
  const OpenToolAction(this.toolId, [this.values = const {}]);

  @override
  bool operator ==(Object other) =>
      other is OpenToolAction &&
      other.toolId == toolId &&
      jsonEncode(other.values) == jsonEncode(values);

  @override
  int get hashCode => Object.hash(toolId, jsonEncode(values));

  @override
  String toString() => 'OpenToolAction($toolId, $values)';
}

/// Eine Ebene im Navigationsstapel eines Tabs (NAV-024).
final class ToolFrame {
  final String frameId;
  final String toolId;
  final Map<String, Object?> values;
  ToolFrame(this.frameId, this.toolId, Map<String, Object?> values)
    : values = Map.of(values);
}

/// Reiner Text für das Tabs-Sheet (NAV-031). Keine View, kein Lauf.
final class TabPreview {
  final String title;
  final String? subtitle;
  final List<String> lines;

  /// Name eines Symbols (z. B. Kategorie); die App ordnet es zu.
  final String? icon;
  const TabPreview(
    this.title, {
    this.subtitle,
    this.lines = const [],
    this.icon,
  });

  @override
  String toString() => 'TabPreview($title, $subtitle, $lines, $icon)';
}

/// Standardvorschau (NAV-031 c): Titel, erster Text-Feldwert als Untertitel,
/// `display` des letzten Ergebnisses als Zeile. Startet nie einen Lauf; das
/// Ergebnis ist nur der mitgespeicherte `resultPreview` (ADR-0049 Nr. 4).
TabPreview defaultPreview({
  required String title,
  String? icon,
  String? firstText,
  String? resultDisplay,
}) {
  String? clip(String? text, int max) {
    if (text == null) return null;
    final one = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (one.isEmpty) return null;
    return one.length <= max ? one : '${one.substring(0, max - 1)}…';
  }

  final result = clip(resultDisplay, 80);
  return TabPreview(
    title,
    subtitle: clip(firstText, 60),
    lines: [?result],
    icon: icon,
  );
}

/// Grenze für den QR-Code im Teilen-Dialog in UTF-8-Bytes (NAV-032, A-42).
/// Bewusst unter der harten Kapazität 2.953 (V40-L), damit er scanbar bleibt.
const int qrMaxBytes = 1000;

/// Passt der Link in einen QR-Code? (UTF-8-Länge ≤ [qrMaxBytes].)
bool fitsQr(String link) => utf8.encode(link).length <= qrMaxBytes;

/// Kurzform für die Vorschau-Zeile aus einer Ausgabe (OUT-009).
String? resultPreviewOf(ToolOutput? output) => output?.display;
