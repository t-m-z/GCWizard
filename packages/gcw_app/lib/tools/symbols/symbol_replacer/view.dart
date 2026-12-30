/// View des Tools `symbol_replacer` (`CustomBody`, ADR-0047/0051): Bild und
/// Symboltabelle wählen, erkannte Zeichen antippen und berichtigen.
library;

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/symbol_images.dart';
import '../../../src/views/tool_view.dart';
import 'edits.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const SymbolReplacerView();

typedef _Table = ({String key, String title});

String _key(String name) => 'symbol_replacer.$name';

final class SymbolReplacerView extends ToolViewBuilder {
  const SymbolReplacerView();

  @override
  Widget? build(BuildContext context, ToolViewController c) {
    const gap = SizedBox(height: GcwMetrics.space12, width: GcwMetrics.space8);
    Widget row(String a, String b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: c.field(a)),
        gap,
        Expanded(child: c.field(b)),
      ],
    );
    return Column(
      key: const ValueKey('view.symbol_replacer'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        c.field('file'),
        gap,
        c.field('source'),
        ListenableBuilder(
          listenable: c.form,
          builder: (context, _) =>
              _ChosenTable(key: const ValueKey('field:table'), controller: c),
        ),
        gap,
        row('black', 'gap'),
        gap,
        row('same', 'match'),
        gap,
        Text(
          tr(c.locale, _key('help')),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        gap,
        ListenableBuilder(
          listenable: c.form,
          builder: (context, _) =>
              _EditSummary(key: const ValueKey('field:letters'), controller: c),
        ),
      ],
    );
  }

  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) {
    if (output case SectionsOutput(:final sections)) {
      final byLabel = {for (final s in sections) s.labelKey: s.output};
      if ((byLabel[_key('text')], byLabel[_key('picture')]) case (
        final CustomOutput text,
        final BinaryOutput picture,
      )) {
        return _Result(
          result: _Reading.of(text),
          picture: picture.bytes,
          tables: byLabel[_key('tables')] as TableOutput?,
          controller: c,
        );
      }
    }
    return null;
  }
}

/// Zeile mit der gewählten Symboltabelle; leer, solange keine gebraucht wird.
class _ChosenTable extends StatelessWidget {
  const _ChosenTable({super.key, required this.controller});

  final ToolViewController controller;

  @override
  Widget build(BuildContext context) {
    final ToolViewController(:values, :locale, :symbolTables) = controller;
    if (values['source'] != 'table') return const SizedBox.shrink();
    final key = '${values['table'] ?? ''}';
    final tables = symbolTables.tables(locale);
    final table = tables.where((table) => table.key == key).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: GcwMetrics.space8),
      child: Row(
        spacing: GcwMetrics.space8,
        children: [
          if (table != null) _Logo(controller, table.key),
          Expanded(child: Text(table?.title ?? tr(locale, _key('table_none')))),
          FilledButton.tonal(
            key: const ValueKey('symbol_replacer.choose'),
            onPressed: () async {
              final chosen = await showDialog<String>(
                context: context,
                builder: (_) =>
                    Dialog.fullscreen(child: _Picker(controller, tables)),
              );
              if (chosen != null) controller.setValue('table', chosen);
            },
            child: Text(tr(locale, _key('choose'))),
          ),
        ],
      ),
    );
  }
}

/// Wie viel von Hand geändert ist.
class _EditSummary extends StatelessWidget {
  const _EditSummary({super.key, required this.controller});

  final ToolViewController controller;

  @override
  Widget build(BuildContext context) {
    final ToolViewController(:values, :locale) = controller;
    final json = '${values['letters'] ?? ''}';
    if (json.isEmpty) {
      return Text(
        tr(locale, _key('letters_none')),
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    final changes = RegExp(r'\[\d+,\d+\]|"\d+":').allMatches(json).length;
    return Row(
      children: [
        Expanded(
          child: Text(
            tr(locale, _key('letters')).replaceAll('{n}', '$changes'),
          ),
        ),
        TextButton(
          key: const ValueKey('symbol_replacer.reset'),
          onPressed: () => controller.setValue('letters', ''),
          child: Text(tr(locale, _key('reset'))),
        ),
      ],
    );
  }
}

/// Alle Symboltabellen mit Bild und Titel; Antippen wählt.
class _Picker extends StatefulWidget {
  const _Picker(this.controller, this.tables);

  final ToolViewController controller;
  final List<_Table> tables;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final locale = widget.controller.locale;
    final needle = normalizeSearch(_filter);
    final shown = [
      for (final table in widget.tables)
        if (normalizeSearch(table.title).contains(needle)) table,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, _key('table')))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space16),
            child: TextField(
              key: const ValueKey('symbol_replacer.filter'),
              decoration: InputDecoration(
                hintText: tr(locale, 'search_in_list'),
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _filter = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) => ListTile(
                key: ValueKey('symbol_replacer.table.${shown[i].key}'),
                leading: _Logo(widget.controller, shown[i].key),
                title: Text(shown[i].title),
                onTap: () => Navigator.of(context).pop(shown[i].key),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Das kleine Bild einer Symboltabelle.
class _Logo extends StatefulWidget {
  _Logo(this.controller, this.table) : super(key: ValueKey('logo.$table'));

  final ToolViewController controller;
  final String table;

  @override
  State<_Logo> createState() => _LogoState();
}

class _LogoState extends State<_Logo> {
  late final Future<Uint8List> _logo = widget.controller.symbolTables.logo(
    widget.table,
  );

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 40,
    child: FittedBox(
      child: FutureBuilder(
        future: _logo,
        builder: (context, snapshot) => SymbolImage(snapshot.data),
      ),
    ),
  );
}

typedef _Group = ({
  List<int> symbols,
  String? text,
  String? name,
  int? similarity,
});

/// Das Ergebnis des Kerns (`CustomOutput.data`) mit Typen.
final class _Reading {
  _Reading({
    required this.table,
    required this.size,
    required this.boxes,
    required this.before,
    required this.groups,
  });

  final String? table;
  final Size size;
  final List<Rect> boxes;

  /// Was vor jedem Zeichen steht: nichts, ein Leerzeichen oder eine neue Zeile.
  final List<String> before;
  final List<_Group> groups;

  factory _Reading.of(CustomOutput output) {
    final data = output.data;
    List<Map<String, Object?>> list(String key) =>
        (data[key]! as List<Object?>).cast<Map<String, Object?>>();
    final symbols = list('symbols');
    final members = <int, List<int>>{};
    for (final (i, symbol) in symbols.indexed) {
      members.putIfAbsent(symbol['group']! as int, () => []).add(i);
    }
    return _Reading(
      table: data['table'] as String?,
      size: Size(
        (data['width']! as int).toDouble(),
        (data['height']! as int).toDouble(),
      ),
      boxes: [
        for (final symbol in symbols)
          if ((symbol['box']! as List<Object?>).cast<int>() case [
            final left,
            final top,
            final width,
            final height,
          ])
            Rect.fromLTWH(
              left.toDouble(),
              top.toDouble(),
              width.toDouble(),
              height.toDouble(),
            ),
      ],
      before: [for (final symbol in symbols) symbol['before']! as String],
      groups: [
        for (final (i, group) in list('groups').indexed)
          (
            symbols: members[i]!,
            text: group['text'] as String?,
            name: group['name'] as String?,
            similarity: group['similarity'] as int?,
          ),
      ],
    );
  }

  int groupOf(int symbol) =>
      groups.indexWhere((group) => group.symbols.contains(symbol));
}

class _Result extends StatefulWidget {
  const _Result({
    required this.result,
    required this.picture,
    required this.tables,
    required this.controller,
  });

  final _Reading result;
  final Uint8List picture;
  final TableOutput? tables;
  final ToolViewController controller;

  @override
  State<_Result> createState() => _ResultState();
}

class _ResultState extends State<_Result> {
  static const _step = 60;

  /// Das Bild zum Ausschneiden der Zeichen.
  ui.Image? _image;

  /// Die Symboltabelle mit den Texten in der Sprache des Nutzers.
  SymbolTable? _table;
  String? _loaded;
  int _count = _step;

  ToolViewController get _c => widget.controller;
  _Reading get _result => widget.result;

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
    unawaited(_loadTable());
  }

  @override
  void didUpdateWidget(_Result old) {
    super.didUpdateWidget(old);
    if (!identical(old.picture, widget.picture)) unawaited(_decode());
    unawaited(_loadTable());
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    final picture = widget.picture;
    final codec = await ui.instantiateImageCodec(picture);
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    if (!mounted || !identical(picture, widget.picture)) {
      image.dispose();
      return;
    }
    setState(() {
      _image?.dispose();
      _image = image;
    });
  }

  Future<void> _loadTable() async {
    final key = _result.table;
    final wanted = '$key ${_c.locale}';
    if (wanted == _loaded) return;
    _loaded = wanted;
    _table = null;
    if (key == null) return;
    try {
      final table = await _c.symbolTables.load(key, _c.locale);
      if (mounted && wanted == _loaded) setState(() => _table = table);
    } on Object {
      // Ohne die Tabelle bleiben die Texte des Kerns stehen.
      _loaded = null;
    }
  }

  SymbolEntry? _entry(_Group group) => group.name == null
      ? null
      : _table?.entries.where((entry) => entry.name == group.name).firstOrNull;

  String? _text(_Group group) => _entry(group)?.code ?? group.text;

  String get _fullText {
    final texts = [for (final group in _result.groups) _text(group) ?? '?'];
    final of = List.filled(_result.boxes.length, 0);
    for (final (i, group) in _result.groups.indexed) {
      for (final symbol in group.symbols) {
        of[symbol] = i;
      }
    }
    return [
      for (final (i, before) in _result.before.indexed)
        '$before${texts[of[i]]}',
    ].join();
  }

  void _change(void Function(Edits edits) change) {
    final file = _c.values['file'];
    final edits = Edits.read(
      '${_c.values['letters'] ?? ''}',
      count: _result.boxes.length,
      bytes: file is FileValue ? file.size : 0,
    );
    change(edits);
    _c.setValue('letters', edits.length == 0 ? '' : edits.toJson());
  }

  Future<void> _edit(int index) async {
    final group = _result.groups[index];
    final image = _image;
    if (image == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) => _EditDialog(
        locale: _c.locale,
        group: group,
        text: _text(group),
        entryImage: _table?.images[_entry(group)?.image],
        crop: (symbol, size) => _Crop(image, _result.boxes[symbol], size),
        others: [
          for (final (i, other) in _result.groups.indexed)
            if (i != index) other,
        ],
        textOf: _text,
        onChange: _change,
      ),
    );
  }

  void _tap(Offset position, double scale) {
    final at = position / scale;
    var best = -1;
    var distance = double.infinity;
    for (final (i, box) in _result.boxes.indexed) {
      // Ein Finger trifft kleine Zeichen nicht genau.
      if (!box.inflate(12 / scale).contains(at)) continue;
      final away = (box.center - at).distance;
      if (away < distance) {
        distance = away;
        best = i;
      }
    }
    if (best >= 0) unawaited(_edit(_result.groupOf(best)));
  }

  @override
  Widget build(BuildContext context) {
    final locale = _c.locale;
    final image = _image;
    final titles = Theme.of(context).textTheme.titleSmall;
    final groups = _result.groups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GcwMetrics.space8,
      children: [
        GcwResult(
          text: _fullText,
          title: tr(locale, _key('text')),
          locale: locale,
          clipboard: _c.clipboard,
          monospace: true,
        ),
        if (widget.tables case final tables?)
          _card([
            Text(tr(locale, _key('tables')), style: titles),
            for (final [title, similarity] in tables.rows)
              _candidate(title, similarity),
          ]),
        _card([
          Text(
            tr(locale, _key('symbols'))
                .replaceAll('{n}', '${_result.boxes.length}')
                .replaceAll('{m}', '${groups.length}'),
            style: titles,
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              // Kleine Bilder höchstens doppelt so groß zeigen.
              final width = constraints.maxWidth.clamp(
                0.0,
                _result.size.width * 2,
              );
              final scale = width / _result.size.width;
              return GestureDetector(
                key: const ValueKey('symbol_replacer.picture'),
                onTapUp: (details) => _tap(details.localPosition, scale),
                child: SizedBox(
                  width: width,
                  height: _result.size.height * scale,
                  child: Image.memory(
                    widget.picture,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    semanticLabel: tr(locale, _key('picture')),
                  ),
                ),
              );
            },
          ),
          if (image != null)
            Wrap(
              spacing: GcwMetrics.space8,
              runSpacing: GcwMetrics.space8,
              children: [
                for (final (i, group) in groups.take(_count).indexed)
                  _SymbolButton(
                    key: ValueKey('symbol_replacer.group.$i'),
                    label: tr(locale, _key('edit')),
                    text: _text(group) ?? '?',
                    count: group.symbols.length,
                    image: _Crop(image, _result.boxes[group.symbols.first], 48),
                    onTap: () => _edit(i),
                  ),
              ],
            ),
          if (groups.length > _count)
            FilledButton.tonal(
              key: const ValueKey('symbol_replacer.more'),
              onPressed: () => setState(() => _count += _step),
              child: Text(tr(locale, _key('more'))),
            ),
        ]),
      ],
    );
  }

  Widget _card(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space12,
        children: children,
      ),
    ),
  );

  /// Eine gefundene Tabelle; Antippen liest das Bild mit ihr.
  Widget _candidate(String titleKey, String similarity) {
    final key = titleKey.substring(
      symbolTablePrefix.length,
      titleKey.length - '.title'.length,
    );
    return ListTile(
      key: ValueKey('symbol_replacer.candidate.$key'),
      contentPadding: EdgeInsets.zero,
      leading: _Logo(_c, key),
      title: Text(tr(_c.locale, titleKey)),
      trailing: Text(similarity),
      selected: key == _result.table,
      onTap: () {
        _c.setValue('table', key);
        _c.setValue('source', 'table');
      },
    );
  }
}

/// Ein Ausschnitt aus dem Bild, eingepasst in ein Quadrat.
class _Crop extends StatelessWidget {
  const _Crop(this.image, this.box, this.size);

  final ui.Image image;
  final Rect box;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _CropPainter(image, box));
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.image, this.box);

  final ui.Image image;
  final Rect box;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final fitted = applyBoxFit(BoxFit.contain, box.size, size);
    canvas.drawImageRect(
      image,
      box,
      Alignment.center.inscribe(fitted.destination, Offset.zero & size),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.image != image || old.box != box;
}

/// Ein Zeichen zum Antippen, darunter sein Text und wie oft es vorkommt.
class _SymbolButton extends StatelessWidget {
  const _SymbolButton({
    super.key,
    required this.label,
    required this.image,
    required this.onTap,
    this.text,
    this.count = 1,
  });

  final String label;
  final Widget image;
  final VoidCallback onTap;
  final String? text;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: [label, ?text].join(' '),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(GcwMetrics.space8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  image,
                  if (text case final text?)
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  if (count > 1)
                    Text('× $count', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Gruppe ändern: Text eingeben, Zeichen trennen, mit einer anderen
/// zusammenlegen. Jede Änderung schließt den Dialog, denn danach rechnet das
/// Tool neu und die Gruppen sind andere.
class _EditDialog extends StatefulWidget {
  const _EditDialog({
    required this.locale,
    required this.group,
    required this.text,
    required this.entryImage,
    required this.crop,
    required this.others,
    required this.textOf,
    required this.onChange,
  });

  final String locale;
  final _Group group;
  final String? text;

  /// Bild aus der Symboltabelle.
  final Uint8List? entryImage;
  final Widget Function(int symbol, double size) crop;
  final List<_Group> others;
  final String? Function(_Group group) textOf;
  final void Function(void Function(Edits edits) change) onChange;

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  /// Mehr Zeichen zeigt der Dialog nicht auf einmal.
  static const _most = 60;

  late final _controller = TextEditingController(text: widget.text);

  List<int> get _symbols => widget.group.symbols;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply(void Function(Edits edits) change) {
    Navigator.of(context).pop();
    widget.onChange(change);
  }

  void _applyText() =>
      _apply((edits) => edits.setText(_symbols, _controller.text));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String text(String name) => tr(widget.locale, _key(name));
    Widget wrap(List<Widget> children) => Wrap(
      spacing: GcwMetrics.space8,
      runSpacing: GcwMetrics.space8,
      children: children,
    );
    return AlertDialog(
      scrollable: true,
      title: Text(text('edit')),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space12,
        children: [
          Row(
            spacing: GcwMetrics.space16,
            children: [
              widget.crop(_symbols.first, 72),
              if (widget.entryImage case final image?) ...[
                SymbolImage(image),
                Expanded(
                  child: Text(
                    text('in_table')
                        .replaceAll('{n}', '${widget.group.similarity}'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ],
          ),
          TextField(
            key: const ValueKey('symbol_replacer.letter'),
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(labelText: text('text')),
            onSubmitted: (_) => _applyText(),
          ),
          if (_symbols.length > 1) ...[
            Text(text('group'), style: theme.textTheme.titleSmall),
            Text(text('split'), style: theme.textTheme.bodySmall),
            wrap([
              for (final symbol in _symbols.take(_most))
                _SymbolButton(
                  key: ValueKey('symbol_replacer.split.$symbol'),
                  label: text('split'),
                  image: widget.crop(symbol, 40),
                  onTap: () => _apply((edits) => edits.split(symbol, _symbols)),
                ),
            ]),
          ],
          if (widget.others.isNotEmpty) ...[
            Text(text('join'), style: theme.textTheme.titleSmall),
            wrap([
              for (final other in widget.others.take(_most))
                _SymbolButton(
                  key: ValueKey('symbol_replacer.join.${other.symbols.first}'),
                  label: text('join'),
                  text: widget.textOf(other) ?? '?',
                  image: widget.crop(other.symbols.first, 40),
                  onTap: () => _apply(
                    (edits) => edits.join(_symbols, other.symbols.first),
                  ),
                ),
            ]),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr(widget.locale, 'cancel')),
        ),
        FilledButton(
          key: const ValueKey('symbol_replacer.apply'),
          onPressed: _applyText,
          child: Text(text('done')),
        ),
      ],
    );
  }
}
