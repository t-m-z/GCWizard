part of 'decompile.dart';

class _GlobalTarget extends _Target {
  final String name;

  _GlobalTarget(this.name);

  @override
  void print(_Decompiler d, _Output out) {
    out.print(name);
  }

  @override
  void printMethod(_Decompiler d, _Output out) {
    throw StateError('GlobalTarget cannot be used as a method target');
  }
}

class _TableTarget extends _Target {
  final _Expression table;
  final _Expression key;

  _TableTarget(this.table, this.key);

  @override
  void print(_Decompiler d, _Output out) {
    _TableReference(table, key).print(d, out);
  }

  @override
  void printMethod(_Decompiler d, _Output out) {
    table.print(d, out);
    out.print(':');
    out.print(key.asName());
  }

  @override
  bool get isFunctionName {
    if (!key.isIdentifier) return false;
    if (!table.isDotChain) return false;
    return true;
  }

  @override
  bool get beginsWithParen => table.isUngrouped || table.beginsWithParen;
}

abstract class _Target {
  void print(_Decompiler d, _Output out);

  void printMethod(_Decompiler d, _Output out);

  bool isDeclaration(_Declaration? decl) => false;

  bool get isLocal => false;

  int get index => throw StateError('Target has no register index');

  bool get isFunctionName => true;

  bool get beginsWithParen => false;
}

class _UpvalueTarget extends _Target {
  final String name;

  _UpvalueTarget(this.name);

  @override
  void print(_Decompiler d, _Output out) {
    out.print(name);
  }

  @override
  void printMethod(_Decompiler d, _Output out) {
    throw StateError('UpvalueTarget cannot be used as a method target');
  }
}

class _VariableTarget extends _Target {
  final _Declaration decl;

  _VariableTarget(this.decl);

  @override
  void print(_Decompiler d, _Output out) {
    out.print(decl.name);
  }

  @override
  void printMethod(_Decompiler d, _Output out) {
    throw StateError('VariableTarget cannot be used as a method target');
  }

  @override
  bool isDeclaration(_Declaration? decl) => identical(this.decl, decl);

  @override
  bool get isLocal => true;

  @override
  int get index => decl.register;

  @override
  bool operator ==(Object other) =>
      other is _VariableTarget && identical(other.decl, decl);

  @override
  int get hashCode => decl.hashCode;
}
