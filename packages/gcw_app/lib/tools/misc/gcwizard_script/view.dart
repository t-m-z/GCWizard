/// View des Tools `gcwizard_script` (`CustomBody`, ADR-0047/0051): Editor,
/// dazu nur die Angaben, die das Skript braucht.
///
/// Ein Lauf beginnt immer vorn. Wartet das Skript auf einen Wert, kommt die
/// Antwort in das Feld `input` und das Skript läuft noch einmal; dank gleicher
/// Startzahl geht es bis dahin genauso.
library;

import 'dart:async';
import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/fields/seed_field.dart' show randomSeed;
import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_code_editor.dart';
import '../../../src/views/tool_view.dart';
import 'manual.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const GCWizardScriptView();

final class GCWizardScriptView extends ToolViewBuilder {
  const GCWizardScriptView();

  @override
  Widget? build(BuildContext context, ToolViewController c) =>
      _Page(key: const ValueKey('view.gcwizard_script'), controller: c);
}

final _language = GcwCodeLanguage(
  keywords: scriptKeywords,
  names: scriptNames,
  comment: r'\brem\b[^\n]*',
);

class _Page extends StatefulWidget {
  const _Page({super.key, required this.controller});

  final ToolViewController controller;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _answer = TextEditingController();
  String _script = '';
  Set<ScriptNeed> _needs = const {};

  ToolViewController get _c => widget.controller;
  String _t(String name) => tr(_c.locale, 'gcwizard_script.$name');

  @override
  void initState() {
    super.initState();
    _readScript();
  }

  @override
  void didUpdateWidget(_Page old) {
    super.didUpdateWidget(old);
    _readScript();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _readScript() {
    final script = '${_c.values['script'] ?? ''}';
    if (script == _script) return;
    _script = script;
    final before = _needs;
    _needs = scriptNeeds(script);
    final now = _needs.difference(before);
    // Startwerte sind fest (ARCH-013). Wer das Datum oder den Zufall erst jetzt
    // braucht, bekommt die Zeit von jetzt und eine frische Startzahl.
    final date = now.contains(ScriptNeed.date) && _isDefault('date');
    final seed = now.contains(ScriptNeed.seed) && _isDefault('seed');
    if (!date && !seed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final time = DateTime.now();
      if (date) {
        _c.setValue(
          'date',
          formatDateTime(
            DateTime.utc(
              time.year,
              time.month,
              time.day,
              time.hour,
              time.minute,
              time.second,
            ),
          ),
        );
      }
      if (seed) _c.setValue('seed', randomSeed());
    });
  }

  bool _isDefault(String id) {
    final field = _c.definition.body.fields.firstWhere((f) => f.id == id);
    return _c.values[id] == field.defaultValue;
  }

  void _tell(String name) => ScaffoldMessenger.maybeOf(context)
    ?..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(_t(name))));

  Future<void> _open() async {
    final file = await _c.filePicker.pick(extensions: const ['script', 'txt']);
    if (file == null || !mounted) return;
    // Die alte App speicherte je Zeichen ein Byte.
    String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException {
      text = latin1.decode(file.bytes);
    }
    if (text.contains('\x00')) return _tell('not_text');
    _c.setValue('script', text);
  }

  Future<void> _save() async {
    final saved = await _c.saveFile?.call(
      FileValue('gcwizard.script', utf8.encode(_script), mime: 'text/plain'),
    );
    if (saved == false && mounted) _tell('save_failed');
  }

  Future<void> _help() async {
    final opened = await openManual(
      context,
      locale: _c.locale,
      openUrl: _c.map.openUrl,
    );
    if (!opened && mounted) _tell('help_failed');
  }

  void _continue() {
    final answer = _answer.text.trim();
    if (answer.isEmpty) return;
    _c.setValue('input', '${_c.values['input'] ?? ''} $answer'.trim());
    _answer.clear();
    _c.onStart?.call();
  }

  bool get _waits => switch (_c.output) {
    SectionsOutput(:final sections) => sections.any(
      (section) => section.labelKey == 'gcwizard_script.waiting_input',
    ),
    _ => false,
  };

  /// Zeigt das Feld, wenn das Skript es braucht oder ein Fehler daran hängt.
  bool _shows(ScriptNeed need) =>
      _needs.contains(need) || _c.state.error?.fields['field'] == need.name;

  @override
  Widget build(BuildContext context) {
    final error = _c.state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GcwCodeEditor(
          key: const ValueKey('field:script'),
          controller: _c.form.textController('script'),
          label: _t('script'),
          locale: _c.locale,
          clipboard: _c.clipboard,
          language: _language,
          errorText: error?.fields['field'] == 'script'
              ? errorMessage(_c.locale, error!)
              : null,
        ),
        const SizedBox(height: GcwMetrics.space8),
        Wrap(
          spacing: GcwMetrics.space8,
          runSpacing: GcwMetrics.space8,
          children: [
            _button('open', Icons.file_open_outlined, _open),
            _button(
              'save',
              Icons.save_outlined,
              _script.isEmpty || _c.saveFile == null ? null : _save,
            ),
            _button('help', Icons.help_outline, _help),
          ],
        ),
        // Die Namen in `ScriptNeed` sind die der Felder.
        for (final need in ScriptNeed.values)
          if (_shows(need)) ...[
            const SizedBox(height: GcwMetrics.space12),
            _c.field(need.name),
          ],
        if (_waits) ...[
          const SizedBox(height: GcwMetrics.space12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('gcwizard_script.answer'),
                  controller: _answer,
                  autocorrect: false,
                  decoration: InputDecoration(labelText: _t('answer')),
                  onSubmitted: (_) => _continue(),
                ),
              ),
              const SizedBox(width: GcwMetrics.space8),
              FilledButton(
                key: const ValueKey('gcwizard_script.continue'),
                onPressed: _continue,
                child: Text(_t('continue')),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _button(String name, IconData icon, VoidCallback? onPressed) =>
      OutlinedButton.icon(
        key: ValueKey('gcwizard_script.$name'),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(_t(name)),
      );
}
