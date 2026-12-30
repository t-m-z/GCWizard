/// Texte, Listen, Dateien, Datum und Uhrzeit im Skript.
library;

import '../substitution/substitution.dart';
import 'state.dart';
import 'values.dart';

ScriptFunction _pad(String Function(String text, String char, int width) pad) =>
    (
      arguments: 3,
      call: (_, args) {
        final text = toText(args[0]), char = toText(args[1]);
        final width = toInteger(args[2]);
        if (width * (char.isEmpty ? 1 : char.length) > maxScriptSize) {
          throw ScriptError.tooLarge;
        }
        return pad(text, char, width);
      },
    );

/// Funktion, die eine Liste ändert. Das Ergebnis ist leer.
ScriptFunction _change(
  int arguments,
  void Function(ScriptState state, ScriptList list, List<Object> args) change,
) => (
  arguments: arguments,
  call: (state, args) {
    change(state, toList(args[0]), args);
    return '';
  },
);

String _part(String text, int start, int end) =>
    start < 0 || end < start || end > text.length
    ? throw ScriptError.range
    : text.substring(start, end);

String _two(int value) => '$value'.padLeft(2, '0');

final scriptTextFunctions = <String, ScriptFunction>{
  'STR': (
    arguments: 1,
    call: (_, args) {
      final value = toReal(args[0]);
      if (args[0] is int) return '${args[0]}';
      if (!value.isFinite) return '${args[0]}';
      return value.toStringAsFixed(value == value.floorToDouble() ? 0 : 3);
    },
  ),
  'VAL': (
    arguments: 1,
    call: (_, args) => switch (args[0]) {
      final String text => Real(
        toReal(readNumber(text.trim()) ?? (throw ScriptError.type)),
      ),
      ScriptList() => throw ScriptError.type,
      final value => value,
    },
  ),
  'LEN': (arguments: 1, call: (_, args) => toText(args[0]).length),
  'CHAR': (
    arguments: 1,
    call: (_, args) {
      final code = toInteger(args[0]);
      if (code < 0 || code > 0x10FFFF) throw ScriptError.range;
      return String.fromCharCode(code);
    },
  ),
  'ASC': (
    arguments: 1,
    call: (_, args) {
      final text = toText(args[0]);
      return text.isEmpty ? throw ScriptError.range : text.codeUnitAt(0);
    },
  ),
  'LEFT': (
    arguments: 2,
    call: (_, args) => _part(toText(args[0]), 0, toInteger(args[1])),
  ),
  'RIGHT': (
    arguments: 2,
    call: (_, args) {
      final text = toText(args[0]);
      return _part(text, text.length - toInteger(args[1]), text.length);
    },
  ),
  // Die erste Stelle hat die Nummer 1.
  'MID': (
    arguments: 3,
    call: (_, args) {
      final start = toInteger(args[1]) - 1;
      return _part(toText(args[0]), start, start + toInteger(args[2]));
    },
  ),
  'SUBST': (
    arguments: 4,
    call: (_, args) {
      final text = toText(args[0]), from = toText(args[1]);
      final to = toText(args[2]);
      if (text.length * (to.length + 1) > maxScriptSize) {
        throw ScriptError.tooLarge;
      }
      return substitution(text, {
        from: to,
      }, caseSensitive: toInteger(args[3]) == 1);
    },
  ),
  'PADLEFT': _pad((text, char, width) => text.padLeft(width, char)),
  'PADRIGHT': _pad((text, char, width) => text.padRight(width, char)),
  // Bei ungerader Zahl steht ein Zeichen mehr links.
  'PADCENTER': _pad((text, char, width) {
    final missing = width - text.length;
    return missing <= 0
        ? text
        : char * ((missing + 1) ~/ 2) + text + char * (missing ~/ 2);
  }),
  'DATE': (
    arguments: 0,
    call: (state, _) =>
        '${'${state.now.year}'.padLeft(4, '0')}/${_two(state.now.month)}/${_two(state.now.day)}',
  ),
  'TIME': (
    arguments: 0,
    call: (state, _) =>
        '${_two(state.now.hour)}:${_two(state.now.minute)}:${_two(state.now.second)}',
  ),

  // Listen
  'LISTCLEAR': _change(1, (_, list, _) => list.items = []),
  'LISTADD': _change(2, (_, list, args) => list.add(args[1])),
  'LISTADDALL': _change(2, (_, list, args) => list.addAll(toList(args[1]))),
  'LISTINSERT': _change(3, (_, list, args) {
    final index = _index(list, args[1]);
    list
      ..add('')
      ..items.removeLast()
      ..items.insert(index, args[2]);
  }),
  'LISTREMOVE': _change(2, (_, list, args) {
    final index = list.items.indexWhere((item) => same(item, args[1]));
    if (index >= 0) list.items.removeAt(index);
  }),
  'LISTREMOVEAT': _change(
    2,
    (_, list, args) => list.items.removeAt(_index(list, args[1])),
  ),
  'LISTREMOVELAST': _change(1, (_, list, _) {
    if (list.items.isEmpty) throw ScriptError.range;
    list.items.removeLast();
  }),
  'LISTSHUFFLE': _change(
    1,
    (state, list, _) => list.items = state.random.shuffle(list.items),
  ),
  // 0 kehrt die Reihenfolge um, 1 sortiert aufsteigend.
  'LISTSORT': _change(2, (_, list, args) {
    switch (toInteger(args[1])) {
      case 0:
        list.items = list.items.reversed.toList();
      case 1:
        list.items.sort(sortOrder);
      default:
        throw ScriptError.argument;
    }
  }),
  'LISTLENGTH': (arguments: 1, call: (_, args) => toList(args[0]).items.length),
  'LISTISEMPTY': (
    arguments: 1,
    call: (_, args) => toList(args[0]).items.isEmpty ? 1 : 0,
  ),
  'LISTISNOTEMPTY': (
    arguments: 1,
    call: (_, args) => toList(args[0]).items.isEmpty ? 0 : 1,
  ),
  'LISTTOSTRING': (arguments: 1, call: (_, args) => '${toList(args[0])}'),
  'LISTGET': (
    arguments: 2,
    call: (_, args) {
      final list = toList(args[0]);
      return list.items[_index(list, toWhole(args[1]))];
    },
  ),
  'LISTFROM': (
    arguments: 2,
    call: (state, args) {
      state.variable(toText(args[0])).value = ScriptList([args[1]]);
      return '';
    },
  ),
  'LISTEQUALS': (
    arguments: 2,
    call: (_, args) => sameItems(toList(args[0]), toList(args[1])) ? 1 : 0,
  ),
  // Das Ende zählt nicht mehr dazu.
  'LISTSUBLIST': (
    arguments: 4,
    call: (state, args) {
      final name = toText(args[0]), items = toList(args[1]).items;
      final start = toInteger(args[2]), end = toInteger(args[3]);
      if (start < 0 || end > items.length || start > end) {
        throw ScriptError.range;
      }
      state.variable(name).value = ScriptList(items.sublist(start, end));
      return '';
    },
  ),

  // Dateien
  'WRITETOFILE': (
    arguments: 1,
    call: (state, args) {
      _writeToFile(state, args[0], 0);
      state.fileWritten = true;
      return '';
    },
  ),
  // Mit 0 ein Text bis zum Wert 0, mit 1 ein einzelner Wert.
  'READFROMFILE': (
    arguments: 2,
    call: (state, args) {
      final mode = toInteger(args[0]), index = toInteger(args[1]);
      var i = index < 0 ? state.filePosition : index;
      if (i >= state.fileEnd) throw ScriptError.endOfFile;
      switch (mode) {
        case 0:
          final text = StringBuffer();
          while (i < state.fileEnd && state.file[i] != 0) {
            text.writeCharCode(state.file[i++]);
          }
          state.filePosition = i + 1;
          return limited('$text');
        case 1:
          state.filePosition = i + 1;
          return state.file[i];
        default:
          throw ScriptError.argument;
      }
    },
  ),
  'EOF': (
    arguments: 0,
    call: (state, _) => state.filePosition < state.fileEnd ? 0 : 1,
  ),
  // 0: Zahlen, 2: Text, sonst hexadezimal.
  'DUMPFILE': (
    arguments: 1,
    call: (state, args) {
      final mode = toInteger(args[0]);
      if (state.file.length > maxScriptSize ~/ 4) throw ScriptError.tooLarge;
      return [
        for (final value in state.file)
          switch (mode) {
            0 => '$value'.padLeft(3),
            2 => value == 0 ? ' ' : String.fromCharCode(value),
            _ => value.toRadixString(16).toUpperCase(),
          },
      ].join(mode == 2 ? '' : ' ');
    },
  ),
};

int _index(ScriptList list, Object value) {
  final index = toInteger(value);
  return index < 0 || index >= list.items.length
      ? throw ScriptError.range
      : index;
}

void _writeToFile(ScriptState state, Object value, int depth) {
  if (depth > 100) throw ScriptError.tooLarge;
  if (value is ScriptList) {
    for (final item in value.items) {
      _writeToFile(state, item, depth + 1);
    }
    return;
  }
  state.file
    ..addAll('$value'.codeUnits)
    ..add(0);
  if (state.file.length > maxScriptSize) throw ScriptError.tooLarge;
}
