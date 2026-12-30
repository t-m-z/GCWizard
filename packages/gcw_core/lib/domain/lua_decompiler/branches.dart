part of 'decompile.dart';

class _AndBranch extends _Branch {
  final _Branch left;
  final _Branch right;

  _AndBranch(this.left, this.right) : super(right.line, right.begin, right.end);

  @override
  _Branch invert() => _OrBranch(left.invert(), right.invert());

  @override
  int getRegister() {
    final rleft = left.getRegister();
    final rright = right.getRegister();
    return rleft == rright ? rleft : -1;
  }

  @override
  _Expression asExpression(_Registers r) {
    return _BinaryExpression(
      'and',
      left.asExpression(r),
      right.asExpression(r),
      _Expression.precedenceAnd,
      _Expression.associativityNone,
    );
  }

  @override
  void useExpression(_Expression expression) {
    left.useExpression(expression);
    right.useExpression(expression);
  }
}

class _AssignNode extends _Branch {
  _Expression? _expression;

  _AssignNode(super.line, super.begin, super.end);

  @override
  _Branch invert() => throw StateError('AssignNode cannot be inverted');

  @override
  int getRegister() => throw StateError('AssignNode has no register');

  @override
  _Expression asExpression(_Registers r) => _expression!;

  @override
  void useExpression(_Expression expression) {
    _expression = expression;
  }
}

abstract class _Branch {
  final int line;
  int begin;
  int end; // Might be modified to undo redirect

  bool isSet = false;
  bool isCompareSet = false;
  bool isTest = false;
  int setTarget = -1;

  _Branch(this.line, this.begin, this.end);

  _Branch invert();

  int getRegister();

  _Expression asExpression(_Registers r);

  void useExpression(_Expression expression);
}

class _EQNode extends _Branch {
  final int left;
  final int right;
  final bool invert_;

  _EQNode(this.left, this.right, this.invert_, int line, int begin, int end)
    : super(line, begin, end);

  @override
  _Branch invert() => _EQNode(left, right, !invert_, line, end, begin);

  @override
  int getRegister() => -1;

  @override
  _Expression asExpression(_Registers r) {
    final op = invert_ ? '~=' : '==';
    return _BinaryExpression(
      op,
      r.getKExpression(left, line),
      r.getKExpression(right, line),
      _Expression.precedenceCompare,
      _Expression.associativityLeft,
    );
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }
}

class _LENode extends _Branch {
  final int left;
  final int right;
  final bool invert_;

  _LENode(this.left, this.right, this.invert_, int line, int begin, int end)
    : super(line, begin, end);

  @override
  _Branch invert() => _LENode(left, right, !invert_, line, end, begin);

  @override
  int getRegister() => -1;

  @override
  _Expression asExpression(_Registers r) {
    bool transpose;
    final leftExpression = r.getKExpression(left, line);
    final rightExpression = r.getKExpression(right, line);
    if (!leftExpression.isConstant && !rightExpression.isConstant) {
      transpose = r.getUpdated(left, line) > r.getUpdated(right, line);
    } else {
      transpose = rightExpression.constantIndex < leftExpression.constantIndex;
    }
    final op = !transpose ? '<=' : '>=';
    _Expression rtn = _BinaryExpression(
      op,
      !transpose ? leftExpression : rightExpression,
      !transpose ? rightExpression : leftExpression,
      _Expression.precedenceCompare,
      _Expression.associativityLeft,
    );
    if (invert_) {
      rtn = _UnaryExpression('not ', rtn, _Expression.precedenceUnary);
    }
    return rtn;
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }
}

class _LTNode extends _Branch {
  final int left;
  final int right;
  final bool invert_;

  _LTNode(this.left, this.right, this.invert_, int line, int begin, int end)
    : super(line, begin, end);

  @override
  _Branch invert() => _LTNode(left, right, !invert_, line, end, begin);

  @override
  int getRegister() => -1;

  @override
  _Expression asExpression(_Registers r) {
    bool transpose;
    final leftExpression = r.getKExpression(left, line);
    final rightExpression = r.getKExpression(right, line);
    if (!leftExpression.isConstant && !rightExpression.isConstant) {
      transpose = r.getUpdated(left, line) > r.getUpdated(right, line);
    } else {
      transpose = rightExpression.constantIndex < leftExpression.constantIndex;
    }
    final op = !transpose ? '<' : '>';
    _Expression rtn = _BinaryExpression(
      op,
      !transpose ? leftExpression : rightExpression,
      !transpose ? rightExpression : leftExpression,
      _Expression.precedenceCompare,
      _Expression.associativityLeft,
    );
    if (invert_) {
      rtn = _UnaryExpression('not ', rtn, _Expression.precedenceUnary);
    }
    return rtn;
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }
}

class _NotBranch extends _Branch {
  final _Branch branch;

  _NotBranch(this.branch) : super(branch.line, branch.begin, branch.end);

  @override
  _Branch invert() => branch;

  @override
  int getRegister() => branch.getRegister();

  @override
  _Expression asExpression(_Registers r) {
    return _UnaryExpression(
      'not ',
      branch.asExpression(r),
      _Expression.precedenceUnary,
    );
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }
}

class _OrBranch extends _Branch {
  final _Branch left;
  final _Branch right;

  _OrBranch(this.left, this.right) : super(right.line, right.begin, right.end);

  @override
  _Branch invert() => _AndBranch(left.invert(), right.invert());

  @override
  int getRegister() {
    final rleft = left.getRegister();
    final rright = right.getRegister();
    return rleft == rright ? rleft : -1;
  }

  @override
  _Expression asExpression(_Registers r) {
    return _BinaryExpression(
      'or',
      left.asExpression(r),
      right.asExpression(r),
      _Expression.precedenceOr,
      _Expression.associativityNone,
    );
  }

  @override
  void useExpression(_Expression expression) {
    left.useExpression(expression);
    right.useExpression(expression);
  }
}

class _TestNode extends _Branch {
  final int test;
  final bool invert_;

  _TestNode(this.test, this.invert_, int line, int begin, int end)
    : super(line, begin, end) {
    isTest = true;
  }

  @override
  _Branch invert() => _TestNode(test, !invert_, line, end, begin);

  @override
  int getRegister() => test;

  @override
  _Expression asExpression(_Registers r) {
    if (invert_) {
      return _NotBranch(invert()).asExpression(r);
    } else {
      return r.getExpression(test, line);
    }
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }

  @override
  String toString() =>
      'TestNode[test=$test;invert=$invert_;line=$line;begin=$begin;end=$end]';
}

class _TestSetNode extends _Branch {
  final int test;
  final bool invert_;

  _TestSetNode(
    int target,
    this.test,
    this.invert_,
    int line,
    int begin,
    int end,
  ) : super(line, begin, end) {
    setTarget = target;
  }

  @override
  _Branch invert() => _TestSetNode(setTarget, test, !invert_, line, end, begin);

  @override
  int getRegister() => setTarget;

  @override
  _Expression asExpression(_Registers r) => r.getExpression(test, line);

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }

  @override
  String toString() =>
      'TestSetNode[target=$setTarget;test=$test;invert=$invert_;line=$line;begin=$begin;end=$end]';
}

class _TrueNode extends _Branch {
  final int register;
  final bool invert_;

  _TrueNode(this.register, this.invert_, int line, int begin, int end)
    : super(line, begin, end) {
    setTarget = register;
  }

  @override
  _Branch invert() => _TrueNode(register, !invert_, line, end, begin);

  @override
  int getRegister() => register;

  @override
  _Expression asExpression(_Registers r) {
    return _ConstantExpression(
      _Constant(invert_ ? _LBoolean.ltrue : _LBoolean.lfalse),
      -1,
    );
  }

  @override
  void useExpression(_Expression expression) {
    /* Do nothing */
  }

  @override
  String toString() =>
      'TrueNode[invert=$invert_;line=$line;begin=$begin;end=$end]';
}
