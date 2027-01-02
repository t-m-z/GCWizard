/// Eine Zeile in jeder Toolliste (Start, Tools, Favoriten): ein Baustein statt
/// drei Kopien. Ändert sich das Aussehen, ändert sich nur diese Datei (U1).
///
/// Nach UI-Spec `03-objektkatalog.md` §2.9 (`GcwListItem`):
/// - Antippen öffnet das Tool.
/// - **„Fortsetzen“** ist eine zweite Zeile als Pille mit eigenem Tippbereich;
///   sie erscheint nur, wenn es einen gespeicherten Stand gibt (`onResume`).
/// - **Menü:** Langdruck öffnet es als Sheet (kompakt). Ab 600 dp ist es
///   **nie** nur per Langdruck erreichbar: Die Zeile hat eine eigene Spalte,
///   in der die Aktionen als Knöpfe sichtbar stehen (nutzt den freien Platz).
///   Ausnahme: `starOnly` in den mehrspaltigen Listen.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'l10n.dart';
import 'tokens.dart';
import 'tool_list_texts.dart';

/// Ein Eintrag im Zeilenmenü (z. B. „In neuem Tab öffnen“).
final class ToolTileAction {
  const ToolTileAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onSelected,
  });

  /// Kurzname für Schlüssel und Tests (`tool.menu.<id>`).
  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onSelected;
}

/// „Fortsetzen“: Beschriftung (inkl. Zeitangabe) und Aktion.
final class ToolResume {
  const ToolResume({required this.label, required this.onResume});
  final String label;
  final VoidCallback onResume;
}

/// Alles, was eine Zeile über das Tool hinaus braucht und der Rahmen kennt.
final class ToolTileInfo {
  const ToolTileInfo({
    this.resume,
    this.actions = const [],
    this.texts = const RowTexts(),
  });
  final ToolResume? resume;
  final List<ToolTileAction> actions;
  final RowTexts texts;

  static const none = ToolTileInfo();

  /// Dieselbe Zeile ohne die Pille „Fortsetzen“.
  ToolTileInfo get withoutResume =>
      ToolTileInfo(actions: actions, texts: texts);
}

/// Liefert die Zusatzangaben je Tool (Tabs, Verlauf und Favoriten kennt nur
/// der Rahmen; die Listen bleiben reine Darstellung).
///
/// Mit [member] gelten sie nur diesem Mitglied der Familie.
typedef ToolTileInfoOf = ToolTileInfo Function(
  ToolDefinition tool, {
  String? member,
});

/// Öffnet ein Tool, bei einem Familienmitglied gleich mit dieser Auswahl.
typedef OpenTarget = void Function(ToolDefinition tool, {String? member});

ToolTileInfo noTileInfo(ToolDefinition _, {String? member}) =>
    ToolTileInfo.none;

/// Beschriftung der Pille: „Fortsetzen · vor 3 min“. Reine Funktion, damit man
/// sie ohne Widget testen kann. Die Texte tragen `{n}` als Platzhalter.
String resumeLabel(String locale, DateTime at, DateTime now) {
  final age = now.difference(at);
  final (String key, int n) = switch (age) {
    < const Duration(minutes: 1) => ('resume_now', 0),
    < const Duration(hours: 1) => ('resume_min', age.inMinutes),
    < const Duration(days: 1) => ('resume_hour', age.inHours),
    _ => ('resume_day', age.inDays),
  };
  return tr(locale, key).replaceAll('{n}', '$n');
}

/// Zeilenmenü als Sheet: Langdruck oder Rechtsklick (ui:APP-39).
Future<void> showToolActions(
  BuildContext context,
  List<ToolTileAction> actions,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in actions)
            ListTile(
              key: ValueKey('tool.menu.${action.id}'),
              leading: Icon(action.icon),
              title: Text(action.label),
              onTap: () {
                Navigator.of(sheet).pop();
                action.onSelected();
              },
            ),
        ],
      ),
    ),
  ),
);

class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.tool,
    required this.locale,
    required this.onTap,
    this.memberId,
    this.info = ToolTileInfo.none,
    this.hit,
    this.focusNode,
    this.starOnly = false,
  });

  final ToolDefinition tool;

  /// Mitglied der Familie [tool], für das diese Zeile steht.
  final String? memberId;

  /// Als Suchtreffer: Titel mit hervorgehobenen Stellen, „gefunden über …“.
  final ToolSearchHit? hit;
  final FocusNode? focusNode;

  /// Auch auf breiten Bildschirmen nur den Stern offen zeigen, damit die Zeile
  /// in eine Spalte passt. Das ganze Menü kommt mit Langdruck, Rechtsklick oder
  /// der Kontexttaste (ui:APP-97, ui:APP-103).
  final bool starOnly;
  final String locale;
  final VoidCallback onTap;
  final ToolTileInfo info;

  /// Kategorie → Symbol. Reine Anzeigehilfe, keine Logik.
  static IconData iconFor(String category) => switch (category) {
    'crypto' => Icons.lock_outline,
    'numbers' => Icons.tag,
    'math' => Icons.calculate_outlined,
    'coords' => Icons.my_location,
    'symbols' => Icons.flag_outlined,
    'symbolTables' => Icons.apps,
    'science' => Icons.science_outlined,
    _ => Icons.build_outlined,
  };

  /// Titel; bei einem Treffer sind die passenden Stellen fett und in
  /// Akzentfarbe (ui:APP-69).
  InlineSpan _title(BuildContext context) {
    final hit = this.hit;
    if (hit == null) {
      return TextSpan(text: toolTitle(locale, tool, memberId));
    }
    final mark = TextStyle(
      fontWeight: FontWeight.w800,
      color: GcwTokens.of(context).accentText,
    );
    var last = 0;
    return TextSpan(
      children: [
        for (final (start, end) in hit.titleMatches) ...[
          TextSpan(text: hit.title.substring(last, start)),
          TextSpan(text: hit.title.substring(start, last = end), style: mark),
        ],
        TextSpan(text: hit.title.substring(last)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final hasMenu = info.actions.isNotEmpty;
    final resume = info.resume;
    final texts = info.texts;
    final keys = textKeysOf(tool, memberId);
    final description = texts.descriptionLines > 0 ? keys.description : null;
    final via = hit?.foundVia;
    final Widget trailing;
    if (hasMenu && wide) {
      // Breit: eigene Spalte rechts in der Zeile, die Aktionen stehen als
      // Knöpfe offen da (kein ⋮, kein Langdruck; 48 dp Trefferfläche).
      trailing = Row(
        key: ValueKey('tool.menu.${tool.id}'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in info.actions)
            if (!starOnly || action.id == 'favorite')
              IconButton(
                key: ValueKey('tool.menu.${action.id}'),
                tooltip: action.label,
                icon: Icon(action.icon),
                onPressed: action.onSelected,
              ),
          // In einer Spalte zählt jeder Punkt Breite: kein Pfeil (ui:APP-97).
          if (tool.runMode == RunMode.manual)
            const Icon(Icons.timelapse)
          else if (!starOnly)
            const Icon(Icons.chevron_right),
        ],
      );
    } else {
      trailing = Icon(
        tool.runMode == RunMode.manual ? Icons.timelapse : Icons.chevron_right,
      );
    }
    final row = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias, // Ecken auch beim Überfahren rund
      child: ListTile(
        key: ValueKey(['tool.${tool.id}', ?memberId].join('.')),
        focusNode: focusNode,
        contentPadding: starOnly && wide
            ? const EdgeInsetsDirectional.only(
                start: GcwMetrics.space12,
                end: GcwMetrics.space4,
              )
            : null,
        leading: CircleAvatar(child: Icon(iconFor(tool.category))),
        title: Text.rich(
          _title(context),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ohne Beschreibung nennt die Zeile die Kategorie.
            if (description == null)
              Text(categoryTitle(locale, tool))
            else
              Text(
                tr(locale, description),
                maxLines: texts.descriptionLines,
                overflow: TextOverflow.ellipsis,
              ),
            if (keys.example case final example? when texts.example)
              Text(
                tr(locale, example),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: monoStyle(context),
              ),
            if (via != null)
              Text(
                tr(locale, 'search_found_via').replaceAll('{word}', via),
                style: TextStyle(color: GcwTokens.of(context).accentText),
              ),
            if (resume != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionChip(
                  key: ValueKey(['resume.${tool.id}', ?memberId].join('.')),
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: Text(resume.label),
                  onPressed: resume.onResume,
                ),
              ),
          ],
        ),
        trailing: trailing,
        onTap: onTap,
        // Kompakt: Langdruck öffnet das Menü als Sheet. Ab 600 dp gibt es
        // stattdessen die offene Aktionsspalte (kein Langdruck).
        onLongPress: hasMenu && (!wide || starOnly)
            ? () => showToolActions(context, info.actions)
            : null,
      ),
    );
    if (!hasMenu || !starOnly) return row;
    void openMenu() => showToolActions(context, info.actions);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.contextMenu): openMenu,
        const SingleActivator(LogicalKeyboardKey.f10, shift: true): openMenu,
      },
      child: GestureDetector(onSecondaryTap: openMenu, child: row),
    );
  }
}
