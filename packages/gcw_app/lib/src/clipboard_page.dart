/// Seite `/clipboard`: Einträge der App-Zwischenablage ansehen, ändern und
/// löschen (NAV-002, ui:APP-175).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'frame_data.dart';
import 'l10n.dart';
import 'tokens.dart';

class ClipboardPage extends StatefulWidget {
  const ClipboardPage({super.key, required this.clipboard, required this.data});

  final ClipboardService clipboard;

  /// Für den Hinweis, wann Einträge verschwinden.
  final FrameData data;

  @override
  State<ClipboardPage> createState() => _ClipboardPageState();
}

class _ClipboardPageState extends State<ClipboardPage> {
  /// `null`, bis der Speicher gelesen ist.
  List<ClipboardEntry>? _entries;

  /// Der gerade geöffnete Eintrag und sein Text.
  String? _editing;
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _show(widget.clipboard.load());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _show(Future<List<ClipboardEntry>> change) async {
    final entries = await change;
    if (mounted) setState(() => _entries = entries);
  }

  void _edit(ClipboardEntry entry) => setState(() {
    _editing = entry.id;
    _text.text = entry.text;
  });

  void _save(ClipboardEntry entry) {
    setState(() => _editing = null);
    _show(widget.clipboard.update(entry.id, _text.text));
  }

  Future<void> _clear(String locale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('clipboard.confirm'),
        title: Text(tr(locale, 'clipboard.clear_title')),
        content: Text(tr(locale, 'clipboard.clear_hint')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(tr(locale, 'cancel')),
          ),
          FilledButton(
            key: const ValueKey('clipboard.confirm.ok'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(tr(locale, 'clipboard.clear')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.clipboard.clear();
    await _show(widget.clipboard.load());
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final entries = _entries;
    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'clipboard.title'))),
      body: entries == null
          ? const SizedBox.shrink()
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                // `builder`: Die Zahl der Einträge ist nicht begrenzt.
                child: ListView.separated(
                  padding: const EdgeInsets.all(GcwMetrics.space16),
                  itemCount: entries.isEmpty ? 2 : entries.length + 2,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: GcwMetrics.space8),
                  itemBuilder: (context, i) {
                    if (i == 0) return _hint(locale);
                    if (entries.isEmpty) {
                      return Text(tr(locale, 'clipboard_empty'));
                    }
                    if (i > entries.length) return _clearButton(locale);
                    final entry = entries[i - 1];
                    return entry.id == _editing
                        ? _editor(locale, entry)
                        : _row(locale, entry);
                  },
                ),
              ),
            ),
    );
  }

  Widget _hint(String locale) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final tokens = GcwTokens.of(context);
      final retention = widget.data.retention;
      return Card(
        margin: EdgeInsets.zero,
        color: tokens.accentSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
          side: BorderSide(color: tokens.accentText),
        ),
        child: ListTile(
          leading: Icon(Icons.info_outline, color: tokens.accentText),
          title: Text(
            [
              tr(locale, 'clipboard.hint'),
              // `0` heißt: nach diesem Kriterium wird nie gelöscht (STATE-041).
              if (retention.clipboardDays case final days when days > 0)
                tr(locale, 'clipboard.keep_days').replaceAll('{n}', '$days'),
              if (retention.clipboardEntries case final n when n > 0)
                tr(locale, 'clipboard.keep_entries').replaceAll('{n}', '$n'),
            ].join(' '),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    },
  );

  Widget _row(String locale, ClipboardEntry entry) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      key: ValueKey('clipboard.${entry.id}'),
      title: Text(
        _stamp(entry.created),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      subtitle: Text(
        entry.text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      trailing: IconButton(
        key: ValueKey('clipboard.delete.${entry.id}'),
        tooltip: tr(locale, 'clipboard.delete'),
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _show(widget.clipboard.remove(entry.id)),
      ),
      onTap: () => _edit(entry),
    ),
  );

  Widget _editor(String locale, ClipboardEntry entry) => Card(
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
      side: BorderSide(
        color: GcwTokens.of(context).accentText,
        width: GcwMetrics.focusWidth,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GcwMetrics.space8,
        children: [
          Text(
            _stamp(entry.created),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextField(
            key: const ValueKey('clipboard.text'),
            controller: _text,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            minLines: 3,
            maxLines: 10,
            decoration: InputDecoration(
              labelText: tr(locale, 'clipboard.text'),
            ),
          ),
          Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            children: [
              // Ein leerer Eintrag wäre nicht einfügbar; dafür gibt es Löschen.
              ListenableBuilder(
                listenable: _text,
                builder: (_, _) => FilledButton(
                  key: const ValueKey('clipboard.save'),
                  onPressed: _text.text.isEmpty ? null : () => _save(entry),
                  child: Text(tr(locale, 'save')),
                ),
              ),
              OutlinedButton(
                key: const ValueKey('clipboard.cancel'),
                onPressed: () => setState(() => _editing = null),
                child: Text(tr(locale, 'cancel')),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _clearButton(String locale) {
    final error = Theme.of(context).colorScheme.error;
    return Center(
      child: OutlinedButton.icon(
        key: const ValueKey('clipboard.clear'),
        style: OutlinedButton.styleFrom(
          foregroundColor: error,
          side: BorderSide(color: error),
        ),
        onPressed: () => _clear(locale),
        icon: const Icon(Icons.delete_outline),
        label: Text(tr(locale, 'clipboard.clear')),
      ),
    );
  }

  static String _stamp(DateTime at) {
    final t = at.toLocal();
    String two(int n) => '$n'.padLeft(2, '0');
    return '${two(t.day)}.${two(t.month)}.${t.year}, '
        '${two(t.hour)}:${two(t.minute)}';
  }
}
