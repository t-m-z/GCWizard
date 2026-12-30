part of 'decompile.dart';

class _AlwaysLoop extends _Block {
  final List<_Statement> statements = [];

  _AlwaysLoop(super.function, super.begin, super.end);

  @override
  int scopeEnd() => end - 2;

  @override
  bool breakable() => true;

  @override
  bool isContainer() => true;

  @override
  bool isUnprotected() => true;

  @override
  int getLoopback() => begin;

  @override
  void print(_Decompiler d, _Output out) {
    out.println('while true do');
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }
}

abstract class _Block extends _Statement implements Comparable<_Block> {
  final _LFunction function;
  int begin;
  int end;
  bool loopRedirectAdjustment = false;

  _Block(this.function, this.begin, this.end);

  void addStatement(_Statement statement);

  bool containsBlock(_Block block) => begin <= block.begin && end >= block.end;

  bool contains(int line) => begin <= line && line < end;

  int scopeEnd() => end - 1;

  /// An unprotected block is one that ends in a JMP instruction. If this is
  /// the case, any inner statement that tries to jump to the end of this
  /// block will be redirected.
  ///
  /// (One of the Lua compiler's few optimizations is that it changes any
  /// JMP that targets another JMP to the ultimate target. This is what
  /// unluac calls redirection.)
  bool isUnprotected();

  int getLoopback();

  bool breakable();

  bool isContainer();

  @override
  int compareTo(_Block block) {
    if (begin < block.begin) {
      return -1;
    } else if (begin == block.begin) {
      if (end < block.end) {
        return 1;
      } else if (end == block.end) {
        if (isContainer() && !block.isContainer()) {
          return -1;
        } else if (!isContainer() && block.isContainer()) {
          return 1;
        } else {
          return 0;
        }
      } else {
        return -1;
      }
    } else {
      return 1;
    }
  }

  _Operation process(_Decompiler d) {
    final statement = this;
    return _StatementOperation(end - 1, statement);
  }
}

class _StatementOperation extends _Operation {
  final _Statement statement;

  _StatementOperation(super.line, this.statement);

  @override
  _Statement? process(_Registers r, _Block block) => statement;
}

class _BooleanIndicator extends _Block {
  _BooleanIndicator(_LFunction function, int line)
    : super(function, line, line);

  @override
  void addStatement(_Statement statement) {}

  @override
  bool isContainer() => false;

  @override
  bool isUnprotected() => false;

  @override
  bool breakable() => false;

  @override
  int getLoopback() => throw StateError('BooleanIndicator has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('-- unhandled boolean indicator');
  }
}

/// unluac calls this `Break`; renamed here because `break` is a Dart
/// keyword and can't be used as a type name.
class _BreakBlock extends _Block {
  final int target;

  _BreakBlock(_LFunction function, int line, this.target)
    : super(function, line, line);

  @override
  void addStatement(_Statement statement) {
    throw StateError('BreakBlock cannot contain statements');
  }

  @override
  bool isContainer() => false;

  @override
  bool breakable() => false;

  @override
  bool isUnprotected() => false; // Actually it is, but not really a block.

  @override
  int getLoopback() => throw StateError('BreakBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('do break end');
  }

  @override
  void printTail(_Decompiler d, _Output out) {
    out.print('break');
  }
}

class _CompareBlock extends _Block {
  final int target;
  final _Branch branch;

  _CompareBlock(
    super.function,
    super.begin,
    super.end,
    this.target,
    this.branch,
  );

  @override
  bool isContainer() => false;

  @override
  bool breakable() => false;

  @override
  void addStatement(_Statement statement) {
    /* Do nothing */
  }

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('CompareBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('-- unhandled compare assign');
  }

  @override
  _Operation process(_Decompiler d) {
    return _CompareOperation(end - 1, end, target, branch);
  }
}

class _CompareOperation extends _Operation {
  final int end;
  final int target;
  final _Branch branch;

  _CompareOperation(super.line, this.end, this.target, this.branch);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _RegisterSet(
      end - 1,
      target,
      branch.asExpression(r),
    ).process(r, block);
  }
}

class _DoEndBlock extends _Block {
  final List<_Statement> statements = [];

  _DoEndBlock(super.function, super.begin, super.end);

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => true;

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('DoEndBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.println('do');
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }
}

class _ElseEndBlock extends _Block {
  final List<_Statement> statements = [];
  _IfThenElseBlock? partner;

  _ElseEndBlock(super.function, super.begin, super.end);

  @override
  int compareTo(_Block block) {
    if (identical(block, partner)) {
      return 1;
    } else {
      return super.compareTo(block);
    }
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => true;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('ElseEndBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    if (statements.length == 1 && statements[0] is _IfThenEndBlock) {
      out.print('else');
      statements[0].print(d, out);
    } else if (statements.length == 2 &&
        statements[0] is _IfThenElseBlock &&
        statements[1] is _ElseEndBlock) {
      out.print('else');
      statements[0].print(d, out);
      statements[1].print(d, out);
    } else {
      out.print('else');
      out.println();
      out.indent();
      _Statement.printSequence(d, out, statements);
      out.dedent();
      out.print('end');
    }
  }
}

class _ForBlock extends _Block {
  final int register;
  final _Registers r;
  final List<_Statement> statements = [];

  _ForBlock(super.function, super.begin, super.end, this.register, this.r);

  @override
  int scopeEnd() => end - 2;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool breakable() => true;

  @override
  bool isContainer() => true;

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('ForBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('for ');
    if (function.header.version == _Version.lua50) {
      r.getTarget(register, begin - 1).print(d, out);
    } else {
      r.getTarget(register + 3, begin - 1).print(d, out);
    }
    out.print(' = ');
    if (function.header.version == _Version.lua50) {
      r.getValue(register, begin - 2).print(d, out);
    } else {
      r.getValue(register, begin - 1).print(d, out);
    }
    out.print(', ');
    r.getValue(register + 1, begin - 1).print(d, out);
    final step = r.getValue(register + 2, begin - 1);
    if (!step.isInteger || step.asInteger() != 1) {
      out.print(', ');
      step.print(d, out);
    }
    out.print(' do');
    out.println();
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }
}

class _IfThenElseBlock extends _Block {
  final _Branch branch;
  final int loopback;
  final _Registers r;
  final List<_Statement> statements = [];
  final bool emptyElse;
  _ElseEndBlock? partner;

  _IfThenElseBlock(
    _LFunction function,
    this.branch,
    this.loopback,
    this.emptyElse,
    this.r,
  ) : super(function, branch.begin, branch.end);

  @override
  int compareTo(_Block block) {
    if (identical(block, partner)) {
      return -1;
    } else {
      return super.compareTo(block);
    }
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => true;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  int scopeEnd() => end - 2;

  @override
  bool isUnprotected() => true;

  @override
  int getLoopback() => loopback;

  @override
  void print(_Decompiler d, _Output out) {
    out.print('if ');
    branch.asExpression(r).print(d, out);
    out.print(' then');
    out.println();
    out.indent();
    // Handle the case where the "then" is empty in if-then-else.
    // The jump over the else block is falsely detected as a break.
    if (statements.length == 1 && statements[0] is _BreakBlock) {
      final b = statements[0] as _BreakBlock;
      if (b.target == loopback) {
        out.dedent();
        return;
      }
    }
    _Statement.printSequence(d, out, statements);
    out.dedent();
    if (emptyElse) {
      out.println('else');
      out.println('end');
    }
  }
}

class _IfThenEndBlock extends _Block {
  final _Branch branch;
  final _Stack<_Branch>? stack;
  final _Registers r;
  final List<_Statement> statements = [];

  _IfThenEndBlock(_LFunction function, this.branch, this.stack, this.r)
    : super(
        function,
        branch.begin == branch.end ? branch.begin - 1 : branch.begin,
        branch.begin == branch.end ? branch.begin - 1 : branch.end,
      );

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => true;

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('IfThenEndBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('if ');
    branch.asExpression(r).print(d, out);
    out.print(' then');
    out.println();
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }

  @override
  _Operation process(_Decompiler d) {
    if (statements.length == 1) {
      final stmt = statements[0];
      if (stmt is _Assignment) {
        final assign = stmt;
        if (assign.getArity() == 1) {
          if (branch is _TestNode) {
            final node = branch as _TestNode;
            final decl = r.getDeclaration(node.test, node.line);
            if (assign.getFirstTarget().isDeclaration(decl)) {
              final _Expression expr;
              if (node.invert_) {
                expr = _BinaryExpression(
                  'or',
                  _LocalVariable(decl!),
                  assign.getFirstValue(),
                  _Expression.precedenceOr,
                  _Expression.associativityNone,
                );
              } else {
                expr = _BinaryExpression(
                  'and',
                  _LocalVariable(decl!),
                  assign.getFirstValue(),
                  _Expression.precedenceAnd,
                  _Expression.associativityNone,
                );
              }
              return _AssignSugarOperation(
                end - 1,
                assign.getFirstTarget(),
                expr,
              );
            }
          }
        }
      }
    } else if (statements.isEmpty && stack != null) {
      var test = branch.getRegister();
      if (test < 0) {
        for (var reg = 0; reg < r.registers; reg++) {
          if (r.getUpdated(reg, branch.end - 1) >= branch.begin) {
            if (test >= 0) {
              test = -1;
              break;
            }
            test = reg;
          }
        }
      }
      if (test >= 0) {
        if (r.getUpdated(test, branch.end - 1) >= branch.begin) {
          final right = r.getValue(test, branch.end);
          final setb = d.popSetCondition(stack!, stack!.peek().end, test);
          setb.useExpression(right);
          return _SetValueOperation(end - 1, test, branch.end - 1, setb);
        }
      }
    }
    return super.process(d);
  }
}

class _AssignSugarOperation extends _Operation {
  final _Target target;
  final _Expression expr;

  _AssignSugarOperation(super.line, this.target, this.expr);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _Assignment.single(target, expr);
  }
}

class _SetValueOperation extends _Operation {
  final int testreg;
  final int atLine;
  final _Branch setb;

  _SetValueOperation(super.line, this.testreg, this.atLine, this.setb);

  @override
  _Statement? process(_Registers r, _Block block) {
    r.setValue(testreg, atLine, setb.asExpression(r));
    return null;
  }
}

class _OuterBlock extends _Block {
  final List<_Statement> statements = [];

  _OuterBlock(_LFunction function, int length) : super(function, 0, length + 1);

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => true;

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('OuterBlock has no loopback');

  @override
  int scopeEnd() =>
      (end - 1) + function.header.version.getOuterBlockScopeAdjustment();

  @override
  void print(_Decompiler d, _Output out) {
    // Drop the extra trailing return statement.
    final last = statements.length - 1;
    if (last < 0 || statements[last] is! _ReturnStatement) {
      throw StateError(
        last < 0 ? 'empty outer block' : statements[last].toString(),
      );
    }
    statements.removeAt(last);
    _Statement.printSequence(d, out, statements);
  }
}

class _RepeatBlock extends _Block {
  final _Branch branch;
  final _Registers r;
  final List<_Statement> statements = [];

  _RepeatBlock(_LFunction function, this.branch, this.r)
    : super(function, branch.end, branch.begin);

  @override
  bool breakable() => true;

  @override
  bool isContainer() => true;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('RepeatBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('repeat');
    out.println();
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('until ');
    branch.asExpression(r).print(d, out);
  }
}

class _SetBlock extends _Block {
  final int target;
  _Assignment? assign;
  final _Branch branch;
  final _Registers r;
  final bool empty;
  bool _finalize = false;

  _SetBlock(
    _LFunction function,
    this.branch,
    this.target,
    int line,
    int begin,
    int end,
    this.empty,
    this.r,
  ) : super(function, begin == end ? begin - 1 : begin, end);

  @override
  void addStatement(_Statement statement) {
    if (!_finalize && statement is _Assignment) {
      assign = statement;
    } else if (statement is _BooleanIndicator) {
      _finalize = true;
    }
  }

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('SetBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    final a = assign;
    if (a != null) {
      final assignOut = _Assignment.single(a.getFirstTarget(), getValue());
      assignOut.print(d, out);
    } else {
      out.print('-- unhandled set block');
      out.println();
    }
  }

  @override
  bool breakable() => false;

  @override
  bool isContainer() => false;

  void useAssignment(_Assignment assign) {
    this.assign = assign;
    branch.useExpression(assign.getFirstValue());
  }

  _Expression getValue() => branch.asExpression(r);

  @override
  _Operation process(_Decompiler d) {
    if (empty) {
      final expression = r.getExpression(branch.setTarget, end);
      branch.useExpression(expression);
      return _RegisterSet(end - 1, branch.setTarget, branch.asExpression(r));
    } else if (assign != null) {
      branch.useExpression(assign!.getFirstValue());
      final target = assign!.getFirstTarget();
      final value = getValue();
      return _SetAssignOperation(end - 1, target, value);
    } else {
      return _SetFallbackOperation(end - 1, d, branch, target, r);
    }
  }
}

class _SetAssignOperation extends _Operation {
  final _Target target;
  final _Expression value;

  _SetAssignOperation(super.line, this.target, this.value);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _Assignment.single(target, value);
  }
}

class _SetFallbackOperation extends _Operation {
  final _Decompiler d;
  final _Branch branch;
  final int target;
  final _Registers outerR;

  _SetFallbackOperation(
    super.line,
    this.d,
    this.branch,
    this.target,
    this.outerR,
  );

  @override
  _Statement? process(_Registers r, _Block block) {
    _Expression? expr;
    var register = 0;
    for (; register < r.registers; register++) {
      if (r.getUpdated(register, branch.end - 1) == branch.end - 1) {
        expr = r.getValue(register, branch.end);
        break;
      }
    }
    if (d.code.op(branch.end - 2) == _Op.loadbool &&
        d.code.C(branch.end - 2) != 0) {
      final t = d.code.A(branch.end - 2);
      if (d.code.op(branch.end - 3) == _Op.jmp &&
          d.code.sBx(branch.end - 3) == 2) {
        expr = r.getValue(t, branch.end - 2);
      } else {
        expr = r.getValue(t, branch.begin);
      }
      branch.useExpression(expr);
      if (r.isLocal(t, branch.end - 1)) {
        return _Assignment.single(
          r.getTarget(t, branch.end - 1),
          branch.asExpression(r),
        );
      }
      r.setValue(t, branch.end - 1, branch.asExpression(r));
    } else if (expr != null && target >= 0) {
      branch.useExpression(expr);
      if (r.isLocal(target, branch.end - 1)) {
        return _Assignment.single(
          r.getTarget(target, branch.end - 1),
          branch.asExpression(r),
        );
      }
      r.setValue(target, branch.end - 1, branch.asExpression(r));
    }
    return null;
  }
}

class _TForBlock extends _Block {
  final int register;
  final int length;
  final _Registers r;
  final List<_Statement> statements = [];

  _TForBlock(
    super.function,
    super.begin,
    super.end,
    this.register,
    this.length,
    this.r,
  );

  @override
  int scopeEnd() => end - 3;

  @override
  bool breakable() => true;

  @override
  bool isContainer() => true;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool isUnprotected() => false;

  @override
  int getLoopback() => throw StateError('TForBlock has no loopback');

  @override
  void print(_Decompiler d, _Output out) {
    out.print('for ');
    if (function.header.version == _Version.lua50) {
      r.getTarget(register + 2, begin - 1).print(d, out);
      for (var r1 = register + 3; r1 <= register + 2 + length; r1++) {
        out.print(', ');
        r.getTarget(r1, begin - 1).print(d, out);
      }
    } else {
      r.getTarget(register + 3, begin - 1).print(d, out);
      for (var r1 = register + 4; r1 <= register + 2 + length; r1++) {
        out.print(', ');
        r.getTarget(r1, begin - 1).print(d, out);
      }
    }
    out.print(' in ');
    _Expression value;
    value = r.getValue(register, begin - 1);
    value.print(d, out);
    if (!value.isMultiple) {
      out.print(', ');
      value = r.getValue(register + 1, begin - 1);
      value.print(d, out);
      if (!value.isMultiple) {
        out.print(', ');
        value = r.getValue(register + 2, begin - 1);
        value.print(d, out);
      }
    }
    out.print(' do');
    out.println();
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }
}

class _WhileBlock extends _Block {
  final _Branch branch;
  final int loopback;
  final _Registers r;
  final List<_Statement> statements = [];

  _WhileBlock(_LFunction function, this.branch, this.loopback, this.r)
    : super(function, branch.begin, branch.end);

  @override
  int scopeEnd() => end - 2;

  @override
  bool breakable() => true;

  @override
  bool isContainer() => true;

  @override
  void addStatement(_Statement statement) {
    statements.add(statement);
  }

  @override
  bool isUnprotected() => true;

  @override
  int getLoopback() => loopback;

  @override
  void print(_Decompiler d, _Output out) {
    out.print('while ');
    branch.asExpression(r).print(d, out);
    out.print(' do');
    out.println();
    out.indent();
    _Statement.printSequence(d, out, statements);
    out.dedent();
    out.print('end');
  }
}
