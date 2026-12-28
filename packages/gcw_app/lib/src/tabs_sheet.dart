/// Das Ziel „Tabs“ als Bottom-Sheet (ADR-0049 Nr. 1–4, NAV-030/031).
///
/// - Kopfzeile mit „Neu“ und „Alle schließen“ steht **fest** oben, nur die
///   Liste darunter scrollt.
/// - Der **aktuelle** Tab ist hervorgehoben (Rahmen, fette Schrift, Auswahl für
///   Screenreader), nicht nur durch Farbe.
/// - Je Tab eine **Textvorschau** aus dem Snapshot (`TabsController.previewOf`).
///   Sie wird nur für Zeilen berechnet, die der `ListView.builder` wirklich
///   baut, und startet nie einen Lauf. Nach dem Neustart steht der gespeicherte
///   `resultPreview` wieder da.
/// - Bei einem Stapel (ADR-0048) zeigt die Zeile den obersten Frame und die
///   Tiefe („Ebene 2“).
///
/// Flutter-Begriffe für Einsteiger:
/// - `ListenableBuilder` baut neu, wenn der `TabsController` etwas meldet
///   (Tab geschlossen, Vorschau geändert).
/// - `Flexible` + `shrinkWrap`: Die Liste ist so hoch wie nötig, höchstens so
///   hoch wie das Sheet erlaubt; die Kopfzeile bleibt dabei sichtbar.
library;

import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tabs_controller.dart';
import 'tokens.dart';
import 'tool_tile.dart';

final _keyPattern = RegExp(r'[a-z][a-z0-9_]*(?:\.[a-z0-9_]+)+');

/// Der Kern kennt keine Sprache: gespeicherte Ergebnistexte (z. B. Tabellenköpfe)
/// enthalten Textschlüssel. Die App ersetzt sie hier durch die Übersetzung
/// (NAV-031); Unbekanntes bleibt unverändert.
String translatePreviewKeys(String locale, String text) =>
    text.replaceAllMapped(_keyPattern, (m) => tr(locale, m[0]!));

/// Zeigt das Sheet. [onNew] wird **nach** dem Schließen des Sheets aufgerufen
/// (der Rahmen öffnet dann die Werkzeugliste im Auswahlmodus).
Future<void> showTabsSheet(
  BuildContext context, {
  required TabsController tabs,
  required VoidCallback onNew,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (sheet) => TabsSheet(
    tabs: tabs,
    // Hier lesen, nicht übergeben: Beim Start mit `/tabs` kommt die gespeicherte
    // Sprache erst nach dem Öffnen an.
    locale: AppScope.of(sheet).locale,
    onSelect: (id) {
      tabs.selectId(id);
      Navigator.of(sheet).pop();
    },
    onNew: () {
      Navigator.of(sheet).pop();
      onNew();
    },
  ),
);

class TabsSheet extends StatelessWidget {
  const TabsSheet({
    super.key,
    required this.tabs,
    required this.locale,
    required this.onSelect,
    required this.onNew,
  });

  final TabsController tabs;
  final String locale;
  final void Function(String tabId) onSelect;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return ConstrainedBox(
      key: const ValueKey('tabs.sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListenableBuilder(
        listenable: tabs,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              locale: locale,
              canCloseAll: tabs.count > 0,
              onNew: onNew,
              onCloseAll: tabs.closeAll,
            ),
            const Divider(height: 1),
            Flexible(
              child: tabs.tabs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(GcwMetrics.space24),
                      child: Text(
                        tr(locale, 'no_open_tools'),
                        key: const ValueKey('tabs.empty'),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(GcwMetrics.space16),
                      itemCount: tabs.tabs.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: GcwMetrics.space8),
                      itemBuilder: (_, i) => _TabRow(
                        tabs: tabs,
                        tab: tabs.tabs[i],
                        locale: locale,
                        onSelect: onSelect,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.locale,
    required this.canCloseAll,
    required this.onNew,
    required this.onCloseAll,
  });

  final String locale;
  final bool canCloseAll;
  final VoidCallback onNew;
  final VoidCallback onCloseAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      GcwMetrics.space16,
      GcwMetrics.space12,
      GcwMetrics.space16,
      GcwMetrics.space12,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            tr(locale, 'tabs_open_sheet'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: GcwMetrics.space8),
        // `Wrap`: bei großer Schrift rutscht der zweite Knopf in die nächste Zeile.
        Wrap(
          spacing: GcwMetrics.space8,
          runSpacing: GcwMetrics.space8,
          children: [
            FilledButton.icon(
              key: const ValueKey('tabs.new'),
              onPressed: onNew,
              icon: const Icon(Icons.add),
              label: Text(tr(locale, 'tabs_new')),
            ),
            TextButton.icon(
              key: const ValueKey('tabs.close_all'),
              onPressed: canCloseAll ? onCloseAll : null,
              icon: const Icon(Icons.close),
              label: Text(tr(locale, 'tabs_close_all')),
            ),
          ],
        ),
      ],
    ),
  );
}

class _TabRow extends StatelessWidget {
  const _TabRow({
    required this.tabs,
    required this.tab,
    required this.locale,
    required this.onSelect,
  });

  final TabsController tabs;
  final TabSnapshot tab;
  final String locale;
  final void Function(String tabId) onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final definition = tab.entry.definition;
    final preview = tabs.previewOf(tab, title: tr(locale, definition.titleKey));
    final current = tabs.index > 0 && tabs.tabs[tabs.index - 1] == tab;
    final detail = [
      for (final line in [?preview.subtitle, ...preview.lines])
        translatePreviewKeys(locale, line),
    ];
    return Card(
      key: ValueKey('tabs.${tab.id}'),
      margin: EdgeInsets.zero,
      color: current ? scheme.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: current
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        selected: current,
        leading: CircleAvatar(
          child: Icon(ToolTile.iconFor(preview.icon ?? definition.category)),
        ),
        title: Text(
          preview.title,
          style: current ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
        subtitle: detail.isEmpty && tab.depth <= 1
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in detail)
                    Text(line, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (tab.depth > 1)
                    Text(
                      tr(
                        locale,
                        'tabs_depth',
                      ).replaceAll('{n}', '${tab.depth}'),
                      key: ValueKey('tabs.depth.${tab.id}'),
                    ),
                ],
              ),
        onTap: () => onSelect(tab.id),
        trailing: IconButton(
          tooltip: tr(locale, 'close'),
          icon: const Icon(Icons.close),
          onPressed: () => tabs.closeTab(tab.id),
        ),
      ),
    );
  }
}
