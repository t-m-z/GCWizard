/// Suche über Titel, ID, Kategorie und Suchbegriffe (U5), für Start und `/404`.
library;

import 'package:gcw_core/gcw_core.dart';

import 'l10n.dart';

/// [needle] klein geschrieben und ohne Leerzeichen am Rand; leer passt immer.
bool matchesTool(ToolDefinition tool, String needle, String locale) =>
    needle.isEmpty ||
    tool.id.contains(needle) ||
    tool.category.contains(needle) ||
    tr(locale, tool.titleKey).toLowerCase().contains(needle) ||
    // `keywords` sind ARB-Schlüssel (L10N-012): gesucht wird im Text der
    // aktuellen Sprache und zusätzlich im englischen Text.
    tool.keywords.any(
      (key) =>
          '${tr(locale, key)} ${tr('en', key)}'.toLowerCase().contains(needle),
    );
