/// Verlaufsseite: gespeicherte Stände anzeigen und wieder öffnen.
///
/// Warum eine eigene Seite? Der Verlauf ist eine App-Seite (kein Tool) und wird
/// über die Kopfzeile geöffnet. Ein Tipp auf einen Eintrag gibt ihn an den
/// Aufrufer zurück; der öffnet das Tool mit den alten Werten (kein Copy-Paste).
library;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'history.dart';
import 'l10n.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.entries, required this.titleOf});

  final List<HistoryEntry> entries;

  /// Titel zur ID eines Eintrags. So zeigt der Verlauf `ROT-13` statt der
  /// technischen ID `rotation_rot13`.
  final String Function(String locale, String id) titleOf;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'history'))),
      body: entries.isEmpty
          ? Center(child: Text(tr(locale, 'history_empty')))
          : ListView.separated(
              padding: const EdgeInsets.all(GcwMetrics.space16),
              itemCount: entries.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: GcwMetrics.space8),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final time = entry.at.toLocal();
                final stamp =
                    '${time.day.toString().padLeft(2, '0')}.'
                    '${time.month.toString().padLeft(2, '0')} '
                    '${time.hour.toString().padLeft(2, '0')}:'
                    '${time.minute.toString().padLeft(2, '0')}';
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(titleOf(locale, entry.toolId)),
                    subtitle: Text('$stamp · ${entry.summary}'),
                    trailing: const Icon(Icons.replay),
                    onTap: () => Navigator.of(context).pop(entry),
                  ),
                );
              },
            ),
    );
  }
}
