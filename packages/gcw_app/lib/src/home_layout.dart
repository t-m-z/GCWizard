/// Blöcke der Startseite im Profil „Erfahren“ (UIX-APP-007, ui:ST-44–50).
/// Reine Daten: Reihenfolge, Darstellung je Block und eine gemeinsame Länge.
library;

import 'dart:convert';

enum HomeBlockId { intents, recent, favs, freq, cats }

enum BlockMode { off, list, tiles }

typedef HomeBlock = ({HomeBlockId id, BlockMode mode});

final class HomeLayout {
  const HomeLayout(this.blocks, this.length);

  /// Alle Blöcke in Anzeigereihenfolge, auch die ausgeschalteten.
  final List<HomeBlock> blocks;

  /// Einträge je Liste; Kachelblöcke zeigen einen mehr (ui:APP-51).
  final int length;

  static const lengths = [3, 5];

  static const standard = HomeLayout([
    (id: HomeBlockId.recent, mode: BlockMode.list),
    (id: HomeBlockId.favs, mode: BlockMode.tiles),
    (id: HomeBlockId.freq, mode: BlockMode.tiles),
    (id: HomeBlockId.intents, mode: BlockMode.off),
    (id: HomeBlockId.cats, mode: BlockMode.off),
  ], 3);

  /// Liest einen gespeicherten Satz. Unbekannte und doppelte Blöcke entfallen,
  /// fehlende stehen ausgeschaltet am Ende (ui:ST-48).
  factory HomeLayout.parse(String? raw) {
    if (raw == null) return standard;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return standard;
    }
    if (json case {
      'v': 1,
      'data': {'blocks': final List<Object?> stored} && final data,
    }) {
      final modes = <HomeBlockId, BlockMode>{};
      for (final entry in stored) {
        if (entry case {'id': final String id, 'mode': final String mode}) {
          final known = HomeBlockId.values.asNameMap()[id];
          if (known == null) continue;
          modes.putIfAbsent(
            known,
            () => BlockMode.values.asNameMap()[mode] ?? BlockMode.off,
          );
        }
      }
      for (final block in standard.blocks) {
        modes.putIfAbsent(block.id, () => BlockMode.off);
      }
      final length = data['len'];
      return HomeLayout([
        for (final MapEntry(:key, :value) in modes.entries)
          (id: key, mode: value),
      ], length is int && lengths.contains(length) ? length : standard.length);
    }
    return standard;
  }

  String encode() => jsonEncode({
    'v': 1,
    'data': {
      'blocks': [
        for (final block in blocks)
          {'id': block.id.name, 'mode': block.mode.name},
      ],
      'len': length,
    },
  });

  /// Weicht die Startseite vom Standard ab?
  bool get customized => encode() != standard.encode();

  HomeLayout withMode(HomeBlockId id, BlockMode mode) => HomeLayout([
    for (final block in blocks) block.id == id ? (id: id, mode: mode) : block,
  ], length);

  HomeLayout withLength(int length) => HomeLayout(blocks, length);

  /// Verschiebt den Block von [from] an die Stelle [to].
  HomeLayout moved(int from, int to) {
    final next = [...blocks];
    next.insert(to, next.removeAt(from));
    return HomeLayout(next, length);
  }
}
