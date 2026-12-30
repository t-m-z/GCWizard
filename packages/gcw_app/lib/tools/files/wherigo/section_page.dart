/// Eine Liste der Cartridge über die ganze Seite, mit Suche.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import 'reading.dart';
import 'widgets.dart';

class SectionPage extends StatefulWidget {
  const SectionPage(this.reading, this.section, {super.key});

  final CartridgeReading reading;
  final CartridgeSection section;

  @override
  State<SectionPage> createState() => _SectionPageState();
}

class _SectionPageState extends State<SectionPage> {
  late final _entries = widget.reading.entries(widget.section);

  /// Alle Texte eines Eintrags für die Suche; entsteht mit der ersten Suche.
  late final _texts = [
    for (final entry in _entries) normalizeSearch(_searchText(entry)),
  ];
  String _filter = '';

  String _searchText(CartridgeEntry entry) {
    final reading = widget.reading;
    return [
      entry.name,
      entry.lua,
      for (final row in [...entry.rows, ...entry.details]) reading.value(row),
      for (final answer in entry.answers) ...[
        ...answer.texts,
        for (final hash in answer.hashes) ...hash.matches,
        for (final step in answer.steps) step.text,
      ],
      for (final step in entry.steps) step.text,
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.reading.technical,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final reading = widget.reading;
    final needle = normalizeSearch(_filter);
    final shown = [
      for (var i = 0; i < _entries.length; i++)
        if (needle.isEmpty || _texts[i].contains(needle)) _entries[i],
    ];
    final map = cartridgeMap(reading.content, only: widget.section);
    final technical = reading.technical;
    final hashes =
        widget.section == CartridgeSection.inputs &&
        _entries.any((e) => e.answers.any((a) => a.hashes.isNotEmpty));
    return Scaffold(
      appBar: cartridgeAppBar(
        context,
        reading,
        '${reading.text(widget.section.name)} (${_entries.length})',
        actions: [
          if (map != null)
            IconButton(
              key: const ValueKey('wherigo.section_map'),
              tooltip: reading.text('map'),
              icon: const Icon(Icons.map_outlined),
              onPressed: () {
                Navigator.of(context).pop();
                reading.controller.openTool(
                  OpenToolAction('coords_openmap', {'content': map}),
                );
              },
            ),
          IconButton(
            key: const ValueKey('wherigo.section_technical'),
            tooltip: reading.text('technical'),
            isSelected: technical.value,
            icon: const Icon(Icons.build_outlined),
            selectedIcon: const Icon(Icons.build),
            onPressed: () => technical.value = !technical.value,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GcwMetrics.pagePadding,
              vertical: GcwMetrics.space8,
            ),
            child: TextField(
              key: const ValueKey('wherigo.filter'),
              decoration: InputDecoration(
                hintText: tr(reading.locale, 'search_in_list'),
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _filter = value),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(reading.text('nothing')))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GcwMetrics.pagePadding,
                    ),
                    itemCount: shown.length + (hashes ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (hashes && i == 0) return _hashHint(context);
                      final entry = shown[hashes ? i - 1 : i];
                      return _EntryCard(reading, widget.section, entry);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _hashHint(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
    child: Text(
      widget.reading.text('hash_hint'),
      style: Theme.of(context).textTheme.bodySmall,
    ),
  );
}

class _EntryCard extends StatelessWidget {
  const _EntryCard(this.reading, this.section, this.entry);

  final CartridgeReading reading;
  final CartridgeSection section;
  final CartridgeEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final technical = reading.technical.value;
    // Eine Meldung hat keinen Namen, nur eine Stelle im Code.
    final title = entry.name.isNotEmpty || section == CartridgeSection.messages
        ? entry.name
        : entry.lua.isEmpty
        ? reading.text('unnamed')
        : entry.lua;
    final media = section == CartridgeSection.media;
    return Card(
      margin: const EdgeInsets.only(bottom: GcwMetrics.space12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GcwMetrics.space16,
          GcwMetrics.space12,
          GcwMetrics.space16,
          GcwMetrics.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title.isNotEmpty) ...[
              Text(title, style: theme.titleMedium),
              const SizedBox(height: GcwMetrics.space8),
            ],
            if (technical && entry.lua.isNotEmpty && entry.lua != title)
              LabeledText(
                reading,
                label: reading.text('lua_name'),
                value: entry.lua,
              ),
            if (media)
              _pad(CartridgePicture(reading, entry))
            // Das Symbol ist meist dasselbe Bild in klein.
            else if (entry.media.firstOrNull case final picture?)
              _pad(CartridgeMedium(reading, picture)),
            for (final row in entry.rows) CartridgeRowView(reading, row),
            if (entry.center case final center?)
              CartridgePlace(
                reading,
                entry.points.isEmpty ? 'location' : 'center',
                center,
              ),
            for (final answer in entry.answers)
              if (_says(answer)) _answer(context, answer),
            CartridgeSteps(reading, entry.steps),
            if (technical) ...[
              if (entry.points.isNotEmpty)
                LabeledText(
                  reading,
                  label: reading.text('corners'),
                  value: entry.points
                      .map(reading.coordinate)
                      .map((text) => text.replaceAll('\n', ' '))
                      .join('\n'),
                ),
              for (final row in entry.details) CartridgeRowView(reading, row),
              if (entry.object case final object? when object.length > 0) ...[
                LabeledText(
                  reading,
                  label: reading.text('size'),
                  value: '${object.length} B',
                ),
                LabeledText(
                  reading,
                  label: reading.text('position'),
                  value: '${object.offset}',
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
    child: child,
  );

  /// Ohne technische Angaben fehlt, was nur Befehle ausführt.
  bool _says(CartridgeAnswer answer) =>
      answer.kind == CartridgeAnswerKind.answer ||
      reading.technical.value ||
      answer.steps.any((step) => step.kind != CartridgeStepKind.command);

  Widget _answer(BuildContext context, CartridgeAnswer answer) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Text(
            reading.text(answer.kind.name),
            style: theme.labelMedium?.copyWith(
              color: GcwTokens.of(context).textSecondary,
            ),
          ),
          for (final text in answer.texts)
            SelectableText(text, style: theme.titleSmall),
          for (final (:hash, :matches) in answer.hashes) ...[
            SelectableText(
              matches.isEmpty ? reading.text('no_match') : matches.join(' · '),
              style: theme.titleSmall,
            ),
            if (reading.technical.value || matches.isEmpty)
              Text(
                reading.text('hash').replaceAll('{hash}', '$hash'),
                style: theme.bodySmall,
              ),
          ],
          const SizedBox(height: GcwMetrics.space8),
          CartridgeSteps(reading, answer.steps),
        ],
      ),
    );
  }
}
