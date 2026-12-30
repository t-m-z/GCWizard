part of 'decompile.dart';

class _BinaryExpression extends _Expression {
  final String op;
  final _Expression left;
  final _Expression right;
  final int associativity;

  _BinaryExpression(
    this.op,
    this.left,
    this.right,
    int precedence,
    this.associativity,
  ) : super(precedence);

  @override
  bool get isUngrouped => !beginsWithParen;

  @override
  int get constantIndex {
    final l = left.constantIndex;
    final r = right.constantIndex;
    return l > r ? l : r;
  }

  @override
  bool get beginsWithParen => _leftGroup() || left.beginsWithParen;

  @override
  void print(_Decompiler d, _Output out) {
    final leftGroup = _leftGroup();
    final rightGroup = _rightGroup();
    if (leftGroup) out.print('(');
    left.print(d, out);
    if (leftGroup) out.print(')');
    out.print(' ');
    out.print(op);
    out.print(' ');
    if (rightGroup) out.print('(');
    right.print(d, out);
    if (rightGroup) out.print(')');
  }

  bool _leftGroup() =>
      precedence > left.precedence ||
      (precedence == left.precedence &&
          associativity == _Expression.associativityRight);

  bool _rightGroup() =>
      precedence > right.precedence ||
      (precedence == right.precedence &&
          associativity == _Expression.associativityLeft);
}

class _ClosureExpression extends _Expression {
  final _LFunction function;
  final int upvalueLine;
  final List<_Declaration> declList;

  _ClosureExpression(this.function, this.declList, this.upvalueLine)
    : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => -1;

  @override
  bool get isClosure => true;

  @override
  bool get isUngrouped => true;

  @override
  bool isUpvalueOf(int register) {
    for (final upvalue in function.upvalues) {
      if (upvalue.instack && upvalue.idx == register) {
        return true;
      }
    }
    return false;
  }

  @override
  int closureUpvalueLine() => upvalueLine;

  @override
  void print(_Decompiler outer, _Output out) {
    final d = _Decompiler(function, outer.declList, upvalueLine);
    out.print('function');
    _printMain(out, d, true);
  }

  @override
  void printClosure(_Decompiler d, _Output out, _Target name) {
    final decompiler = _Decompiler(function, d.declList, upvalueLine);
    out.print('function ');
    if (function.numParams >= 1 &&
        decompiler.declList[0].name == 'self' &&
        name is _TableTarget) {
      name.printMethod(d, out);
      _printMain(out, decompiler, false);
    } else {
      name.print(d, out);
      _printMain(out, decompiler, true);
    }
  }

  void _printMain(_Output out, _Decompiler d, bool includeFirst) {
    out.print('(');
    final start = includeFirst ? 0 : 1;
    if (function.numParams > start) {
      _VariableTarget(d.declList[start]).print(d, out);
      for (var i = start + 1; i < function.numParams; i++) {
        out.print(', ');
        _VariableTarget(d.declList[i]).print(d, out);
      }
    }
    if ((function.vararg & 1) == 1) {
      if (function.numParams > start) {
        out.print(', ...');
      } else {
        out.print('...');
      }
    }
    out.print(')');
    out.println();
    out.indent();
    d.decompile();
    d.print(out);
    out.dedent();
    out.print('end');
  }
}

class _ConstantExpression extends _Expression {
  final _Constant constant;
  final int index;

  _ConstantExpression(this.constant, this.index)
    : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => index;

  @override
  void print(_Decompiler d, _Output out) {
    constant.print(d, out, false);
  }

  @override
  void printBraced(_Decompiler d, _Output out) {
    constant.print(d, out, true);
  }

  @override
  bool get isConstant => true;

  @override
  bool get isUngrouped => true;

  @override
  bool get isNil => constant.isNil;

  @override
  bool get isBoolean => constant.isBoolean;

  @override
  bool get isInteger => constant.isInteger;

  @override
  int asInteger() => constant.asInteger();

  @override
  bool get isString => constant.isString;

  @override
  bool get isIdentifier => constant.isIdentifier;

  @override
  String asName() => constant.asName();

  @override
  bool get isBrief => !constant.isString || constant.asName().length <= 10;
}

abstract class _Expression {
  static const int precedenceOr = 1;
  static const int precedenceAnd = 2;
  static const int precedenceCompare = 3;
  static const int precedenceBor = 4;
  static const int precedenceBxor = 5;
  static const int precedenceBand = 6;
  static const int precedenceShift = 7;
  static const int precedenceConcat = 8;
  static const int precedenceAdd = 9;
  static const int precedenceMul = 10;
  static const int precedenceUnary = 11;
  static const int precedencePow = 12;
  static const int precedenceAtomic = 13;

  static const int associativityNone = 0;
  static const int associativityLeft = 1;
  static const int associativityRight = 2;

  static final _Expression nil = _ConstantExpression(_Constant(_LNil.nil), -1);

  static _BinaryExpression makeCONCAT(_Expression left, _Expression right) =>
      _BinaryExpression(
        '..',
        left,
        right,
        precedenceConcat,
        associativityRight,
      );

  static _BinaryExpression makeADD(_Expression left, _Expression right) =>
      _BinaryExpression('+', left, right, precedenceAdd, associativityLeft);

  static _BinaryExpression makeSUB(_Expression left, _Expression right) =>
      _BinaryExpression('-', left, right, precedenceAdd, associativityLeft);

  static _BinaryExpression makeMUL(_Expression left, _Expression right) =>
      _BinaryExpression('*', left, right, precedenceMul, associativityLeft);

  static _BinaryExpression makeDIV(_Expression left, _Expression right) =>
      _BinaryExpression('/', left, right, precedenceMul, associativityLeft);

  static _BinaryExpression makeMOD(_Expression left, _Expression right) =>
      _BinaryExpression('%', left, right, precedenceMul, associativityLeft);

  static _UnaryExpression makeUNM(_Expression expression) =>
      _UnaryExpression('-', expression, precedenceUnary);

  static _UnaryExpression makeNOT(_Expression expression) =>
      _UnaryExpression('not ', expression, precedenceUnary);

  static _UnaryExpression makeLEN(_Expression expression) =>
      _UnaryExpression('#', expression, precedenceUnary);

  static _BinaryExpression makePOW(_Expression left, _Expression right) =>
      _BinaryExpression('^', left, right, precedencePow, associativityRight);

  static _BinaryExpression makeIDIV(_Expression left, _Expression right) =>
      _BinaryExpression('//', left, right, precedenceMul, associativityLeft);

  static _BinaryExpression makeBAND(_Expression left, _Expression right) =>
      _BinaryExpression('&', left, right, precedenceBand, associativityLeft);

  static _BinaryExpression makeBOR(_Expression left, _Expression right) =>
      _BinaryExpression('|', left, right, precedenceBor, associativityLeft);

  static _BinaryExpression makeBXOR(_Expression left, _Expression right) =>
      _BinaryExpression('~', left, right, precedenceBxor, associativityLeft);

  static _BinaryExpression makeSHL(_Expression left, _Expression right) =>
      _BinaryExpression('<<', left, right, precedenceShift, associativityLeft);

  static _BinaryExpression makeSHR(_Expression left, _Expression right) =>
      _BinaryExpression('>>', left, right, precedenceShift, associativityLeft);

  static _UnaryExpression makeBNOT(_Expression expression) =>
      _UnaryExpression('~', expression, precedenceUnary);

  /// Prints a sequence of expressions with commas, optionally handling
  /// multiple-value adjustment and line breaks.
  static void printSequence(
    _Decompiler d,
    _Output out,
    List<_Expression> exprs,
    bool linebreak,
    bool multiple,
  ) {
    final n = exprs.length;
    var i = 1;
    for (final expr in exprs) {
      var last = i == n;
      if (expr.isMultiple) {
        last = true;
      }
      if (last) {
        if (multiple) {
          expr.printMultiple(d, out);
        } else {
          expr.print(d, out);
        }
        break;
      } else {
        expr.print(d, out);
        out.print(',');
        if (linebreak) {
          out.println();
        } else {
          out.print(' ');
        }
      }
      i++;
    }
  }

  final int precedence;

  _Expression(this.precedence);

  void print(_Decompiler d, _Output out);

  /// Prints the expression in a context where it is surrounded by braces.
  void printBraced(_Decompiler d, _Output out) {
    print(d, out);
  }

  /// Prints the expression in a context that accepts multiple values.
  void printMultiple(_Decompiler d, _Output out) {
    print(d, out);
  }

  /// The index of the last-declared constant in this expression, or -1.
  int get constantIndex;

  bool get beginsWithParen => false;

  bool get isNil => false;

  bool get isClosure => false;

  bool get isConstant => false;

  /// An ungrouped expression needs parentheses before it can be
  /// dereferenced (e.g. `(a+b).c`).
  bool get isUngrouped => false;

  // Only supported for closures.
  bool isUpvalueOf(int register) {
    throw StateError('isUpvalueOf is only supported for closures');
  }

  bool get isBoolean => false;

  bool get isInteger => false;

  int asInteger() {
    throw StateError('Expression is not an integer');
  }

  bool get isString => false;

  bool get isIdentifier => false;

  /// Whether this can be part of a function name: `{Name . } Name`.
  bool get isDotChain => false;

  int closureUpvalueLine() {
    throw StateError('closureUpvalueLine is only supported for closures');
  }

  void printClosure(_Decompiler d, _Output out, _Target name) {
    throw StateError('printClosure is only supported for closures');
  }

  String asName() {
    throw StateError('asName is not supported');
  }

  bool get isTableLiteral => false;

  bool get isNewEntryAllowed {
    throw StateError('isNewEntryAllowed is only supported for tables');
  }

  void addEntry(_TableLiteralEntry entry) {
    throw StateError('addEntry is only supported for tables');
  }

  /// Whether the expression has more than one return stored into registers.
  bool get isMultiple => false;

  bool get isMemberAccess => false;

  _Expression get table {
    throw StateError('table is only supported for member access');
  }

  String get field {
    throw StateError('field is only supported for member access');
  }

  bool get isBrief => false;

  bool isEnvironmentTable(_Decompiler d) => false;
}

class _FunctionCall extends _Expression {
  final _Expression function;
  final List<_Expression> arguments;
  final bool multiple;

  _FunctionCall(this.function, this.arguments, this.multiple)
    : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex {
    var index = function.constantIndex;
    for (final argument in arguments) {
      final a = argument.constantIndex;
      if (a > index) index = a;
    }
    return index;
  }

  @override
  bool get isMultiple => multiple;

  @override
  void printMultiple(_Decompiler d, _Output out) {
    if (!multiple) out.print('(');
    print(d, out);
    if (!multiple) out.print(')');
  }

  bool get _isMethodCall =>
      function.isMemberAccess &&
      arguments.isNotEmpty &&
      identical(function.table, arguments[0]);

  @override
  bool get beginsWithParen {
    if (_isMethodCall) {
      final obj = function.table;
      return obj.isUngrouped || obj.beginsWithParen;
    } else {
      return function.isUngrouped || function.beginsWithParen;
    }
  }

  @override
  void print(_Decompiler d, _Output out) {
    final args = <_Expression>[];
    if (_isMethodCall) {
      final obj = function.table;
      if (obj.isUngrouped) {
        out.print('(');
        obj.print(d, out);
        out.print(')');
      } else {
        obj.print(d, out);
      }
      out.print(':');
      out.print(function.field);
      for (var i = 1; i < arguments.length; i++) {
        args.add(arguments[i]);
      }
    } else {
      if (function.isUngrouped) {
        out.print('(');
        function.print(d, out);
        out.print(')');
      } else {
        function.print(d, out);
      }
      args.addAll(arguments);
    }
    out.print('(');
    _Expression.printSequence(d, out, args, false, true);
    out.print(')');
  }
}

class _GlobalExpression extends _Expression {
  final String name;
  final int index;

  _GlobalExpression(this.name, this.index)
    : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => index;

  @override
  bool get isDotChain => true;

  @override
  void print(_Decompiler d, _Output out) {
    out.print(name);
  }

  @override
  bool get isBrief => true;
}

class _LocalVariable extends _Expression {
  final _Declaration decl;

  _LocalVariable(this.decl) : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => -1;

  @override
  bool get isDotChain => true;

  @override
  void print(_Decompiler d, _Output out) {
    out.print(decl.name);
  }

  @override
  bool get isBrief => true;
}

class _TableLiteralEntry implements Comparable<_TableLiteralEntry> {
  final _Expression key;
  final _Expression value;
  final bool isList;
  final int timestamp;

  _TableLiteralEntry(this.key, this.value, this.isList, this.timestamp);

  @override
  int compareTo(_TableLiteralEntry e) => timestamp.compareTo(e.timestamp);
}

class _TableLiteral extends _Expression {
  final List<_TableLiteralEntry> _entries = [];

  bool _isObject = true;
  bool _isList = true;
  int _listLength = 1;
  final int _capacity;

  _TableLiteral(int arraySize, int hashSize)
    : _capacity = arraySize + hashSize,
      super(_Expression.precedenceAtomic);

  @override
  int get constantIndex {
    var index = -1;
    for (final entry in _entries) {
      final k = entry.key.constantIndex;
      final v = entry.value.constantIndex;
      if (k > index) index = k;
      if (v > index) index = v;
    }
    return index;
  }

  // Sorts entries by timestamp, preserving relative order between entries
  // that share a timestamp. Multiple registers written by a single "open"
  // call (CALL with C == 0) all get the same updated-at line, so ties are
  // common; List.sort is not guaranteed stable (unlike Java's
  // Collections.sort, which unluac relies on), so a plain _entries.sort()
  // can reorder tied entries arbitrarily and corrupt list-literal indices.
  void _stableSortEntries() {
    final decorated = List<(int, _TableLiteralEntry)>.generate(
      _entries.length,
      (i) {
        return (i, _entries[i]);
      },
    );
    decorated.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.compareTo(b.$1);
    });
    for (var i = 0; i < decorated.length; i++) {
      _entries[i] = decorated[i].$2;
    }
  }

  @override
  void print(_Decompiler d, _Output out) {
    _stableSortEntries();
    _listLength = 1;
    if (_entries.isEmpty) {
      out.print('{}');
    } else {
      var lineBreak =
          (_isList && _entries.length > 5) ||
          (_isObject && _entries.length > 2) ||
          !_isObject;
      if (!lineBreak) {
        for (final entry in _entries) {
          if (!entry.value.isBrief) {
            lineBreak = true;
            break;
          }
        }
      }
      out.print('{');
      if (lineBreak) {
        out.println();
        out.indent();
      }
      _printEntry(d, 0, out);
      if (!_entries[0].value.isMultiple) {
        for (var index = 1; index < _entries.length; index++) {
          out.print(',');
          if (lineBreak) {
            out.println();
          } else {
            out.print(' ');
          }
          _printEntry(d, index, out);
          if (_entries[index].value.isMultiple) {
            break;
          }
        }
      }
      if (lineBreak) {
        out.println();
        out.dedent();
      }
      out.print('}');
    }
  }

  void _printEntry(_Decompiler d, int index, _Output out) {
    final entry = _entries[index];
    final key = entry.key;
    final value = entry.value;
    final isList = entry.isList;
    final multiple = index + 1 >= _entries.length || value.isMultiple;
    if (isList && key.isInteger && _listLength == key.asInteger()) {
      if (multiple) {
        value.printMultiple(d, out);
      } else {
        value.print(d, out);
      }
      _listLength++;
    } else if (_isObject && key.isIdentifier) {
      out.print(key.asName());
      out.print(' = ');
      value.print(d, out);
    } else {
      out.print('[');
      key.printBraced(d, out);
      out.print('] = ');
      value.print(d, out);
    }
  }

  @override
  bool get isTableLiteral => true;

  @override
  bool get isUngrouped => true;

  @override
  bool get isNewEntryAllowed => _entries.length < _capacity;

  @override
  void addEntry(_TableLiteralEntry entry) {
    _entries.add(entry);
    _isObject = _isObject && (entry.isList || entry.key.isIdentifier);
    _isList = _isList && entry.isList;
  }

  @override
  bool get isBrief => false;
}

class _TableReference extends _Expression {
  final _Expression table_;
  final _Expression index_;

  _TableReference(this.table_, this.index_)
    : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex {
    final t = table_.constantIndex;
    final i = index_.constantIndex;
    return t > i ? t : i;
  }

  @override
  void print(_Decompiler d, _Output out) {
    final isGlobal = table_.isEnvironmentTable(d) && index_.isIdentifier;
    if (!isGlobal) {
      if (table_.isUngrouped) {
        out.print('(');
        table_.print(d, out);
        out.print(')');
      } else {
        table_.print(d, out);
      }
    }
    if (index_.isIdentifier) {
      if (!isGlobal) {
        out.print('.');
      }
      out.print(index_.asName());
    } else {
      out.print('[');
      index_.printBraced(d, out);
      out.print(']');
    }
  }

  @override
  bool get isDotChain => index_.isIdentifier && table_.isDotChain;

  @override
  bool get isMemberAccess => index_.isIdentifier;

  @override
  bool get beginsWithParen => table_.isUngrouped || table_.beginsWithParen;

  @override
  _Expression get table => table_;

  @override
  String get field => index_.asName();
}

class _UnaryExpression extends _Expression {
  final String op;
  final _Expression expression;

  _UnaryExpression(this.op, this.expression, int precedence)
    : super(precedence);

  @override
  bool get isUngrouped => true;

  @override
  int get constantIndex => expression.constantIndex;

  @override
  void print(_Decompiler d, _Output out) {
    out.print(op);
    final group = precedence > expression.precedence;
    if (group) out.print('(');
    expression.print(d, out);
    if (group) out.print(')');
  }
}

class _UpvalueExpression extends _Expression {
  final String name;

  _UpvalueExpression(this.name) : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => -1;

  @override
  bool get isDotChain => true;

  @override
  void print(_Decompiler d, _Output out) {
    out.print(name);
  }

  @override
  bool get isBrief => true;

  @override
  bool isEnvironmentTable(_Decompiler d) =>
      d.getVersion().isEnvironmentTable(name);
}

class _Vararg extends _Expression {
  final int length;
  final bool multiple;

  _Vararg(this.length, this.multiple) : super(_Expression.precedenceAtomic);

  @override
  int get constantIndex => -1;

  @override
  void print(_Decompiler d, _Output out) {
    out.print(multiple ? '...' : '(...)');
  }

  @override
  void printMultiple(_Decompiler d, _Output out) {
    out.print(multiple ? '...' : '(...)');
  }

  @override
  bool get isMultiple => multiple;
}
