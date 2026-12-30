/// Dialog: einen Decoder wählen oder seine Einstellungen ändern.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_choice.dart';
import '../../../src/ui_kit/gcw_text_input.dart';

/// `null` = abgebrochen. Ohne [instance] lässt sich auch der Decoder wählen.
Future<MultiToolInstance?> editDecoder(
  BuildContext context, {
  required String locale,
  required ClipboardService clipboard,
  MultiToolInstance? instance,
}) => showDialog<MultiToolInstance>(
  context: context,
  builder: (_) => _DecoderDialog(locale, clipboard, instance),
);

class _DecoderDialog extends StatefulWidget {
  const _DecoderDialog(this.locale, this.clipboard, this.instance);

  final String locale;
  final ClipboardService clipboard;
  final MultiToolInstance? instance;

  @override
  State<_DecoderDialog> createState() => _DecoderDialogState();
}

class _DecoderDialogState extends State<_DecoderDialog> {
  late MultiToolInstance _instance;

  /// Eingaben der Zahlenfelder.
  final _numbers = <String, TextEditingController>{};
  String? _wrong;

  late final _members = [
    for (final member in multiToolMembers)
      (member.id, _t(member.choice.labelKey)),
  ]..sort((a, b) => a.$2.toLowerCase().compareTo(b.$2.toLowerCase()));

  String _t(String key) => tr(widget.locale, key);

  @override
  void initState() {
    super.initState();
    _show(widget.instance ?? _start(_members.first.$1));
  }

  @override
  void dispose() {
    for (final controller in _numbers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  MultiToolInstance _start(String id) =>
      MultiToolInstance(multiToolMembers.firstWhere((m) => m.id == id));

  void _show(MultiToolInstance instance) {
    _instance = instance;
    _wrong = null;
    for (final option in instance.member.options) {
      if (option.kind is IntegerFieldKind) {
        (_numbers['${instance.member.id}.${option.id}'] ??=
                    TextEditingController())
                .text =
            '${instance.values[option.id]}';
      }
    }
  }

  void _set(String option, Object value) => setState(
    () => _instance = MultiToolInstance(_instance.member, {
      ..._instance.values,
      option: value,
    }),
  );

  void _done() {
    final member = _instance.member;
    final values = {..._instance.values};
    for (final option in member.options) {
      if (option.kind case IntegerFieldKind(:final min, :final max)) {
        final number = int.tryParse(
          _numbers['${member.id}.${option.id}']!.text.trim(),
        );
        if (number == null ||
            number < (min ?? number) ||
            number > (max ?? number)) {
          return setState(() => _wrong = option.id);
        }
        values[option.id] = number;
      }
    }
    Navigator.of(context).pop(MultiToolInstance(member, values));
  }

  Widget _option(FieldSpec option) => switch (option.kind) {
    ChoiceFieldKind(:final options) => GcwChoice<String>(
      key: ValueKey('multi_tool.option.${option.id}'),
      label: _t(option.labelKey),
      options: [for (final choice in options) (choice.id, _t(choice.labelKey))],
      value: _instance.values[option.id]! as String,
      onChanged: (value) => _set(option.id, value),
    ),
    IntegerFieldKind(:final min, :final max) => GcwTextInput(
      key: ValueKey('multi_tool.option.${option.id}'),
      controller: _numbers['${_instance.member.id}.${option.id}']!,
      label: _t(option.labelKey),
      locale: widget.locale,
      clipboard: widget.clipboard,
      inputType: GcwInputType.integer,
      singleLine: true,
      helperText: _wrong == option.id ? null : '$min – $max',
      errorText: _wrong == option.id ? '$min – $max' : null,
    ),
    _ => const SizedBox.shrink(),
  };

  // Kein `AlertDialog`: Der fragt nach der natürlichen Breite, `GcwChoice`
  // misst aber den Platz, den es bekommt.
  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(GcwMetrics.space24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: GcwMetrics.space16,
          children: [
            Text(
              widget.instance == null
                  ? _t('multi_tool.add')
                  : _t(_instance.member.choice.labelKey),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.instance == null)
              GcwChoice<String>(
                key: const ValueKey('multi_tool.member'),
                label: _t('multi_tool.decoders'),
                options: _members,
                value: _instance.member.id,
                onChanged: (id) => setState(() => _show(_start(id))),
              ),
            for (final option in _instance.member.options) _option(option),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: GcwMetrics.space8,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(_t('cancel')),
                ),
                FilledButton(
                  key: const ValueKey('multi_tool.done'),
                  onPressed: _done,
                  child: Text(_t('multi_tool.done')),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
