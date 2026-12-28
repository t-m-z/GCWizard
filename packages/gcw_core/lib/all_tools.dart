/// Alle Tools auf einmal, nicht verzögert geladen (ARC-031).
///
/// Nur für Server und Tests. Die App importiert diese Datei nie: Sie lädt
/// Tools einzeln über `loadTool` (deferred, P4). Läge `toolEntries` in
/// `gcw_core.dart`, bekäme die App alle Tools ins Hauptbündel.
library;

export 'tool_entries.g.dart';
