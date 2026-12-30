/// Kleine Dialoge: bestätigen und nach einem Text fragen.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

/// Fragt nach; `false` auch bei Abbruch.
Future<bool> confirm(
  BuildContext context, {
  required String locale,
  required String text,
  required String action,
  String? cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(cancel ?? tr(locale, 'cancel')),
          ),
          FilledButton(
            key: const ValueKey('dialog.confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Fragt nach einem Text; `null` = abgebrochen. [check] liefert eine
/// Fehlermeldung, solange der Text nicht passt.
Future<String?> askText(
  BuildContext context, {
  required String locale,
  required String title,
  required String label,
  required String action,
  String initial = '',
  String? help,
  bool multiline = false,
  String? Function(String text)? check,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    locale: locale,
    title: title,
    label: label,
    action: action,
    initial: initial,
    help: help,
    multiline: multiline,
    check: check,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.locale,
    required this.title,
    required this.label,
    required this.action,
    required this.initial,
    required this.help,
    required this.multiline,
    required this.check,
  });

  final String locale, title, label, action, initial;
  final String? help;
  final bool multiline;
  final String? Function(String text)? check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final text = _text.text.trim();
    final error = widget.check?.call(text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const ValueKey('dialog.text'),
      controller: _text,
      autofocus: true,
      autocorrect: false,
      minLines: widget.multiline ? 3 : 1,
      maxLines: widget.multiline ? 8 : 1,
      onSubmitted: widget.multiline ? null : (_) => _done(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.help,
        helperMaxLines: 3,
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(widget.locale, 'cancel')),
      ),
      FilledButton(
        key: const ValueKey('dialog.done'),
        onPressed: _done,
        child: Text(widget.action),
      ),
    ],
  );
}
