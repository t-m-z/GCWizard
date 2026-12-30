/// Einstellungen: Sicherung der alten App laden.
library;

import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'file_problem.dart';
import 'frame_data.dart';
import 'l10n.dart';
import 'legacy_import.dart';
import 'services.dart';

class LegacyImportCard extends StatelessWidget {
  const LegacyImportCard({
    super.key,
    required this.services,
    required this.data,
  });

  final AppServices services;
  final FrameData data;

  Future<void> _load(BuildContext context) async {
    final AppScope(:locale, :onRestored) = AppScope.of(context);
    void say(String text) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }

    try {
      // Kein Filter: Die Endung `gcw` kennt der Dialog von Android nicht.
      final file = await services.filePicker.pick();
      if (file == null) return;
      final old = readLegacyBackup(file.bytes);
      if (old == null) return say(tr(locale, 'settings.import_invalid'));
      final added = await importLegacyData(services, old, replace: true);
      await data.reload();
      await onRestored?.call();
      // Die Sicherung kann die Sprache geändert haben.
      final language =
          await services.storage.readString('v1/settings/locale') ?? locale;
      say(
        tr(language, 'settings.import_done')
            .replaceAll('{favorites}', '${added.favorites}')
            .replaceAll('{groups}', '${added.groups}')
            .replaceAll('{points}', '${added.points}')
            .replaceAll('{saved}', '${added.saved}'),
      );
    } on Object catch (error, stack) {
      if (context.mounted) {
        reportFileProblem(
          context,
          tr(locale, 'settings.import_failed'),
          error,
          stack,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return Card(
      child: ListTile(
        key: const ValueKey('settings.import'),
        leading: const Icon(Icons.settings_backup_restore),
        title: Text(tr(locale, 'settings.import')),
        subtitle: Text(tr(locale, 'settings.import_hint')),
        onTap: () => _load(context),
      ),
    );
  }
}
