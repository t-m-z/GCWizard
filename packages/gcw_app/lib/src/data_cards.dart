/// Einstellungen: Sicherung speichern und laden (ui:APP-170), alle Daten
/// löschen (STATE-021).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart' show appBuildName;
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'backup.dart';
import 'file_problem.dart';
import 'l10n.dart';
import 'legacy_import.dart';
import 'services.dart';
import 'tokens.dart';
import 'ui_kit/gcw_dialogs.dart';

/// „Sicherung speichern“ und „Sicherung laden“.
class DataCards extends StatelessWidget {
  const DataCards({super.key, required this.services});

  final AppServices services;

  static void _say(BuildContext context, String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  static String _problem(String locale, BackupProblem problem) =>
      tr(locale, switch (problem) {
        BackupProblem.invalid => 'settings.import_invalid',
        BackupProblem.tooLarge => 'backup.too_large',
        BackupProblem.newer => 'backup.newer',
      });

  Future<void> _save(BuildContext context) async {
    final locale = AppScope.of(context).locale;
    final choice = await showDialog<_SaveChoice>(
      context: context,
      builder: (_) => _SaveDialog(locale: locale),
    );
    if (choice == null) return;
    try {
      final now = services.now();
      final bytes = await writeBackup(
        services.storage,
        sections: choice.sections,
        clipboard: choice.clipboard,
        now: now,
        appVersion: appBuildName,
      );
      final day = now.toIso8601String().substring(0, 10);
      final saved = await services.saveFile(
        FileValue(
          'gcwizard_$day.gcw',
          Uint8List.fromList(bytes),
          mime: 'application/json',
        ),
      );
      if (saved && context.mounted) _say(context, tr(locale, 'file_saved'));
    } on BackupException catch (error) {
      if (context.mounted) _say(context, _problem(locale, error.problem));
    } on Object catch (error, stack) {
      if (!context.mounted) return;
      reportFileProblem(context, tr(locale, 'file_save_failed'), error, stack);
    }
  }

  Future<void> _load(BuildContext context) async {
    final AppScope(:locale, :onReplaceData) = AppScope.of(context);
    try {
      // Kein Filter: Die Endung `gcw` kennt der Dialog von Android nicht.
      final file = await services.filePicker.pick();
      if (file == null) return;
      final backup = readBackup(file.bytes);
      if (backup == null) {
        final old = readLegacyBackup(file.bytes);
        if (old == null) {
          throw const BackupException(BackupProblem.invalid);
        }
        if (!context.mounted) return;
        if (await _confirmLegacy(context, locale)) {
          onReplaceData?.call(_legacyChange(old));
        }
        return;
      }
      if (!context.mounted) return;
      final choice = await showDialog<_LoadChoice>(
        context: context,
        builder: (_) => _LoadDialog(locale: locale, backup: backup),
      );
      if (choice == null) return;
      onReplaceData?.call(
        DataChange(
          failed: 'settings.import_failed',
          run: (services) async {
            await applyBackup(
              services.storage,
              backup,
              sections: choice.sections,
              mode: choice.mode,
            );
            return (String locale) => tr(locale, 'backup.loaded');
          },
        ),
      );
    } on BackupException catch (error) {
      if (context.mounted) _say(context, _problem(locale, error.problem));
    } on Object catch (error, stack) {
      if (!context.mounted) return;
      reportFileProblem(
        context,
        tr(locale, 'settings.import_failed'),
        error,
        stack,
      );
    }
  }

  static Future<bool> _confirmLegacy(BuildContext context, String locale) =>
      confirm(
        context,
        locale: locale,
        text: tr(locale, 'settings.import_hint'),
        action: tr(locale, 'backup.load_action'),
      );

  static DataChange _legacyChange(Map<String, Object?> old) => DataChange(
    failed: 'settings.import_failed',
    run: (services) async {
      final added = await importLegacyData(services, old, replace: true);
      return (String locale) => tr(locale, 'settings.import_done')
          .replaceAll('{favorites}', '${added.favorites}')
          .replaceAll('{groups}', '${added.groups}')
          .replaceAll('{points}', '${added.points}')
          .replaceAll('{saved}', '${added.saved}');
    },
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: GcwMetrics.space8,
      children: [
        _Card(
          id: 'backup',
          icon: Icons.save_alt,
          title: 'backup.save',
          hint: 'backup.save_hint',
          onTap: () => unawaited(_save(context)),
        ),
        _Card(
          id: 'import',
          icon: Icons.settings_backup_restore,
          title: 'backup.load',
          hint: 'backup.load_hint',
          onTap: () => unawaited(_load(context)),
        ),
      ],
    );
  }
}

/// „Alle Daten löschen“.
class EraseCard extends StatelessWidget {
  const EraseCard({super.key});

  Future<void> _erase(BuildContext context) async {
    final AppScope(:locale, :onReplaceData) = AppScope.of(context);
    final sure = await confirm(
      context,
      locale: locale,
      text: tr(locale, 'erase.question'),
      action: tr(locale, 'erase.action'),
    );
    if (!sure) return;
    onReplaceData?.call(
      DataChange(
        failed: 'erase.failed',
        location: '/',
        run: (services) async {
          await eraseAll(services.storage);
          // Sonst holte der nächste Start zurück, was von der alten App bleibt.
          await skipLegacyImport(services.storage);
          await services.eraseOldApp(legacyKeys.keys);
          return (String locale) => tr(locale, 'erase.done');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _Card(
    id: 'erase',
    icon: Icons.delete_forever_outlined,
    title: 'erase.title',
    hint: 'erase.hint',
    onTap: () => unawaited(_erase(context)),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.id,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final String id, title, hint;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return Card(
      child: ListTile(
        key: ValueKey('settings.$id'),
        leading: Icon(icon),
        title: Text(tr(locale, title)),
        subtitle: Text(tr(locale, hint)),
        onTap: onTap,
      ),
    );
  }
}

typedef _SaveChoice = ({Set<BackupSection> sections, bool clipboard});
typedef _LoadChoice = ({Set<BackupSection> sections, BackupMode mode});

String _title(String locale, BackupSection section) =>
    tr(locale, switch (section) {
      BackupSection.settings => 'backup.section_settings',
      BackupSection.favorites => 'favorites',
      BackupSection.usage => 'backup.section_usage',
      BackupSection.history => 'history',
      BackupSection.toolData => 'backup.section_tool_data',
    });

/// Rahmen beider Dialoge; der Inhalt rollt auf kleinen Geräten.
class _Dialog extends StatelessWidget {
  const _Dialog({
    required this.locale,
    required this.title,
    required this.action,
    required this.onDone,
    required this.children,
  });

  final String locale, title, action;

  /// `null` = noch nichts gewählt.
  final VoidCallback? onDone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(tr(locale, title)),
    contentPadding: const EdgeInsets.symmetric(vertical: GcwMetrics.space16),
    content: ListTileTheme.merge(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: GcwMetrics.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(locale, 'cancel')),
      ),
      FilledButton(
        key: const ValueKey('dialog.done'),
        onPressed: onDone,
        child: Text(tr(locale, action)),
      ),
    ],
  );
}

Widget _note(String text) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space24),
  child: Text(text),
);

class _SaveDialog extends StatefulWidget {
  const _SaveDialog({required this.locale});
  final String locale;

  @override
  State<_SaveDialog> createState() => _SaveDialogState();
}

class _SaveDialogState extends State<_SaveDialog> {
  /// Vorgabe aus ui:ST-214 bis ST-218.
  final _sections = {
    BackupSection.settings,
    BackupSection.favorites,
    BackupSection.toolData,
  };
  bool _clipboard = false;

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    final withTools = _sections.contains(BackupSection.toolData);
    return _Dialog(
      locale: locale,
      title: 'backup.save',
      action: 'save',
      onDone: _sections.isEmpty
          ? null
          : () => Navigator.of(context)
                .pop((sections: _sections, clipboard: withTools && _clipboard)),
      children: [
        for (final section in BackupSection.values)
          CheckboxListTile(
            key: ValueKey('backup.${section.name}'),
            title: Text(_title(locale, section)),
            subtitle: section == BackupSection.toolData
                ? Text(tr(locale, 'backup.tool_data_hint'))
                : null,
            value: _sections.contains(section),
            onChanged: (on) => setState(
              () => on! ? _sections.add(section) : _sections.remove(section),
            ),
          ),
        CheckboxListTile(
          key: const ValueKey('backup.clipboard'),
          title: Text(tr(locale, 'backup.clipboard')),
          value: withTools && _clipboard,
          onChanged: withTools
              ? (on) => setState(() => _clipboard = on!)
              : null,
        ),
        const SizedBox(height: GcwMetrics.space8),
        _note(tr(locale, 'backup.not_encrypted')),
      ],
    );
  }
}

class _LoadDialog extends StatefulWidget {
  const _LoadDialog({required this.locale, required this.backup});
  final String locale;
  final BackupData backup;

  @override
  State<_LoadDialog> createState() => _LoadDialogState();
}

class _LoadDialogState extends State<_LoadDialog> {
  late final _sections = {
    for (final section in widget.backup.keys)
      if (backupCount(widget.backup, section) > 0) section,
  };
  BackupMode _mode = BackupMode.merge;

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    return _Dialog(
      locale: locale,
      title: 'backup.load',
      action: 'backup.load_action',
      onDone: _sections.isEmpty
          ? null
          : () => Navigator.of(context).pop((sections: _sections, mode: _mode)),
      children: [
        for (final section in widget.backup.keys)
          CheckboxListTile(
            key: ValueKey('backup.${section.name}'),
            title: Text(_title(locale, section)),
            subtitle: Text(
              tr(
                locale,
                'backup.count',
              ).replaceAll('{n}', '${backupCount(widget.backup, section)}'),
            ),
            value: _sections.contains(section),
            onChanged: (on) => setState(
              () => on! ? _sections.add(section) : _sections.remove(section),
            ),
          ),
        const Divider(),
        RadioGroup<BackupMode>(
          groupValue: _mode,
          onChanged: (mode) => setState(() => _mode = mode!),
          child: Column(
            children: [
              for (final mode in BackupMode.values.reversed)
                RadioListTile(
                  key: ValueKey('backup.${mode.name}'),
                  value: mode,
                  title: Text(tr(locale, 'backup.${mode.name}')),
                  subtitle: Text(tr(locale, 'backup.${mode.name}_hint')),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
