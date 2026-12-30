/// Macht aus den Ausdrücken im Lua-Code einer Cartridge lesbare Texte.
library;

import '../lua/lua_syntax.dart';
import 'earwigo.dart';
import 'lua_strings.dart';
import 'urwigo.dart';

/// Alle Knoten unter [node], [node] zuerst.
Iterable<LuaNode> luaDescendants(LuaNode node) sync* {
  yield node;
  for (final child in node.children) {
    yield* luaDescendants(child);
  }
}

/// Name aus `a.b.c`, sonst `null`.
String? luaPath(LuaExpression expression) => switch (expression) {
  LuaName(:final name) => name,
  LuaIndex(:final target, key: LuaString(source: final key)) => switch (luaPath(
    target,
  )) {
    null => null,
    '_G' => key,
    final path => '$path.$key',
  },
  LuaParentheses(:final inner) => luaPath(inner),
  _ => null,
};

/// Texte im Spiel: Zeilenumbrüche und Sonderzeichen stehen als HTML da.
String gameText(String text) => text
    .replaceAll(RegExp(r'\r\n?'), '\n')
    .replaceAll(RegExp(r'<br\s*/?>\n?', caseSensitive: false), '\n')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&gt;', '>')
    .replaceAll('&lt;', '<')
    .replaceAll('&quot;', '"')
    .replaceAll('&amp;', '&');

/// Schreibt Umlaute im Quelltext als solche; ASCII bleibt, wie es ist.
String readableSource(String source) => source.replaceAllMapped(
  RegExp(r'(?:\\(?:1[3-9]|2[0-5])\d|\\12[89])+'),
  (match) => bytesToText(luaBytes(match[0]!)),
);

const _umlauts = {
  '~a': 'ä',
  '~o': 'ö',
  '~u': 'ü',
  '~A': 'Ä',
  '~O': 'Ö',
  '~U': 'Ü',
  '~s': 'ß',
};

/// Funktionen, die ihren ersten Wert für die Anzeige nur umschreiben.
const _wrappers = {
  'tostring',
  'WWB_multiplatform_string',
  'WWB_latin1_string',
  'WWB_localize',
  'string.gsub',
};

/// Liest Texte und kennt dazu die Funktionen, mit denen die Cartridge ihre
/// Texte verschleiert.
final class LuaValues {
  LuaValues(List<LuaStatement> program) : tables = _tables(program);

  /// Name der Funktion und Tabelle dazu (`dtable`), wie im Quelltext.
  final Map<String, String> tables;

  static Map<String, String> _tables(List<LuaStatement> program) {
    final tables = <String, String>{};
    for (final statement in program) {
      if (statement case LuaAssignment(
        targets: [final target],
        values: [LuaFunction(:final body)],
      )) {
        final name = luaPath(target);
        if (name == null) continue;
        // WWB und gsub_wig sind Earwigo mit seiner festen Palette.
        if (name == 'WWB_deobf' || name == 'gsub_wig') {
          tables[name] = earwigoPalette;
          continue;
        }
        for (final inner in body) {
          // Ohne Namen im übersetzten Code heißt `dtable` anders.
          if (inner
              case LuaAssignment(
                targets: [LuaName(name: final local)],
                values: [LuaString(:final source)],
              )
              when local == 'dtable' || _isTable(source)) {
            tables[name] = source;
          }
        }
      }
    }
    return tables;
  }

  /// Jedes Zeichen kommt in einer solchen Tabelle nur einmal vor.
  static bool _isTable(String source) {
    if (source.length < 64) return false;
    final bytes = luaBytes(source);
    return bytes.length >= 64 && bytes.toSet().length == bytes.length;
  }

  /// Klartext, wenn [expression] ein verschleierter Text ist.
  String? _deobfuscated(LuaExpression expression) {
    if (expression case LuaCall(
      :final function,
      method: null,
      arguments: [LuaString(:final source), ...],
    )) {
      final name = luaPath(function);
      if (tables[name] case final table?) {
        return name == 'WWB_deobf'
            ? deobfuscateEarwigo(source, EarwigoMethod.wwbDeobf)
            : deobfuscateUrwigo(source, table);
      }
    }
    return null;
  }

  /// Der feste Text zu [expression], `null`, wenn er sich erst im Spiel ergibt.
  String? constant(LuaExpression expression) {
    switch (expression) {
      case LuaString(:final source):
        return bytesToText(luaBytes(source));
      case LuaConstant(:final source):
        return source;
      case LuaUnary(operator: '-', operand: LuaConstant(:final source)):
        return '-$source';
      case LuaParentheses(:final inner):
        return constant(inner);
      case LuaBinary(operator: '..', :final left, :final right):
        final start = constant(left);
        final end = start == null ? null : constant(right);
        return end == null ? null : '$start$end';
      case LuaCall(:final function, method: null, :final arguments)
          when arguments.isNotEmpty:
        if (_deobfuscated(expression) case final text?) return text;
        final name = luaPath(function);
        if (_wrappers.contains(name)) {
          final text = constant(arguments.first);
          // Übersetzungen stehen hintereinander, getrennt durch `@@`.
          return name == 'WWB_localize' ? text?.replaceAll('@@', '\n') : text;
        }
        if (name == 'replace_uml') {
          return constant(arguments.first)?.replaceAllMapped(
            RegExp('~[aouAOUs]'),
            (match) => _umlauts[match[0]]!,
          );
        }
        if (name == 'string.char' || name == 'ucode_wig') {
          final codes = [
            for (final argument in arguments)
              int.tryParse(constant(argument) ?? ''),
          ];
          if (codes.every((code) => code != null && code >= 0 && code < 256)) {
            final bytes = codes.nonNulls.toList();
            return name == 'ucode_wig'
                ? String.fromCharCodes(bytes)
                : bytesToText(bytes);
          }
        }
        return null;
      default:
        return null;
    }
  }

  /// Text für die Anzeige. Was sich erst im Spiel ergibt, steht als Lua da.
  String text(LuaExpression? expression) {
    if (expression == null) return '';
    final parts = <String>[];
    void add(LuaExpression part) {
      final whole = constant(part);
      if (whole != null) {
        parts.add(whole);
      } else if (part case LuaParentheses(:final inner)) {
        add(inner);
      } else if (part case LuaBinary(
        operator: '..',
        :final left,
        :final right,
      )) {
        add(left);
        add(right);
      } else if (part
          case LuaCall(
            :final function,
            method: null,
            arguments: [final first, ...],
          )
          when _wrappers.contains(luaPath(function))) {
        add(first);
      } else if (_isCompletionCode(part)) {
        parts.add('Player.CompletionCode');
      } else {
        parts.add(code(part));
      }
    }

    add(expression);
    return gameText(parts.join());
  }

  /// `string.sub(Player.CompletionCode, 1, 15)`: So zeigen es alle Cartridges.
  bool _isCompletionCode(LuaExpression expression) => switch (expression) {
    LuaCall(:final function, arguments: [final first, ...]) =>
      luaPath(function) == 'string.sub' &&
          luaPath(first) == 'Player.CompletionCode',
    _ => false,
  };

  /// [node] als Lua in einer Zeile, Texte lesbar, Funktionen gekürzt.
  String code(LuaExpression node) {
    final deobfuscated = _deobfuscated(node);
    if (deobfuscated != null) return _quoted(deobfuscated);
    return switch (node) {
      LuaConstant(:final source) => source,
      LuaString(:final source) => _quoted(bytesToText(luaBytes(source))),
      LuaName(:final name) => name,
      LuaIndex(:final target, :final key) => _member(target, key),
      LuaCall(:final function, :final method, :final arguments) =>
        '${code(function)}${method == null ? '' : ':$method'}'
            '(${arguments.map(code).join(', ')})',
      LuaFunction(:final parameters) =>
        'function(${parameters.join(', ')}) … end',
      LuaBinary(:final operator, :final left, :final right) =>
        '${code(left)} $operator ${code(right)}',
      LuaUnary(operator: 'not', :final operand) => 'not ${code(operand)}',
      LuaUnary(:final operator, :final operand) => '$operator${code(operand)}',
      LuaParentheses(:final inner) => '(${code(inner)})',
      LuaTable(:final fields) =>
        '{${[for (final field in fields) _field(field)].join(', ')}}',
    };
  }

  String _quoted(String text) =>
      '"${text.replaceAll('"', r'\"').replaceAll('\n', r'\n')}"';

  String _member(LuaExpression target, LuaExpression key) {
    final name = constant(key);
    if (name == null || !RegExp(r'^[A-Za-z_]\w*$').hasMatch(name)) {
      return '${code(target)}[${code(key)}]';
    }
    return luaPath(target) == '_G' ? name : '${code(target)}.$name';
  }

  String _field(({LuaExpression? key, LuaExpression value}) field) {
    final value = code(field.value);
    return switch (field.key) {
      null => value,
      LuaString(:final source) => '$source = $value',
      final key => '[${code(key)}] = $value',
    };
  }

  /// Der Quelltext [source] zu [program] mit lesbaren Texten.
  String readable(String source, List<LuaStatement> program) {
    final result = StringBuffer();
    var end = 0;
    for (final statement in program) {
      for (final node in luaDescendants(statement)) {
        if (node is! LuaCall || node.start < end) continue;
        final text = _deobfuscated(node);
        if (text == null) continue;
        result
          ..write(readableSource(source.substring(end, node.start)))
          ..write(_quoted(text));
        end = node.end;
      }
    }
    result.write(readableSource(source.substring(end)));
    return result.toString();
  }
}
