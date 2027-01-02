/// View des Tools `formulasolver` (`CustomBody`, ADR-0047/0051): Liste der
/// Gruppen, darin Formeln mit Ergebnis und Werte.
library;

import 'dart:async';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/tool_view.dart';
import 'dialogs.dart';
import 'formula_card.dart';
import 'group.dart';
import 'values.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const FormulasolverView();

String _key(String name) => 'formulasolver.$name';

final class FormulasolverView extends ToolViewBuilder {
  const FormulasolverView();

  @override
  Widget? build(BuildContext context, ToolViewController c) =>
      _Page(key: const ValueKey('view.formulasolver'), controller: c);

  /// Ohne Formeln gibt es nichts zu zeigen; sonst die Standardausgabe.
  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) => _formulasOf(output).isEmpty ? const SizedBox.shrink() : null;

  @override
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) {
    final group = Group.read('${values['input'] ?? ''}');
    if (group == null) return null;
    return TabPreview(
      title,
      subtitle: group.name,
      lines: [for (final formula in group.formulas.take(3)) formula.text],
    );
  }
}

List<Map<String, Object?>> _formulasOf(ToolOutput? output) => switch (output) {
  SectionsOutput(
    sections: [(labelKey: _, output: CustomOutput(:final data)), ...],
  ) =>
    (data['formulas']! as List<Object?>).cast(),
  _ => const [],
};

class _Page extends StatefulWidget {
  const _Page({super.key, required this.controller});

  final ToolViewController controller;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final _library = GroupLibrary(_c.data);

  /// `null`, bis die Gruppen gelesen sind.
  List<Group>? _groups;
  bool _failed = false;

  /// Das letzte Ergebnis; während ein neuer Lauf rechnet, bleibt es stehen.
  List<Map<String, Object?>> _results = const [];

  ToolViewController get _c => widget.controller;
  String get _locale => _c.locale;
  String get _input => '${_c.values['input'] ?? ''}';
  String _t(String name) => tr(_locale, _key(name));

  @override
  void initState() {
    super.initState();
    _results = _formulasOf(_c.output);
    unawaited(_store(_library.load()));
  }

  @override
  void didUpdateWidget(_Page old) {
    super.didUpdateWidget(old);
    if (_c.output case final output?) _results = _formulasOf(output);
  }

  Future<void> _store(Future<List<Group>> change) async {
    try {
      final groups = await change;
      if (mounted) {
        setState(() {
          _groups = groups;
          _failed = false;
        });
      }
    } on Object {
      // Gemeldet wird es auf der Seite; die Gruppe selbst steht im Tab.
      if (mounted) setState(() => _failed = true);
    }
  }

  void _open(Group? group) => _c.setValue('input', group?.toJson() ?? '');

  Future<void> _add(Group group) async {
    await _store(_library.add(group));
    if (mounted) _open(group);
  }

  /// Ändert die offene Gruppe und, wenn sie dort unverändert steht, auch die
  /// Liste.
  void _change(void Function(Group group) change) {
    final before = _input;
    final group = Group.read(before);
    if (group == null) return;
    // Ein Link kann dieselben Daten anders schreiben.
    final known = group.toJson();
    change(group);
    if (group.toJson() == known) return;
    final saved = _isSaved(known);
    _open(group);
    if (!saved) return;
    // Sofort merken, sonst gälte die Gruppe bis zum Speichern als fremd.
    final groups = _groups!;
    groups[groups.indexWhere((g) => g.toJson() == known)] = Group.read(
      group.toJson(),
    )!;
    unawaited(_store(_library.replace(known, group)));
  }

  bool _isSaved(String json) =>
      _groups?.any((group) => group.toJson() == json) ?? false;

  Future<void> _create() async {
    final name = await askText(
      context,
      locale: _locale,
      title: _t('group_new'),
      label: _t('group_name'),
      action: _t('create'),
    );
    if (name != null) await _add(Group(name));
  }

  Future<void> _import() async {
    final text = await askText(
      context,
      locale: _locale,
      title: _t('import'),
      label: _t('input'),
      help: _t('import_help'),
      action: _t('import'),
      multiline: true,
      check: (text) => Group.read(normalizeQuotes(text)) == null
          ? _t('import_failed')
          : null,
    );
    if (text != null) await _add(Group.read(normalizeQuotes(text))!..id = null);
  }

  Future<void> _rename(Group group) async {
    final name = await askText(
      context,
      locale: _locale,
      title: _t('rename'),
      label: _t('group_name'),
      action: _t('done'),
      initial: group.name,
    );
    if (name != null) _change((group) => group.name = name);
  }

  Future<void> _delete(Group group) async {
    final sure = await confirm(
      context,
      locale: _locale,
      text: _t('delete_group').replaceAll('{name}', _title(group)),
      action: _t('delete'),
    );
    if (!sure) return;
    if (_isSaved(group.toJson())) {
      await _store(_library.remove(group.id!));
    }
    if (mounted) _open(null);
  }

  String _title(Group group) =>
      group.name.isEmpty ? _t('group_untitled') : group.name;

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final group = Group.read(input);
    return Column(
      key: const ValueKey('field:input'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GcwMetrics.space8,
      children: [
        if (_failed)
          Text(
            _t('storage_failed'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (group != null)
          ..._group(group)
        else if (input.isEmpty)
          ..._list()
        else ...[
          _back(),
          _c.field('input'),
        ],
      ],
    );
  }

  Widget _back() => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      key: const ValueKey('formulasolver.back'),
      onPressed: () => _open(null),
      icon: const Icon(Icons.arrow_back),
      label: Text(_t('group_all')),
    ),
  );

  List<Widget> _list() {
    final groups = _groups;
    return [
      Text(_t('groups'), style: Theme.of(context).textTheme.titleMedium),
      if (groups != null && groups.isEmpty) Text(_t('groups_none')),
      for (final group in groups ?? const <Group>[])
        ListTile(
          key: ValueKey('formulasolver.group.${group.id}'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.functions),
          title: Text(_title(group)),
          subtitle: Text(
            _t('group_size')
                .replaceAll('{n}', '${group.formulas.length}')
                .replaceAll('{m}', '${group.values.length}'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(group),
        ),
      Wrap(
        spacing: GcwMetrics.space8,
        runSpacing: GcwMetrics.space8,
        children: [
          FilledButton.icon(
            key: const ValueKey('formulasolver.create'),
            onPressed: groups == null ? null : _create,
            icon: const Icon(Icons.add),
            label: Text(_t('group_new')),
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('formulasolver.import'),
            onPressed: groups == null ? null : _import,
            icon: const Icon(Icons.content_paste),
            label: Text(_t('import')),
          ),
        ],
      ),
    ];
  }

  List<Widget> _group(Group group) {
    final theme = Theme.of(context);
    return [
      _back(),
      Row(
        children: [
          Expanded(
            child: Text(_title(group), style: theme.textTheme.titleLarge),
          ),
          _menu('group', {
            'rename': () => _rename(group),
            'duplicate': () => _add(Group.read(group.toJson())!),
            'export': () => _copy(group.toJson()),
            'delete': () => _delete(group),
          }),
        ],
      ),
      if (_groups != null && !_isSaved(group.toJson()))
        Card(
          key: const ValueKey('formulasolver.unsaved'),
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_t('group_unsaved')),
                TextButton(
                  key: const ValueKey('formulasolver.save'),
                  onPressed: () => _add(group),
                  child: Text(_t('save')),
                ),
              ],
            ),
          ),
        ),
      Row(
        children: [
          Expanded(
            child: Text(_t('formulas'), style: theme.textTheme.titleMedium),
          ),
          if (group.formulas.isNotEmpty)
            _menu('formulas', {
              'change_all': _replaceAll,
              'delete_all': _deleteFormulas,
            }),
        ],
      ),
      for (final (i, formula) in group.formulas.indexed)
        FormulaCard(
          key: ValueKey('formulasolver.formula.$i'),
          number: i + 1,
          formula: formula,
          result: i < _results.length && _results[i]['formula'] == formula.text
              ? _results[i]
              : null,
          locale: _locale,
          onCopy: _copy,
          onEdit: () => _editFormula(i, formula),
          onDelete: () => _change((group) => group.formulas.removeAt(i)),
          onOpenVariable: (values) =>
              _c.openTool(OpenToolAction('coords_variablecoordinate', values)),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.tonalIcon(
          key: const ValueKey('formulasolver.formula_add'),
          onPressed: () => _editFormula(null, null),
          icon: const Icon(Icons.add),
          label: Text(_t('formula_add')),
        ),
      ),
      const SizedBox(height: GcwMetrics.space8),
      Row(
        children: [
          Expanded(
            child: Text(_t('values'), style: theme.textTheme.titleMedium),
          ),
          if (group.values.isNotEmpty)
            IconButton(
              key: const ValueKey('formulasolver.copy_values'),
              tooltip: _t('copy_values'),
              onPressed: () => _copy(
                [
                  for (final value in group.values)
                    '\$${value.name}=${value.text}',
                ].join(' | '),
              ),
              icon: const Icon(Icons.copy),
            ),
        ],
      ),
      ValueList(
        group: group,
        locale: _locale,
        clipboard: _c.clipboard,
        onChange: _change,
      ),
    ];
  }

  Widget _menu(String id, Map<String, VoidCallback> actions) =>
      PopupMenuButton<VoidCallback>(
        key: ValueKey('formulasolver.menu.$id'),
        tooltip: _t('more'),
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          for (final MapEntry(:key, :value) in actions.entries)
            PopupMenuItem(value: value, child: Text(_t(key))),
        ],
      );

  Future<void> _copy(String text) =>
      copyResultText(context, _locale, _c.clipboard, text);

  Future<void> _editFormula(int? index, Formula? formula) async {
    final edited = await editFormula(
      context,
      locale: _locale,
      clipboard: _c.clipboard,
      formula: formula,
    );
    if (edited == null) return;
    _change((group) {
      if (index == null) {
        group.formulas.add(edited);
      } else if (index < group.formulas.length) {
        group.formulas[index] = edited;
      }
    });
  }

  Future<void> _replaceAll() async {
    final before = Group.read(_input);
    if (before == null) return;
    final texts = await askRewrites(
      context,
      locale: _locale,
      formulas: [for (final formula in before.formulas) formula.text],
    );
    if (texts == null) return;
    _change((group) {
      for (final (i, formula) in group.formulas.indexed) {
        if (i < texts.length) formula.text = texts[i];
      }
    });
  }

  Future<void> _deleteFormulas() async {
    final sure = await confirm(
      context,
      locale: _locale,
      text: _t('delete_formulas'),
      action: _t('delete'),
    );
    if (sure) _change((group) => group.formulas.clear());
  }
}
