/// Der Syntaxbaum eines Lua-Programms (5.1), wie ihn `parseLua` liefert.
library;

/// Ein Knoten im Baum. [start] und [end] sind Stellen im Quelltext.
sealed class LuaNode {
  LuaNode(this.start, this.end);

  final int start;
  final int end;

  /// Die Knoten direkt darunter, in der Reihenfolge des Quelltexts.
  Iterable<LuaNode> get children;
}

sealed class LuaExpression extends LuaNode {
  LuaExpression(super.start, super.end);
}

/// Eine Zahl, `nil`, `true`, `false` oder `...`.
final class LuaConstant extends LuaExpression {
  LuaConstant(super.start, super.end, this.source);

  final String source;

  @override
  Iterable<LuaNode> get children => const [];
}

/// Eine Zeichenkette. [source] ist der Inhalt mit den Schreibweisen von Lua,
/// also `\195\164` für „ä“; siehe `luaBytes` in `lua_strings.dart`.
final class LuaString extends LuaExpression {
  LuaString(super.start, super.end, this.source);

  final String source;

  @override
  Iterable<LuaNode> get children => const [];
}

final class LuaName extends LuaExpression {
  LuaName(super.start, super.end, this.name);

  final String name;

  @override
  Iterable<LuaNode> get children => const [];
}

/// `target[key]`. `target.name` steht als `target["name"]` im Baum.
final class LuaIndex extends LuaExpression {
  LuaIndex(super.start, super.end, this.target, this.key);

  final LuaExpression target;
  final LuaExpression key;

  @override
  Iterable<LuaNode> get children => [target, key];
}

/// `function(arguments)` oder, mit [method], `function:method(arguments)`.
final class LuaCall extends LuaExpression {
  LuaCall(super.start, super.end, this.function, this.method, this.arguments);

  final LuaExpression function;
  final String? method;
  final List<LuaExpression> arguments;

  @override
  Iterable<LuaNode> get children => [function, ...arguments];
}

final class LuaFunction extends LuaExpression {
  LuaFunction(super.start, super.end, this.parameters, this.body);

  final List<String> parameters;
  final List<LuaStatement> body;

  @override
  Iterable<LuaNode> get children => body;
}

final class LuaBinary extends LuaExpression {
  LuaBinary(this.operator, this.left, this.right)
    : super(left.start, right.end);

  final String operator;
  final LuaExpression left;
  final LuaExpression right;

  @override
  Iterable<LuaNode> get children => [left, right];
}

final class LuaUnary extends LuaExpression {
  LuaUnary(super.start, super.end, this.operator, this.operand);

  final String operator;
  final LuaExpression operand;

  @override
  Iterable<LuaNode> get children => [operand];
}

final class LuaParentheses extends LuaExpression {
  LuaParentheses(super.start, super.end, this.inner);

  final LuaExpression inner;

  @override
  Iterable<LuaNode> get children => [inner];
}

/// `{value, key = value, [key] = value}`; ohne Schlüssel ist `key` `null`.
final class LuaTable extends LuaExpression {
  LuaTable(super.start, super.end, this.fields);

  final List<({LuaExpression? key, LuaExpression value})> fields;

  /// Der Wert zum Schlüssel [name].
  LuaExpression? operator [](String name) => fields
      .where((f) => f.key is LuaString && (f.key! as LuaString).source == name)
      .firstOrNull
      ?.value;

  /// Die Werte ohne Schlüssel.
  Iterable<LuaExpression> get list =>
      fields.where((f) => f.key == null).map((f) => f.value);

  @override
  Iterable<LuaNode> get children => [
    for (final field in fields) ...[?field.key, field.value],
  ];
}

sealed class LuaStatement extends LuaNode {
  LuaStatement(super.start, super.end);
}

/// `targets = values`, auch mit `local` und ohne Werte. Aus
/// `function a.b:c()` wird die Zuweisung einer [LuaFunction] mit `self` als
/// erstem Parameter an `a.b.c`.
final class LuaAssignment extends LuaStatement {
  LuaAssignment(
    super.start,
    super.end,
    this.targets,
    this.values, {
    this.isLocal = false,
  });

  final List<LuaExpression> targets;
  final List<LuaExpression> values;
  final bool isLocal;

  @override
  Iterable<LuaNode> get children => [...targets, ...values];
}

final class LuaCallStatement extends LuaStatement {
  LuaCallStatement(this.call) : super(call.start, call.end);

  final LuaCall call;

  @override
  Iterable<LuaNode> get children => [call];
}

/// Alle Zweige; bei `else` ist die Bedingung `null`.
final class LuaIf extends LuaStatement {
  LuaIf(super.start, super.end, this.clauses);

  final List<({LuaExpression? condition, List<LuaStatement> body})> clauses;

  @override
  Iterable<LuaNode> get children => [
    for (final clause in clauses) ...[?clause.condition, ...clause.body],
  ];
}

/// Schleifen und `do … end`. [head] sind die Ausdrücke in Kopf oder Fuß.
final class LuaBlock extends LuaStatement {
  LuaBlock(super.start, super.end, this.keyword, this.head, this.body);

  /// `do`, `while`, `repeat` oder `for`.
  final String keyword;
  final List<LuaExpression> head;
  final List<LuaStatement> body;

  @override
  Iterable<LuaNode> get children => [...head, ...body];
}

/// `return` mit Werten oder `break`.
final class LuaExit extends LuaStatement {
  LuaExit(super.start, super.end, this.values);

  final List<LuaExpression> values;

  @override
  Iterable<LuaNode> get children => values;
}
