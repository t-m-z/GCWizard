part of 'decompile.dart';

class _CallOperation extends _Operation {
  final _FunctionCall call;

  _CallOperation(super.line, this.call);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _FunctionCallStatement(call);
  }
}

class _GlobalSet extends _Operation {
  final String global;
  final _Expression value;

  _GlobalSet(super.line, this.global, this.value);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _Assignment.single(_GlobalTarget(global), value);
  }
}

abstract class _Operation {
  final int line;

  _Operation(this.line);

  _Statement? process(_Registers r, _Block block);
}

class _RegisterSet extends _Operation {
  final int register;
  final _Expression value;

  _RegisterSet(super.line, this.register, this.value);

  @override
  _Statement? process(_Registers r, _Block block) {
    r.setValue(register, line, value);
    if (r.isAssignable(register, line)) {
      return _Assignment.single(r.getTarget(register, line), value);
    } else {
      return null;
    }
  }
}

class _ReturnOperation extends _Operation {
  final List<_Expression> values;

  _ReturnOperation(super.line, _Expression value) : values = [value];

  _ReturnOperation.multi(super.line, this.values);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _ReturnStatement(values);
  }
}

class _TableSet extends _Operation {
  final _Expression table;
  final _Expression index;
  final _Expression value;
  final bool isTable;
  final int timestamp;

  _TableSet(
    super.line,
    this.table,
    this.index,
    this.value,
    this.isTable,
    this.timestamp,
  );

  @override
  _Statement? process(_Registers r, _Block block) {
    // isTableLiteral is sufficient when there is debugging info.
    if (table.isTableLiteral && (value.isMultiple || table.isNewEntryAllowed)) {
      table.addEntry(_TableLiteralEntry(index, value, !isTable, timestamp));
      return null;
    } else {
      return _Assignment.single(_TableTarget(table, index), value);
    }
  }
}

class _UpvalueSet extends _Operation {
  final _UpvalueTarget target;
  final _Expression value;

  _UpvalueSet(super.line, String upvalue, this.value)
    : target = _UpvalueTarget(upvalue);

  @override
  _Statement? process(_Registers r, _Block block) {
    return _Assignment.single(target, value);
  }
}
