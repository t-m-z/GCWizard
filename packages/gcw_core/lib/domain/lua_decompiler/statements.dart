part of 'decompile.dart';

class _Assignment extends _Statement {
  final List<_Target> targets = [];
  final List<_Expression> values = [];

  bool _allnil = true;
  bool _declare = false;
  int _declareStart = 0;

  _Assignment();

  _Assignment.single(_Target target, _Expression value) {
    targets.add(target);
    values.add(value);
    _allnil = _allnil && value.isNil;
  }

  @override
  bool get beginsWithParen => targets[0].beginsWithParen;

  _Target getFirstTarget() => targets[0];

  _Expression getFirstValue() => values[0];

  bool assignsTarget(_Declaration decl) {
    for (final target in targets) {
      if (target.isDeclaration(decl)) return true;
    }
    return false;
  }

  int getArity() => targets.length;

  void addFirst(_Target target, _Expression value) {
    targets.insert(0, target);
    values.insert(0, value);
    _allnil = _allnil && value.isNil;
  }

  void addLast(_Target target, _Expression value) {
    var v = value;
    final index = targets.indexOf(target);
    if (index >= 0) {
      targets.removeAt(index);
      v = values.removeAt(index);
    }
    targets.add(target);
    values.add(v);
    _allnil = _allnil && v.isNil;
  }

  bool assignListEquals(List<_Declaration> decls) {
    if (decls.length != targets.length) return false;
    for (final target in targets) {
      var found = false;
      for (final decl in decls) {
        if (target.isDeclaration(decl)) {
          found = true;
          break;
        }
      }
      if (!found) return false;
    }
    return true;
  }

  void declare(int declareStart) {
    _declare = true;
    _declareStart = declareStart;
  }

  @override
  void print(_Decompiler d, _Output out) {
    if (targets.isNotEmpty) {
      if (_declare) {
        out.print('local ');
      }
      var functionSugar = false;
      if (targets.length == 1 &&
          values.length == 1 &&
          values[0].isClosure &&
          targets[0].isFunctionName) {
        final closure = values[0];
        if (!_declare || _declareStart >= closure.closureUpvalueLine()) {
          functionSugar = true;
        }
        if (targets[0].isLocal && closure.isUpvalueOf(targets[0].index)) {
          functionSugar = true;
        }
      }
      if (!functionSugar) {
        targets[0].print(d, out);
        for (var i = 1; i < targets.length; i++) {
          out.print(', ');
          targets[i].print(d, out);
        }
        if (!_declare || !_allnil) {
          out.print(' = ');
          _Expression.printSequence(d, out, values, false, false);
        }
      } else {
        values[0].printClosure(d, out, targets[0]);
      }
      if (comment != null) {
        out.print(' -- ');
        out.print(comment!);
      }
    }
  }
}

class _FunctionCallStatement extends _Statement {
  final _FunctionCall call;

  _FunctionCallStatement(this.call);

  @override
  void print(_Decompiler d, _Output out) {
    call.print(d, out);
  }

  @override
  bool get beginsWithParen => call.beginsWithParen;
}

class _ReturnStatement extends _Statement {
  final List<_Expression> values;

  _ReturnStatement([this.values = const []]);

  @override
  void print(_Decompiler d, _Output out) {
    out.print('do ');
    printTail(d, out);
    out.print(' end');
  }

  @override
  void printTail(_Decompiler d, _Output out) {
    out.print('return');
    if (values.isNotEmpty) {
      out.print(' ');
      _Expression.printSequence(d, out, values, false, true);
    }
  }
}

abstract class _Statement {
  /// Prints a sequence of statements on separate lines, informing the last
  /// statement that it is last in the block.
  static void printSequence(
    _Decompiler d,
    _Output out,
    List<_Statement> stmts,
  ) {
    final n = stmts.length;
    for (var i = 0; i < n; i++) {
      final last = i + 1 == n;
      final stmt = stmts[i];
      if (stmt.beginsWithParen &&
          (i > 0 || d.getVersion().isAllowedPreceedingSemicolon())) {
        out.print(';');
      }
      if (last) {
        stmt.printTail(d, out);
      } else {
        stmt.print(d, out);
      }
      if (stmt is! _IfThenElseBlock) {
        out.println();
      }
    }
  }

  void print(_Decompiler d, _Output out);

  void printTail(_Decompiler d, _Output out) {
    print(d, out);
  }

  String? comment;

  void addComment(String comment) {
    this.comment = comment;
  }

  bool get beginsWithParen => false;
}
