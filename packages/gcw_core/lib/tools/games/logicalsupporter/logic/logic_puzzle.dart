/// Folgert aus Beziehungen alle weiteren.
///
/// Jedes Element gehört in jeder anderen Kategorie zu genau einem. Regeln:
/// Wer zu einem gehört, gehört nicht zu den übrigen. Bleibt nur eines, gehört es
/// dazu. Und was zusammengehört, hat zu allen anderen dieselben Beziehungen.
library;

import 'dart:typed_data';

import 'relation.dart';

const _yes = 1, _no = -1;

final class LogicPuzzle {
  final int categories, items;

  /// Quadratische Tabelle: 1 gehört dazu, −1 nicht, 0 offen.
  final Int8List _cells;
  final List<int> _queue = [];

  /// Die Beziehungen, die ohne Widerspruch gelten.
  final List<Relation> given;

  /// Die erste Beziehung, die den früheren widerspricht.
  final Relation? contradiction;

  LogicPuzzle._(
    this.categories,
    this.items,
    this._cells,
    this.given,
    this.contradiction,
  );

  int get _size => categories * items;

  /// Beziehungen außerhalb der Größe zählen nicht mit.
  factory LogicPuzzle(int categories, int items, Iterable<Relation> relations) {
    final size = categories * items;
    var puzzle = LogicPuzzle._(
      categories,
      items,
      Int8List(size * size),
      const [],
      null,
    );
    final given = <Relation>[];
    Relation? contradiction;
    for (final relation in relations) {
      if (relation.second.category >= categories ||
          relation.first.item >= items ||
          relation.second.item >= items) {
        continue;
      }
      final next = LogicPuzzle._(
        categories,
        items,
        Int8List.fromList(puzzle._cells),
        const [],
        null,
      );
      if (next._add(relation)) {
        puzzle = next;
        given.add(relation);
      } else {
        contradiction ??= relation;
      }
    }
    return LogicPuzzle._(
      categories,
      items,
      puzzle._cells,
      given,
      contradiction,
    );
  }

  int _index(Item item) => item.category * items + item.item;

  /// `null` heißt offen.
  bool? together(Item p, Item q) =>
      switch (_cells[_index(p) * _size + _index(q)]) {
        _yes => true,
        _no => false,
        _ => null,
      };

  bool _add(Relation relation) {
    if (!_set(
      _index(relation.first),
      _index(relation.second),
      relation.together ? _yes : _no,
    )) {
      return false;
    }
    while (_queue.isNotEmpty) {
      final q = _queue.removeLast(), p = _queue.removeLast();
      if (!(_cells[p * _size + q] == _yes ? _joined(p, q) : _apart(p, q))) {
        return false;
      }
    }
    return true;
  }

  /// Falsch bei einem Widerspruch.
  bool _set(int p, int q, int value) {
    final old = _cells[p * _size + q];
    if (old != 0) return old == value;
    _cells[p * _size + q] = value;
    _cells[q * _size + p] = value;
    _queue
      ..add(p)
      ..add(q);
    return true;
  }

  bool _joined(int p, int q) {
    final startP = p ~/ items * items, startQ = q ~/ items * items;
    for (var i = 0; i < items; i++) {
      if (startQ + i != q && !_set(p, startQ + i, _no)) return false;
      if (startP + i != p && !_set(q, startP + i, _no)) return false;
    }
    for (var other = 0; other < _size; other++) {
      final start = other ~/ items * items;
      if (start == startP || start == startQ) continue;
      final toP = _cells[p * _size + other], toQ = _cells[q * _size + other];
      if (toP != 0 && !_set(q, other, toP)) return false;
      if (toQ != 0 && !_set(p, other, toQ)) return false;
    }
    return true;
  }

  bool _apart(int p, int q) =>
      _oneLeft(p, q) && _oneLeft(q, p) && _passOn(p, q) && _passOn(q, p);

  /// Bleibt in der Kategorie von [q] nur ein Element für [p]?
  bool _oneLeft(int p, int q) {
    final start = q ~/ items * items;
    var open = -1;
    for (var i = start; i < start + items; i++) {
      final value = _cells[p * _size + i];
      if (value == _yes) return true;
      if (value == _no) continue;
      if (open >= 0) return true;
      open = i;
    }
    return open >= 0 && _set(p, open, _yes);
  }

  /// Was zu [p] gehört, gehört auch nicht zu [q].
  bool _passOn(int p, int q) {
    for (var other = 0; other < _size; other++) {
      if (_cells[p * _size + other] == _yes &&
          other ~/ items != q ~/ items &&
          !_set(other, q, _no)) {
        return false;
      }
    }
    return true;
  }

  /// Was zusammengehört, je Gruppe ein Element oder `null` je Kategorie.
  List<List<Item?>> get groups {
    final result = <List<Item?>>[];
    final seen = <int>{};
    for (var p = 0; p < _size; p++) {
      if (seen.contains(p)) continue;
      final group = [
        for (var q = 0; q < _size; q++)
          if (q == p || _cells[p * _size + q] == _yes) q,
      ];
      if (group.length < 2) continue;
      seen.addAll(group);
      result.add([
        for (var category = 0; category < categories; category++)
          group
              .where((q) => q ~/ items == category)
              .map((q) => (category: category, item: q % items))
              .firstOrNull,
      ]);
    }
    return result;
  }
}
