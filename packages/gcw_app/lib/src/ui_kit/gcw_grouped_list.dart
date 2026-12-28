/// `GcwGroupedList`: Liste in Buchstabengruppen mit angehefteten Köpfen und
/// Buchstabenleiste (UI-Handbuch 46, ui:APP-94–96, UI-028).
///
/// **Was Flutter mitbringt und was nicht:**
/// - Angeheftete Gruppenköpfe: **ja, nativ**. `CustomScrollView` mit je einer
///   `SliverMainAxisGroup` pro Buchstabe; darin `PinnedHeaderSliver` (Kopf)
///   und `SliverList` (Einträge). Der Kopf bleibt oben, bis die nächste Gruppe
///   ihn wegschiebt, weil die Gruppe ihn in ihren Grenzen hält.
/// - Buchstabenleiste (Springen zu einer Gruppe): **nein**, es gibt kein
///   Flutter-Widget dafür und keinen Sprung „zu Index n“. Der Prototyp baut
///   sie selbst: springen und nachführen (`_jumpTo`, Q-23), geprüft mit 800
///   Einträgen.
///
/// Die Liste filtert und sortiert nicht: Sie gruppiert, was sie bekommt.
library;

import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Gruppenschlüssel eines Titels: erster Buchstabe ohne Umlaut, sonst `#`
/// (ui:APP-94: Ä/Ö/Ü zählen als A/O/U).
String letterOf(String title) {
  if (title.isEmpty) return '#';
  final first = title[0].toUpperCase();
  const umlauts = {'Ä': 'A', 'Ö': 'O', 'Ü': 'U'};
  final letter = umlauts[first] ?? first;
  return RegExp('[A-Z]').hasMatch(letter) ? letter : '#';
}

class GcwGroupedList<T> extends StatefulWidget {
  const GcwGroupedList({
    super.key,
    required this.items,
    required this.titleOf,
    required this.itemBuilder,
    this.grouped = true,
    this.groupMinItems = 13,
    this.scrubberMinItems = 40,
  });

  /// Bereits gefiltert und sortiert.
  final List<T> items;
  final String Function(T item) titleOf;
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// `false` bei Sortierung „Häufig“/„Zuletzt“: dann gibt es keine Gruppen.
  final bool grouped;

  /// Schwellen aus der UI-Spec (APP-94/95). Der Prototyp hat nur 11 Tools und
  /// setzt sie zur Anschauung niedriger (siehe `home_page.dart`).
  final int groupMinItems;
  final int scrubberMinItems;

  @override
  State<GcwGroupedList<T>> createState() => _GcwGroupedListState<T>();
}

class _GcwGroupedListState<T> extends State<GcwGroupedList<T>> {
  /// Ein Schlüssel je Gruppenkopf, damit die Leiste dorthin springen kann.
  final Map<String, GlobalKey> _headerKeys = {};
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Sprung zu einer Gruppe (Q-23): springen und nachführen.
  ///
  /// Die Köpfe selbst sind immer gebaut (Sliver einer `CustomScrollView` sind
  /// nicht faul, nur die Zeilen in `SliverList`). Ihre **Lage** ist aber eine
  /// Schätzung, solange die Zeilen davor nie gebaut wurden. Ein einzelnes
  /// `ensureVisible` landet deshalb bei 800 Tools daneben. Darum: zur
  /// geschätzten Lage springen, einen Frame warten (dabei werden die Zeilen
  /// dort gebaut und die Schätzung genauer), erneut fragen, bis die Lage
  /// stillsteht. Flutter-Bordmittel, kein Paket.
  Future<void> _jumpTo(String letter) async {
    for (var attempt = 0; attempt < 8 && mounted; attempt++) {
      final box = _headerKeys[letter]?.currentContext?.findRenderObject();
      if (box == null) return;
      final p = _scroll.position;
      final target = RenderAbstractViewport.of(box)
          .getOffsetToReveal(box, 0)
          .offset
          .clamp(p.minScrollExtent, p.maxScrollExtent);
      if ((target - p.pixels).abs() < 1) return; // steht still: angekommen
      _scroll.jumpTo(target);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final grouped = widget.grouped && items.length >= widget.groupMinItems;
    if (!grouped) {
      return ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: GcwMetrics.space8),
        itemBuilder: (context, i) => widget.itemBuilder(context, items[i]),
      );
    }
    // Gruppen in Reihenfolge des ersten Auftretens (Liste ist A–Z sortiert).
    final groups = <String, List<T>>{};
    for (final item in items) {
      (groups[letterOf(widget.titleOf(item))] ??= []).add(item);
    }
    final theme = Theme.of(context);
    final list = CustomScrollView(
      key: const ValueKey('gcw_grouped_list'),
      controller: _scroll,
      slivers: [
        for (final MapEntry(key: letter, value: members) in groups.entries)
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(
                child: Container(
                  key: _headerKeys.putIfAbsent(letter, GlobalKey.new),
                  color:
                      theme.scaffoldBackgroundColor, // deckt Zeilen darunter ab
                  padding: const EdgeInsets.fromLTRB(
                    GcwMetrics.space4,
                    GcwMetrics.space8,
                    GcwMetrics.space4,
                    GcwMetrics.space4,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      letter,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.secondary, // accent-text
                      ),
                    ),
                  ),
                ),
              ),
              SliverList.separated(
                itemCount: members.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: GcwMetrics.space8),
                itemBuilder: (context, i) =>
                    widget.itemBuilder(context, members[i]),
              ),
            ],
          ),
      ],
    );
    if (items.length < widget.scrubberMinItems) return list;
    return Row(
      children: [
        Expanded(child: list),
        _Scrubber(letters: groups.keys.toList(), onLetter: _jumpTo),
      ],
    );
  }
}

/// Buchstabenleiste am rechten Rand (ui:APP-95). Eigenbau: Flutter hat keine.
class _Scrubber extends StatelessWidget {
  const _Scrubber({required this.letters, required this.onLetter});

  final List<String> letters;
  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      key: const ValueKey('gcw_grouped_list.scrubber'),
      children: [
        for (final letter in letters)
          InkWell(
            key: ValueKey('gcw_grouped_list.letter.$letter'),
            onTap: () => onLetter(letter),
            child: SizedBox(
              width: GcwMetrics.space32,
              height: GcwMetrics.space24,
              child: Center(
                child: Text(
                  letter,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
