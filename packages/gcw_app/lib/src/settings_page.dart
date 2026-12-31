/// Einstellungen (Auszug): Sprache, Theme, Verlauf/Nutzung löschen.
///
/// Warum eine eigene Seite? Einstellungen sind eine App-Seite, kein Tool. Die
/// Werte liegen im `AppScope` (Sprache/Theme) bzw. in den Stores. Die vollständige
/// Gliederung steht in der UI-Spec (UIX-SCR-002); dieser Auszug zeigt das Muster.
library;

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import 'start_settings.dart';
import 'tool_sort.dart';
import 'tokens.dart';
import 'ui_kit/gcw_dialogs.dart';

import '../app/locations.dart';
import 'app_scope.dart';
import 'customize_sheet.dart';
import 'data_cards.dart';
import 'frame_data.dart';
import 'l10n.dart';
import 'language_choice.dart';
import 'profile.dart';
import 'services.dart';
import 'ui_kit/gcw_coordinate_format_choice.dart';
import 'ui_kit/gcw_ellipsoid_choice.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.data, required this.services});

  final FrameData data;
  final AppServices services;
  ProfileStore get profile => services.profile;

  /// Beim Ausschalten bleibt der Verlauf stehen, außer man will ihn gleich
  /// löschen (ui:06-zustand §8).
  Future<void> _saveHistory(BuildContext context, bool value) async {
    final locale = AppScope.of(context).locale;
    await data.setStart(data.start.copyWith(saveHistory: value));
    if (value || data.history.isEmpty || !context.mounted) return;
    final delete = await confirm(
      context,
      locale: locale,
      text: tr(locale, 'settings.save_history_question'),
      action: tr(locale, 'settings.clear_history_action'),
      cancel: tr(locale, 'settings.save_history_keep'),
    );
    if (delete) await data.clearHistory();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([data, profile]),
    builder: (_, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;

    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'settings'))),
      // Feste, kurze Liste: Alles auf einmal bauen, dann findet auch die
      // Vorlesehilfe jede Karte.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(tr(locale, 'settings.profile')),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedButton<Profile>(
                      key: const ValueKey('settings.profile'),
                      showSelectedIcon: false,
                      segments: [
                        for (final value in Profile.values)
                          ButtonSegment(
                            value: value,
                            label: Text(tr(locale, 'profile.${value.name}')),
                          ),
                      ],
                      selected: {profile.profile},
                      onSelectionChanged: (v) =>
                          changeProfile(context, profile, v.first),
                    ),
                    Text(tr(locale, 'settings.profile_hint')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.language),
                title: const Padding(
                  padding: EdgeInsets.symmetric(vertical: GcwMetrics.space8),
                  child: LanguageChoice(key: ValueKey('settings.language')),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.brightness_6),
                title: Text(tr(locale, 'settings.theme')),
                subtitle: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<ThemeMode>(
                    key: const ValueKey('settings.theme'),
                    showSelectedIcon: false,
                    segments: [
                      for (final mode in ThemeMode.values)
                        ButtonSegment(
                          value: mode,
                          label: Text(tr(locale, 'theme.${mode.name}')),
                        ),
                    ],
                    selected: {scope.themeMode},
                    onSelectionChanged: (values) =>
                        scope.onThemeChanged(values.first),
                  ),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.my_location),
                title: Padding(
                  padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
                  child: GcwCoordinateFormatChoice(
                    locale: locale,
                    label: tr(locale, 'settings.coordinate_format'),
                    format: data.coordinateFormat,
                    subtype: data.coordinateFormat.options().subtype,
                    keyPrefix: 'settings.coordinate',
                    onChanged: data.setCoordinateFormat,
                  ),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.straighten),
                title: Text(tr(locale, 'settings.length_unit')),
                subtitle: DropdownButton<String>(
                  key: const ValueKey('settings.length_unit'),
                  isExpanded: true,
                  value: data.lengthUnit,
                  items: [
                    for (final unit in lengthUnits)
                      DropdownMenuItem(
                        value: unit.key,
                        child: Text(
                          tr(locale, unit.labelKey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (key) {
                    if (key != null) data.setLengthUnit(key);
                  },
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.public),
                title: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: GcwMetrics.space8,
                  ),
                  child: GcwEllipsoidChoice(
                    key: const ValueKey('settings.ellipsoid'),
                    locale: locale,
                    value: data.ellipsoid,
                    onChanged: data.setEllipsoid,
                  ),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            // Drei Schriftstufen wie in der UI-Spec (THM-33). Die Systemskala
            // multipliziert der Rahmen in `main.dart`; hier wird nur die Stufe
            // gewählt, damit die Änderung sofort sichtbar ist.
            Card(
              child: ListTile(
                leading: const Icon(Icons.format_size),
                title: Text(tr(locale, 'settings.text_scale')),
                subtitle: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<FontSizeLevel>(
                    key: const ValueKey('settings.font_level'),
                    // Ohne Haken bleibt Platz für drei Wörter in 360 dp (kein Umbruch).
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: FontSizeLevel.small,
                        label: Text(tr(locale, 'font.small')),
                      ),
                      ButtonSegment(
                        value: FontSizeLevel.medium,
                        label: Text(tr(locale, 'font.medium')),
                      ),
                      ButtonSegment(
                        value: FontSizeLevel.large,
                        label: Text(tr(locale, 'font.large')),
                      ),
                    ],
                    selected: {scope.fontLevel},
                    onSelectionChanged: (values) =>
                        scope.onFontLevelChanged(values.first),
                  ),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(tr(locale, 'settings.start_page')),
                subtitle: DropdownButton<StartAt>(
                  key: const ValueKey('settings.start_page'),
                  isExpanded: true,
                  value: data.start.page,
                  items: [
                    for (final (page, label) in const [
                      (StartAt.home, 'settings.start_home'),
                      (StartAt.last, 'settings.start_last'),
                      (StartAt.tools, 'tools'),
                      (StartAt.favorites, 'favorites'),
                    ])
                      DropdownMenuItem(
                        value: page,
                        child: Text(
                          tr(locale, label),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (page) =>
                      data.setStart(data.start.copyWith(page: page)),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.sort),
                title: Text(tr(locale, 'settings.tool_sort')),
                subtitle: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<ToolSort>(
                    key: const ValueKey('settings.tool_sort'),
                    showSelectedIcon: false,
                    segments: [
                      for (final sort in ToolSort.values)
                        ButtonSegment(
                          value: sort,
                          label: Text(tr(locale, sort.labelKey)),
                        ),
                    ],
                    selected: {data.toolSort},
                    onSelectionChanged: (values) =>
                        data.setToolSort(values.first),
                  ),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                key: const ValueKey('settings.list_descriptions'),
                secondary: const Icon(Icons.short_text),
                title: Text(tr(locale, 'settings.list_descriptions')),
                subtitle: Text(tr(locale, 'settings.list_descriptions_hint')),
                value: data.toolListTexts.showsDescriptions(profile.profile),
                onChanged: (value) => data.setToolListTexts(
                  data.toolListTexts.copyWith(descriptions: value),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                key: const ValueKey('settings.list_examples'),
                secondary: const Icon(Icons.code),
                title: Text(tr(locale, 'settings.list_examples')),
                subtitle: Text(tr(locale, 'settings.list_examples_hint')),
                value: data.toolListTexts.showsExamples(profile.profile),
                onChanged: (value) => data.setToolListTexts(
                  data.toolListTexts.copyWith(examples: value),
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                key: const ValueKey('settings.restore_tabs'),
                secondary: const Icon(Icons.tab),
                title: Text(tr(locale, 'settings.restore_tabs')),
                subtitle: Text(tr(locale, 'settings.restore_tabs_hint')),
                value: data.start.restoreTabs,
                onChanged: (value) =>
                    data.setStart(data.start.copyWith(restoreTabs: value)),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                key: const ValueKey('settings.save_history'),
                secondary: const Icon(Icons.history),
                title: Text(tr(locale, 'settings.save_history')),
                subtitle: Text(tr(locale, 'settings.save_history_hint')),
                value: data.start.saveHistory,
                onChanged: (value) => _saveHistory(context, value),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            // Aufräumen: je Bereich Tage und Anzahl, 0 = aus. Gespeichert und
            // angewendet wird erst beim Verlassen des Feldes oder mit „Fertig“,
            // damit „3“ auf dem Weg zu „30“ nicht kurz Daten löscht.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(GcwMetrics.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(locale, 'settings.cleanup'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      tr(locale, 'settings.cleanup_hint'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    _RetentionField(
                      fieldKey: const ValueKey('settings.history_days'),
                      label: tr(locale, 'settings.history_days'),
                      value: data.retention.historyDays,
                      onCommit: (v) => data.setRetention(
                        data.retention.copyWith(historyDays: v),
                      ),
                    ),
                    _RetentionField(
                      fieldKey: const ValueKey('settings.history_entries'),
                      label: tr(locale, 'settings.history_entries'),
                      value: data.retention.historyEntries,
                      onCommit: (v) => data.setRetention(
                        data.retention.copyWith(historyEntries: v),
                      ),
                    ),
                    _RetentionField(
                      fieldKey: const ValueKey('settings.clipboard_days'),
                      label: tr(locale, 'settings.clipboard_days'),
                      value: data.retention.clipboardDays,
                      onCommit: (v) => data.setRetention(
                        data.retention.copyWith(clipboardDays: v),
                      ),
                    ),
                    _RetentionField(
                      fieldKey: const ValueKey('settings.clipboard_entries'),
                      label: tr(locale, 'settings.clipboard_entries'),
                      value: data.retention.clipboardEntries,
                      onCommit: (v) => data.setRetention(
                        data.retention.copyWith(clipboardEntries: v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            Card(
              child: ListTile(
                key: const ValueKey('settings.clipboard'),
                leading: const Icon(Icons.content_paste),
                title: Text(tr(locale, 'clipboard.title')),
                subtitle: Text(tr(locale, 'clipboard.settings_hint')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => scope.onOpenPage?.call(AppLocations.clipboard),
              ),
            ),
            const SizedBox(height: GcwMetrics.space8),
            DataCards(services: services),
            const SizedBox(height: GcwMetrics.space8),
            _ClearCard(
              title: 'settings.clear_history',
              question: 'settings.clear_history_question',
              action: 'settings.clear_history_action',
              icon: Icons.delete_outline,
              onClear: data.clearHistory,
            ),
            const SizedBox(height: GcwMetrics.space8),
            _ClearCard(
              title: 'settings.clear_usage',
              question: 'settings.clear_usage_question',
              action: 'settings.clear_usage_action',
              icon: Icons.insights_outlined,
              onClear: data.clearUsage,
            ),
            const SizedBox(height: GcwMetrics.space8),
            const EraseCard(),
          ],
        ),
      ),
    );
  }
}

/// Zeile, die nach Rückfrage etwas löscht. Die Frage nennt, was (ui:APP-168).
class _ClearCard extends StatelessWidget {
  const _ClearCard({
    required this.title,
    required this.question,
    required this.action,
    required this.icon,
    required this.onClear,
  });

  /// Textschlüssel.
  final String title, question, action;
  final IconData icon;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return Card(
      child: ListTile(
        key: ValueKey(title),
        leading: Icon(icon),
        title: Text(tr(locale, title)),
        onTap: () async {
          final sure = await confirm(
            context,
            locale: locale,
            text: tr(locale, question),
            action: tr(locale, action),
          );
          if (!sure) return;
          await onClear();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(locale, 'settings.cleared'))),
          );
        },
      ),
    );
  }
}

/// Zahlenfeld (nur Ziffern) mit Übernahme beim Verlassen oder „Fertig“.
/// Leer zählt als 0 (= aus). `GcwTextInput` passt hier nicht: Es hat keinen
/// Übernahme-Hook, und Einfügen/Löschen-Knöpfe brauchen Zahlenfelder nicht.
class _RetentionField extends StatefulWidget {
  const _RetentionField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.onCommit,
  });

  final Key fieldKey;
  final String label;
  final int value;
  final void Function(int value) onCommit;

  @override
  State<_RetentionField> createState() => _RetentionFieldState();
}

class _RetentionFieldState extends State<_RetentionField> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  final FocusNode _focus = FocusNode();
  late int _committed = widget.value;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  /// Gespeicherte Werte können erst nach dem ersten Bauen eintreffen (Aufruf
  /// über die Adresse). Eine laufende Eingabe wird nicht überschrieben.
  @override
  void didUpdateWidget(_RetentionField old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value || _focus.hasFocus) return;
    _committed = widget.value;
    _controller.text = '${widget.value}';
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _commit() {
    final value = int.tryParse(_controller.text) ?? 0;
    _controller.text = '$value';
    if (value == _committed) return;
    _committed = value;
    widget.onCommit(value);
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Platz für die Beschriftung auf dem Rahmen.
    padding: const EdgeInsets.only(top: GcwMetrics.space16),
    child: TextField(
      key: widget.fieldKey,
      controller: _controller,
      focusNode: _focus,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: widget.label),
      onSubmitted: (_) => _commit(),
    ),
  );
}
