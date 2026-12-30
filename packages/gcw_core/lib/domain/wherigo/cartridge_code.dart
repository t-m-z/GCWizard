/// Findet im Lua-Code einer Cartridge Zonen, Gegenstände, Fragen, Meldungen
/// und alles Übrige.
///
/// Ausgewertet wird der Syntaxbaum. Die Baukästen Urwigo, Earwigo, Wherigo Kit,
/// Groundspeak Builder und CacheSleuth schreiben ihren Code verschieden, legen
/// aber alle dieselben Objekte der Wherigo-Bibliothek an.
library;

import '../lua/lua_parser.dart';
import '../lua/lua_syntax.dart';
import 'cartridge.dart';
import 'lua_values.dart';

/// Welche Liste zu welcher Klasse der Wherigo-Bibliothek gehört.
const _classes = {
  'Wherigo.Zone': CartridgeSection.zones,
  'Wherigo.ZCharacter': CartridgeSection.characters,
  'Wherigo.ZItem': CartridgeSection.items,
  'Wherigo.ZTask': CartridgeSection.tasks,
  'Wherigo.ZInput': CartridgeSection.inputs,
  'Wherigo.ZTimer': CartridgeSection.timers,
  'Wherigo.ZMedia': CartridgeSection.media,
};

/// Angaben für alle; der Rest steht bei den technischen Angaben.
const _rows = {
  'Description': 'description',
  'AltText': 'alt_text',
  'Text': 'text',
  'InputType': 'input_type',
  'Choices': 'choices',
  'Type': 'type',
  'Gender': 'gender',
  'Duration': 'duration',
  'Container': 'container',
};

const _details = {
  'Id': 'id',
  'Visible': 'visible',
  'Active': 'active',
  'Media': 'medium',
  'Icon': 'icon',
  'ShowObjects': 'show_objects',
  'DistanceRange': 'distance_range',
  'ProximityRange': 'proximity_range',
  'OutOfRangeName': 'out_of_range',
  'InRangeName': 'in_range',
  'Locked': 'locked',
  'Opened': 'opened',
  'Complete': 'complete',
  'CorrectState': 'correct_state',
  'InputVariableId': 'variable',
};

const _cartridgeRows = {
  'CountryId': 'country',
  'StateId': 'state',
  'CreateDate': 'lua_created',
  'PublishDate': 'published',
  'UpdateDate': 'updated',
  'LastPlayedDate': 'last_played',
  'TargetDevice': 'target_device',
  'TargetDeviceVersion': 'target_version',
  'UseLogging': 'logging',
  'BuilderVersion': 'builder_version',
};

/// Damit füllen die Baukästen ein Datum, das es nicht gibt.
final _noDate = RegExp('^1/1/(?:0001|1970) ');

/// Aufrufe, die eine Meldung zeigen.
const _dialogs = {
  'Wherigo.MessageBox',
  'Wherigo.Dialog',
  '_Urwigo.MessageBox',
  '_Urwigo.Dialog',
  '_Urwigo.OldDialog',
};

/// Was der Code über die Cartridge verrät.
final class CartridgeCode {
  CartridgeCode._({
    required this.name,
    required this.guid,
    required this.builder,
    required this.details,
    required this.sections,
    required this.readable,
    required this.isComplete,
  });

  final String name;
  final String guid;

  /// Name des Baukastens, leer, wenn er sich nicht erkennen lässt.
  final String builder;
  final List<CartridgeRow> details;
  final Map<CartridgeSection, List<CartridgeEntry>> sections;

  /// Der Code mit lesbaren Texten.
  final String readable;

  /// `false`, wenn im Code gar keine Cartridge angelegt wird.
  final bool isComplete;

  /// Wirft eine [FormatException], wenn [source] kein gültiges Lua ist.
  factory CartridgeCode.read(String source) {
    final program = parseLua(source);
    return _Analysis(source, program).result();
  }
}

/// Ein Objekt der Wherigo-Bibliothek mit den zuletzt gesetzten Werten.
final class _Object {
  _Object(this.lua, this.section);

  final String lua;
  final CartridgeSection section;
  final Map<String, LuaExpression> fields = {};

  /// Beschriftungen der Befehle, die man an dem Objekt auslösen kann.
  final List<String> commands = [];
}

/// Ein Zweig einer Bedingung, die nach der Antwort fragt.
final class _Test {
  _Test({this.texts = const [], this.hashes = const []});

  final List<String> texts;
  final List<int> hashes;
}

final class _Analysis {
  _Analysis(this.source, this.program) : values = LuaValues(program);

  final String source;
  final List<LuaStatement> program;
  final LuaValues values;

  /// Alle Objekte in der Reihenfolge des Codes; manche Baukästen vergeben einen
  /// Namen doppelt.
  final List<_Object> created = [];

  /// Die Objekte nach ihrem Namen, bei doppelten das letzte.
  final Map<String, _Object> objects = {};
  final Map<String, LuaExpression> cartridge = {};
  final Map<String, LuaFunction> functions = {};

  /// Alle festen Werte, die eine Variable irgendwo bekommt.
  final Map<String, Set<String>> assigned = {};
  String cartridgeName = '';

  CartridgeCode result() {
    var start = 0;
    for (final (i, statement) in program.indexed) {
      if (statement case LuaAssignment(:final targets, :final values)) {
        for (final (j, target) in targets.indexed) {
          if (j >= values.length) break;
          final path = luaPath(target);
          if (path == null) continue;
          if (_className(values[j]) == 'Wherigo.ZCartridge') {
            cartridgeName = path;
            start = i;
          }
          _assign(path, values[j]);
        }
      }
    }
    for (final statement in program) {
      for (final node in luaDescendants(statement)) {
        if (node case LuaAssignment(
          targets: [final target],
          values: [final value],
        )) {
          final path = luaPath(target);
          final text = value is LuaFunction ? null : values.constant(value);
          if (path != null && text != null) {
            assigned.putIfAbsent(path, () => {}).add(gameText(text));
          }
        }
      }
    }
    if (cartridge['ZVariables'] case LuaTable(:final fields)) {
      for (final (:key, :value) in fields) {
        if ((key, values.constant(value)) case (
          LuaString(source: final name),
          final text?,
        )) {
          assigned.putIfAbsent(name, () => {}).add(gameText(text));
        }
      }
    }
    final messages = <CartridgeEntry>[];
    // Davor steht die Bibliothek des Baukastens.
    for (final statement in program.skip(start)) {
      messages.addAll(_messages(statement));
    }
    return CartridgeCode._(
      name: values.text(cartridge['Name']),
      guid: values.text(cartridge['Id']),
      builder: _builder(),
      details: [
        for (final MapEntry(:key, value: name) in _cartridgeRows.entries)
          if (values.text(cartridge[key]) case final text
              when text.isNotEmpty && !_noDate.hasMatch(text))
            (name: name, value: key.endsWith('Date') ? _date(text) : text),
      ],
      sections: {
        for (final section in _classes.values)
          section: [
            for (final object in created)
              if (object.section == section) _entry(object),
          ],
        CartridgeSection.messages: messages,
        CartridgeSection.variables: _variables(),
        CartridgeSection.obfuscation: [
          for (final MapEntry(:key, :value) in values.tables.entries)
            CartridgeEntry(lua: key, rows: [(name: 'table', value: value)]),
        ],
      },
      readable: values.readable(source, program),
      isComplete: cartridgeName.isNotEmpty,
    );
  }

  String _builder() {
    for (final (mark, name) in const [
      ('_Urwigo', 'Urwigo'),
      ('WWB_', 'Earwigo Webbuilder'),
      ('gsub_wig', 'Wherigo Kit'),
      ('CacheSleuth', 'CacheSleuth Wherigo Builder'),
      ('buildervar', 'Groundspeak Wherigo Builder'),
    ]) {
      if (source.contains(mark)) return name;
    }
    return '';
  }

  /// `Wherigo.ZItem` zu `Wherigo.ZItem(…)`.
  String? _className(LuaExpression value) => switch (value) {
    LuaCall(:final function, method: null) => luaPath(function),
    _ => null,
  };

  void _assign(String path, LuaExpression value) {
    if (value is LuaFunction) functions[path] = value;
    if (_classes[_className(value)] case final section?) {
      final object = objects[path] = _Object(path, section);
      created.add(object);
      if (value case LuaCall(arguments: [final LuaTable table, ...])) {
        if (table['Container'] case final container?) {
          object.fields['Container'] = container;
        }
      }
      return;
    }
    final dot = path.indexOf('.');
    if (dot < 0) return;
    final owner = path.substring(0, dot);
    final field = path.substring(dot + 1);
    if (owner == cartridgeName) cartridge[field] = value;
    final object = objects[owner];
    if (object == null) return;
    object.fields[field] = value;
    if (field == 'Commands' && value is LuaTable) {
      for (final (key: _, value: command) in value.fields) {
        _command(object, command);
      }
    } else if (field.startsWith('Commands.')) {
      _command(object, value);
    }
  }

  void _command(_Object object, LuaExpression value) {
    if (_className(value) != 'Wherigo.ZCommand') return;
    if (value case LuaCall(arguments: [final LuaTable table, ...])) {
      object.commands.add(values.text(table['Text']));
    }
  }

  CartridgeEntry _entry(_Object object) {
    final fields = object.fields;
    List<CartridgeRow> rows(Map<String, String> names) => [
      for (final MapEntry(:key, value: name) in names.entries)
        if (_value(key, fields[key]) case final text when text.isNotEmpty)
          (name: name, value: text),
    ];
    final location = _point(fields['ObjectLocation']);
    final points = [
      if (fields['Points'] case LuaTable(:final list))
        for (final point in list) ?_point(point),
    ];
    return CartridgeEntry(
      lua: object.lua,
      name: values.text(fields['Name']),
      rows: [
        ...rows(_rows),
        if (object.commands.isNotEmpty)
          (name: 'commands', value: object.commands.join('\n')),
      ],
      details: [
        ...rows(_details),
        // Ein Ort, der erst im Spiel ausgerechnet wird.
        if (location == null)
          if (values.text(fields['ObjectLocation']) case final text
              when text.isNotEmpty && !text.endsWith('INVALID_ZONEPOINT'))
            (name: 'location', value: text),
        if (object.section == CartridgeSection.media)
          if (_resource(fields['Resources']) case final file
              when file.isNotEmpty)
            (name: 'file_name', value: file),
      ],
      points: points,
      center: location ?? _point(fields['OriginalPoint']) ?? _middle(points),
      media: [
        for (final key in ['Media', 'Icon'])
          if (fields[key] case final LuaExpression value)
            if (luaPath(value) case final name? when objects.containsKey(name))
              name,
      ],
      answers: object.section == CartridgeSection.inputs
          ? _answers(object)
          : const [],
    );
  }

  String _value(String key, LuaExpression? value) => switch (value) {
    null => '',
    LuaTable(:final list) when key == 'Choices' =>
      list.map(values.text).join('\n'),
    LuaCall(:final function, arguments: [final length, final unit])
        when const {
          'Distance',
          'Wherigo.Distance',
        }.contains(luaPath(function)) =>
      '${values.text(length)} ${values.text(unit)}',
    _ => values.text(value),
  };

  String _resource(LuaExpression? value) => [
    if (value case LuaTable(:final list))
      for (final resource in list)
        if (resource is LuaTable) values.text(resource['Filename']),
  ].join('\n');

  CartridgePoint? _point(LuaExpression? value) {
    if (value
        case LuaCall(
          :final function,
          arguments: [final first, final second, ...],
        )
        when const {
          'ZonePoint',
          'Wherigo.ZonePoint',
        }.contains(luaPath(function))) {
      final latitude = double.tryParse(values.constant(first) ?? '');
      final longitude = double.tryParse(values.constant(second) ?? '');
      if (latitude != null &&
          longitude != null &&
          latitude.abs() <= 90 &&
          longitude.abs() <= 180) {
        return (latitude: latitude, longitude: longitude);
      }
    }
    return null;
  }

  static CartridgePoint? _middle(List<CartridgePoint> points) => points.isEmpty
      ? null
      : (
          latitude:
              points.fold(0.0, (sum, p) => sum + p.latitude) / points.length,
          longitude:
              points.fold(0.0, (sum, p) => sum + p.longitude) / points.length,
        );

  /// `6/21/2010 06:31:24 PM` als `2010-06-21 18:31:24`; anderes bleibt.
  String _date(String text) {
    final match = RegExp(
      r'^(\d+)/(\d+)/(\d{4}) (\d+):(\d+):(\d+)(?: ([AP])M)?$',
    ).firstMatch(text.trim());
    if (match == null) return text;
    var hour = int.parse(match[4]!);
    if (match[7] != null) hour = hour % 12 + (match[7] == 'P' ? 12 : 0);
    String two(Object? value) => '$value'.padLeft(2, '0');
    return '${match[3]}-${two(match[1])}-${two(match[2])} '
        '${two(hour)}:${two(match[5])}:${two(match[6])}';
  }

  List<CartridgeEntry> _variables() {
    final described = {
      for (final (:name, fields: _) in _builderVariables()) name,
    };
    return [
      if (cartridge['ZVariables'] case LuaTable(:final fields))
        for (final (:key, :value) in fields)
          if (key case LuaString(source: final name)
              when !described.contains(name))
            CartridgeEntry(
              lua: name,
              rows: [(name: 'value', value: values.text(value))],
            ),
      // Der Groundspeak Builder beschreibt seine Variablen eigens.
      for (final (:name, :fields) in _builderVariables())
        CartridgeEntry(
          lua: name,
          rows: [
            for (final (field, label) in const [
              ('Data', 'value'),
              ('Type', 'type'),
              ('Description', 'description'),
            ])
              if (values.text(fields[field]) case final text
                  when text.isNotEmpty || field == 'Data')
                (name: label, value: text),
          ],
          details: [
            if (values.text(fields['Id']) case final id when id.isNotEmpty)
              (name: 'id', value: id),
          ],
        ),
    ];
  }

  Iterable<({String name, Map<String, LuaExpression> fields})>
  _builderVariables() {
    final variables = <String, Map<String, LuaExpression>>{};
    for (final statement in program) {
      if (statement case LuaAssignment(
        targets: [final target],
        values: [final value],
      )) {
        if (luaPath(target)?.split('.') case ['buildervar', final name]) {
          variables.putIfAbsent(name, () => {});
        } else if (luaPath(target)?.split('.') case [
          'buildervar',
          final name,
          final field,
        ]) {
          variables.putIfAbsent(name, () => {})[field] = value;
        }
      }
    }
    return variables.entries.map((e) => (name: e.key, fields: e.value));
  }

  // --- Meldungen ------------------------------------------------------------

  Iterable<CartridgeEntry> _messages(LuaStatement statement) sync* {
    var origin = '';
    if (statement case LuaAssignment(
      targets: [final target],
      values: [LuaFunction()],
    )) {
      origin = luaPath(target) ?? '';
      if (origin.startsWith('_Urwigo.')) return;
    }
    for (final node in luaDescendants(statement)) {
      if (node is! LuaCall || !_dialogs.contains(luaPath(node.function))) {
        continue;
      }
      final steps = _dialog(node, 0);
      if (steps.isNotEmpty) yield CartridgeEntry(lua: origin, steps: steps);
    }
  }

  /// Texte, Bilder und Knöpfe einer Meldung, ohne das, was danach kommt.
  List<CartridgeStep> _dialog(LuaCall call, int depth) {
    final steps = <CartridgeStep>[];
    void page(LuaTable table) {
      void add(CartridgeStepKind kind, String text) {
        if (text.isNotEmpty) steps.add((kind: kind, text: text, depth: depth));
      }

      if (table['Text'] case final text?) {
        add(CartridgeStepKind.text, values.text(text).trim());
      }
      if (table['Media'] case final media?) {
        final name = values.text(media);
        if (name != 'nil') add(CartridgeStepKind.image, name);
      }
      if (table['Buttons'] case LuaTable(:final list)) {
        for (final button in list) {
          add(CartridgeStepKind.button, values.text(button));
        }
      }
    }

    for (final argument in call.arguments.whereType<LuaTable>()) {
      page(argument);
      argument.list.whereType<LuaTable>().forEach(page);
    }
    return steps;
  }

  // --- Fragen und Antworten -------------------------------------------------

  List<CartridgeAnswer> _answers(_Object input) {
    final function = functions['${input.lua}.OnGetInput'];
    if (function == null) return const [];
    // Bei `X:OnGetInput(input)` steht noch das Objekt davor.
    final parameter = function.parameters.lastOrNull;
    if (parameter == null) return const [];
    return _AnswerReader(this, {parameter}).read(function.body);
  }
}

final class _AnswerReader {
  _AnswerReader(this.analysis, this.inputs);

  final _Analysis analysis;

  /// Namen, unter denen die Antwort gerade bekannt ist.
  final Set<String> inputs;
  final List<CartridgeAnswer> answers = [];

  /// Namen für den Knopf, der eine Meldung geschlossen hat.
  final Set<String> _actions = {'action'};

  LuaValues get _values => analysis.values;

  List<CartridgeAnswer> read(List<LuaStatement> body) {
    final steps = _steps(body, 0, {});
    return [
      ...answers,
      if (steps.isNotEmpty)
        CartridgeAnswer(kind: CartridgeAnswerKind.always, steps: steps),
    ];
  }

  bool _mentionsInput(LuaExpression expression) =>
      luaDescendants(expression)
          .any((node) => node is LuaName && inputs.contains(node.name));

  /// Die Schritte in [body]. Fragt eine Bedingung nach der Antwort, wird aus
  /// jedem Zweig ein Eintrag in [answers]. [visited] sind die Funktionen, die
  /// schon verfolgt wurden.
  List<CartridgeStep> _steps(
    List<LuaStatement> body,
    int depth,
    Set<LuaFunction> visited,
  ) {
    final steps = <CartridgeStep>[];
    void follow(LuaExpression? callback) {
      final function = callback is LuaFunction
          ? callback
          : analysis.functions[callback == null ? null : luaPath(callback)];
      if (function != null && visited.add(function)) {
        if (function.parameters case [final action]) _actions.add(action);
        steps.addAll(_steps(function.body, depth, visited));
      }
    }

    for (final statement in body) {
      switch (statement) {
        case LuaAssignment(:final targets, :final values):
          final isAlias =
              values.length == 1 &&
              values.single is! LuaFunction &&
              _mentionsInput(values.single);
          for (final target in targets) {
            if (isAlias && target is LuaName) inputs.add(target.name);
          }
          final isPlain = targets.every((t) => t is LuaName) && isAlias;
          // `if input == nil then input = "" end` ändert nichts.
          final isReset = targets.every(
            (t) => t is LuaName && inputs.contains(t.name),
          );
          if (isPlain || isReset || statement.isLocal) continue;
          final line =
              '${targets.map(_values.code).join(', ')} = '
              '${values.map(_values.code).join(', ')}';
          steps.add((
            kind: CartridgeStepKind.command,
            text: line,
            depth: depth,
          ));
        case LuaCallStatement(:final call):
          final name = luaPath(call.function);
          if (_dialogs.contains(name)) {
            steps.addAll(analysis._dialog(call, depth));
            for (final argument in call.arguments) {
              if (argument is LuaTable) follow(argument['Callback']);
              if (argument is LuaFunction) follow(argument);
            }
            // `_Urwigo.Dialog(gepuffert, Seiten, danach)`
            if (call.arguments case [_, _, final LuaName callback]) {
              follow(callback);
            }
          } else if (name == '_Urwigo.RunDialogs') {
            call.arguments.forEach(follow);
          } else if (name == 'Wherigo.PlayAudio' && call.arguments.isNotEmpty) {
            steps.add((
              kind: CartridgeStepKind.sound,
              text: _values.text(call.arguments.first),
              depth: depth,
            ));
          } else {
            steps.add((
              kind: CartridgeStepKind.command,
              text: _values.code(call),
              depth: depth,
            ));
          }
        case LuaIf(:final clauses):
          steps.addAll(_branches(clauses, depth, visited));
        case LuaBlock(:final body):
          steps.addAll(_steps(body, depth, visited));
        case LuaExit():
      }
    }
    return steps;
  }

  List<CartridgeStep> _branches(
    List<({LuaExpression? condition, List<LuaStatement> body})> clauses,
    int depth,
    Set<LuaFunction> visited,
  ) {
    final steps = <CartridgeStep>[];
    var asksInput = false;
    for (final (:condition, :body) in clauses) {
      if (condition == null) {
        if (asksInput) {
          answers.insertAll(
            answers.length,
            _branch(CartridgeAnswerKind.otherwise, _Test(), body, visited),
          );
        } else if (_steps(body, depth + 1, visited) case final inner
            when inner.isNotEmpty) {
          steps
            ..add((
              kind: CartridgeStepKind.condition,
              text: 'else',
              depth: depth,
            ))
            ..addAll(inner);
        }
        continue;
      }
      if (_isNilCheck(condition) case final isNil?) {
        final inner = _steps(body, depth, visited);
        if (!isNil) {
          steps.addAll(inner);
        } else if (inner.isNotEmpty) {
          // Etwa ein Hinweis, wenn die Antwort keine Zahl ist.
          answers.add(
            CartridgeAnswer(
              kind: CartridgeAnswerKind.answer,
              texts: const ['nil'],
              steps: inner,
            ),
          );
        }
        continue;
      }
      if (_mentionsInput(condition)) {
        asksInput = true;
        answers.addAll(
          _branch(CartridgeAnswerKind.answer, _test(condition), body, visited),
        );
        continue;
      }
      final inner = _steps(body, depth + 1, visited);
      if (inner.isEmpty) continue;
      steps
        ..add((
          kind: CartridgeStepKind.condition,
          text: _values.code(condition),
          depth: depth,
        ))
        ..addAll(inner);
    }
    return steps;
  }

  /// Der Zweig selbst und danach die Fragen, die in ihm stecken.
  List<CartridgeAnswer> _branch(
    CartridgeAnswerKind kind,
    _Test test,
    List<LuaStatement> body,
    Set<LuaFunction> visited,
  ) {
    final before = answers.length;
    final steps = _steps(body, 0, {...visited});
    final nested = answers.sublist(before);
    answers.length = before;
    return [
      if (steps.isNotEmpty ||
          nested.isEmpty && (test.hashes.isNotEmpty || test.texts.any(_isText)))
        CartridgeAnswer(
          kind: kind,
          texts: test.texts,
          hashes: [
            for (final hash in test.hashes) (hash: hash, matches: const []),
          ],
          steps: steps,
        ),
      ...nested,
    ];
  }

  static bool _isText(String text) => text.isNotEmpty;

  /// `true` bei `input == nil`, `false` bei `input ~= nil` und beim Ergebnis
  /// einer Meldung (`action ~= nil`), sonst `null`.
  bool? _isNilCheck(LuaExpression condition) {
    if (condition
        case LuaBinary(
          :final operator,
          left: LuaName(:final name),
          right: LuaConstant(source: 'nil'),
        )
        when inputs.contains(name) || _actions.contains(name)) {
      return switch (operator) {
        '==' => true,
        '~=' => false,
        _ => null,
      };
    }
    return null;
  }

  _Test _test(LuaExpression condition) {
    _Test other() => _Test(texts: [_values.code(condition)]);
    switch (condition) {
      case LuaParentheses(:final inner):
        return _test(inner);
      case LuaBinary(
        operator: '==',
        :final left,
        right: LuaConstant(source: 'true'),
      ):
        return _test(left);
      case LuaBinary(operator: 'or', :final left, :final right):
        final (a, b) = (_test(left), _test(right));
        return _Test(
          texts: {...a.texts, ...b.texts}.toList(),
          hashes: {...a.hashes, ...b.hashes}.toList(),
        );
      case LuaBinary(operator: 'and', :final left, :final right):
        final (a, b) = (_test(left), _test(right));
        if (a.hashes.isNotEmpty || b.hashes.isNotEmpty) {
          return a.hashes.isNotEmpty ? a : b;
        }
        return _Test(
          texts: ['${a.texts.join(' | ')} & ${b.texts.join(' | ')}'],
        );
      case LuaBinary(:final operator, :final left, :final right)
          when const {'==', '~=', '<', '>', '<=', '>='}.contains(operator):
        final isLeft = _mentionsInput(left);
        final asked = isLeft ? left : right;
        final value = isLeft ? right : left;
        if (_hash(asked) && operator == '==') {
          final hash = int.tryParse(_values.constant(value) ?? '');
          if (hash != null) return _Test(hashes: [hash]);
        }
        if (!_isInput(asked) || _mentionsInput(value)) return other();
        final sign = switch (operator) {
          '==' => '',
          '~=' => '≠ ',
          '<=' => isLeft ? '≤ ' : '≥ ',
          '>=' => isLeft ? '≥ ' : '≤ ',
          '<' => isLeft ? '< ' : '> ',
          _ => isLeft ? '> ' : '< ',
        };
        return _Test(
          texts: [for (final text in _solutions(value)) '$sign$text'],
        );
      case LuaCall(:final function, arguments: [final left, final right])
          when luaPath(function) == 'Wherigo.NoCaseEquals':
        if (_isInput(left)) return _Test(texts: _solutions(right));
        if (_isInput(right)) return _Test(texts: _solutions(left));
        return other();
      default:
        return other();
    }
  }

  /// Der Klartext oder bei einer Variable alle Werte, die sie im Code bekommt.
  List<String> _solutions(LuaExpression value) {
    final path = luaPath(value);
    final known = analysis.assigned[path]?.where(_isText) ?? const [];
    if (known.isEmpty) return [_values.text(value)];
    return [for (final text in known) '$path = $text'];
  }

  /// Ob [expression] die Antwort selbst ist, höchstens umgewandelt.
  bool _isInput(LuaExpression expression) => switch (expression) {
    LuaName(:final name) => inputs.contains(name),
    LuaParentheses(:final inner) => _isInput(inner),
    LuaCall(:final function, arguments: [final argument]) =>
      const {
            'tonumber',
            'tostring',
            'string.lower',
            'string.upper',
            'Trim',
          }.contains(luaPath(function)) &&
          _isInput(argument),
    _ => false,
  };

  bool _hash(LuaExpression expression) => switch (expression) {
    LuaParentheses(:final inner) => _hash(inner),
    LuaCall(:final function, arguments: [final argument]) =>
      luaPath(function) == '_Urwigo.Hash' && _isInput(argument),
    _ => false,
  };
}
