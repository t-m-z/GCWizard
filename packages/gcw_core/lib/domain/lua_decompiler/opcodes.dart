part of 'decompile.dart';

enum _Op {
  // Lua 5.1 opcodes
  move(_OpcodeFormat.aB),
  loadk(_OpcodeFormat.aBx),
  loadbool(_OpcodeFormat.aBC),
  loadnil(_OpcodeFormat.aB),
  getupval(_OpcodeFormat.aB),
  getglobal(_OpcodeFormat.aBx),
  gettable(_OpcodeFormat.aBC),
  setglobal(_OpcodeFormat.aBx),
  setupval(_OpcodeFormat.aB),
  settable(_OpcodeFormat.aBC),
  newtable(_OpcodeFormat.aBC),
  self(_OpcodeFormat.aBC),
  add(_OpcodeFormat.aBC),
  sub(_OpcodeFormat.aBC),
  mul(_OpcodeFormat.aBC),
  div(_OpcodeFormat.aBC),
  mod(_OpcodeFormat.aBC),
  pow(_OpcodeFormat.aBC),
  unm(_OpcodeFormat.aB),
  not(_OpcodeFormat.aB),
  len(_OpcodeFormat.aB),
  concat(_OpcodeFormat.aBC),
  jmp(_OpcodeFormat.sBx), // Different in 5.2
  eq(_OpcodeFormat.aBC),
  lt(_OpcodeFormat.aBC),
  le(_OpcodeFormat.aBC),
  test(_OpcodeFormat.aC),
  testset(_OpcodeFormat.aBC),
  call(_OpcodeFormat.aBC),
  tailcall(_OpcodeFormat.aBC),
  return_(_OpcodeFormat.aB),
  forloop(_OpcodeFormat.aSBx),
  forprep(_OpcodeFormat.aSBx),
  tforloop(_OpcodeFormat.aC),
  setlist(_OpcodeFormat.aBC),
  close(_OpcodeFormat.a),
  closure(_OpcodeFormat.aBx),
  vararg(_OpcodeFormat.aB),
  // Lua 5.2 opcodes
  loadkx(_OpcodeFormat.a),
  gettabup(_OpcodeFormat.aBC),
  settabup(_OpcodeFormat.aBC),
  tforcall(_OpcodeFormat.aC),
  extraarg(_OpcodeFormat.ax),
  // Lua 5.0 opcodes
  newtable50(_OpcodeFormat.aBC),
  setlist50(_OpcodeFormat.aBC),
  setlisto(_OpcodeFormat.aBx),
  tforprep(_OpcodeFormat.aSBx),
  test50(_OpcodeFormat.aBC),
  // Lua 5.3 opcodes
  idiv(_OpcodeFormat.aBC),
  band(_OpcodeFormat.aBC),
  bor(_OpcodeFormat.aBC),
  bxor(_OpcodeFormat.aBC),
  shl(_OpcodeFormat.aBC),
  shr(_OpcodeFormat.aBC),
  bnot(_OpcodeFormat.aB);

  final _OpcodeFormat format;

  const _Op(this.format);

  String codePointToString(int codepoint, _CodeExtract ex) {
    switch (format) {
      case _OpcodeFormat.a:
        return '$name ${ex.extractA(codepoint)}';
      case _OpcodeFormat.aB:
        return '$name ${ex.extractA(codepoint)} ${ex.extractB(codepoint)}';
      case _OpcodeFormat.aC:
        return '$name ${ex.extractA(codepoint)} ${ex.extractC(codepoint)}';
      case _OpcodeFormat.aBC:
        return '$name ${ex.extractA(codepoint)} ${ex.extractB(codepoint)} ${ex.extractC(codepoint)}';
      case _OpcodeFormat.aBx:
        return '$name ${ex.extractA(codepoint)} ${ex.extractBx(codepoint)}';
      case _OpcodeFormat.aSBx:
        return '$name ${ex.extractA(codepoint)} ${ex.extractSBx(codepoint)}';
      case _OpcodeFormat.ax:
        return '$name <Ax>';
      case _OpcodeFormat.sBx:
        return '$name ${ex.extractSBx(codepoint)}';
    }
  }
}

enum _OpcodeFormat { a, aB, aC, aBC, aBx, aSBx, ax, sBx }

class _OpcodeMap {
  late final List<_Op?> _map;

  _OpcodeMap(int version) {
    if (version == 0x50) {
      _map = List<_Op?>.filled(35, null);
      _map[0] = _Op.move;
      _map[1] = _Op.loadk;
      _map[2] = _Op.loadbool;
      _map[3] = _Op.loadnil;
      _map[4] = _Op.getupval;
      _map[5] = _Op.getglobal;
      _map[6] = _Op.gettable;
      _map[7] = _Op.setglobal;
      _map[8] = _Op.setupval;
      _map[9] = _Op.settable;
      _map[10] = _Op.newtable50;
      _map[11] = _Op.self;
      _map[12] = _Op.add;
      _map[13] = _Op.sub;
      _map[14] = _Op.mul;
      _map[15] = _Op.div;
      _map[16] = _Op.pow;
      _map[17] = _Op.unm;
      _map[18] = _Op.not;
      _map[19] = _Op.concat;
      _map[20] = _Op.jmp;
      _map[21] = _Op.eq;
      _map[22] = _Op.lt;
      _map[23] = _Op.le;
      _map[24] = _Op.test50;
      _map[25] = _Op.call;
      _map[26] = _Op.tailcall;
      _map[27] = _Op.return_;
      _map[28] = _Op.forloop;
      _map[29] = _Op.tforloop;
      _map[30] = _Op.tforprep;
      _map[31] = _Op.setlist50;
      _map[32] = _Op.setlisto;
      _map[33] = _Op.close;
      _map[34] = _Op.closure;
    } else if (version == 0x51) {
      _map = List<_Op?>.filled(38, null);
      _map[0] = _Op.move;
      _map[1] = _Op.loadk;
      _map[2] = _Op.loadbool;
      _map[3] = _Op.loadnil;
      _map[4] = _Op.getupval;
      _map[5] = _Op.getglobal;
      _map[6] = _Op.gettable;
      _map[7] = _Op.setglobal;
      _map[8] = _Op.setupval;
      _map[9] = _Op.settable;
      _map[10] = _Op.newtable;
      _map[11] = _Op.self;
      _map[12] = _Op.add;
      _map[13] = _Op.sub;
      _map[14] = _Op.mul;
      _map[15] = _Op.div;
      _map[16] = _Op.mod;
      _map[17] = _Op.pow;
      _map[18] = _Op.unm;
      _map[19] = _Op.not;
      _map[20] = _Op.len;
      _map[21] = _Op.concat;
      _map[22] = _Op.jmp;
      _map[23] = _Op.eq;
      _map[24] = _Op.lt;
      _map[25] = _Op.le;
      _map[26] = _Op.test;
      _map[27] = _Op.testset;
      _map[28] = _Op.call;
      _map[29] = _Op.tailcall;
      _map[30] = _Op.return_;
      _map[31] = _Op.forloop;
      _map[32] = _Op.forprep;
      _map[33] = _Op.tforloop;
      _map[34] = _Op.setlist;
      _map[35] = _Op.close;
      _map[36] = _Op.closure;
      _map[37] = _Op.vararg;
    } else if (version == 0x52) {
      _map = List<_Op?>.filled(40, null);
      _map[0] = _Op.move;
      _map[1] = _Op.loadk;
      _map[2] = _Op.loadkx;
      _map[3] = _Op.loadbool;
      _map[4] = _Op.loadnil;
      _map[5] = _Op.getupval;
      _map[6] = _Op.gettabup;
      _map[7] = _Op.gettable;
      _map[8] = _Op.settabup;
      _map[9] = _Op.setupval;
      _map[10] = _Op.settable;
      _map[11] = _Op.newtable;
      _map[12] = _Op.self;
      _map[13] = _Op.add;
      _map[14] = _Op.sub;
      _map[15] = _Op.mul;
      _map[16] = _Op.div;
      _map[17] = _Op.mod;
      _map[18] = _Op.pow;
      _map[19] = _Op.unm;
      _map[20] = _Op.not;
      _map[21] = _Op.len;
      _map[22] = _Op.concat;
      _map[23] = _Op.jmp;
      _map[24] = _Op.eq;
      _map[25] = _Op.lt;
      _map[26] = _Op.le;
      _map[27] = _Op.test;
      _map[28] = _Op.testset;
      _map[29] = _Op.call;
      _map[30] = _Op.tailcall;
      _map[31] = _Op.return_;
      _map[32] = _Op.forloop;
      _map[33] = _Op.forprep;
      _map[34] = _Op.tforcall;
      _map[35] = _Op.tforloop;
      _map[36] = _Op.setlist;
      _map[37] = _Op.closure;
      _map[38] = _Op.vararg;
      _map[39] = _Op.extraarg;
    } else {
      _map = List<_Op?>.filled(47, null);
      _map[0] = _Op.move;
      _map[1] = _Op.loadk;
      _map[2] = _Op.loadkx;
      _map[3] = _Op.loadbool;
      _map[4] = _Op.loadnil;
      _map[5] = _Op.getupval;
      _map[6] = _Op.gettabup;
      _map[7] = _Op.gettable;
      _map[8] = _Op.settabup;
      _map[9] = _Op.setupval;
      _map[10] = _Op.settable;
      _map[11] = _Op.newtable;
      _map[12] = _Op.self;
      _map[13] = _Op.add;
      _map[14] = _Op.sub;
      _map[15] = _Op.mul;
      _map[16] = _Op.mod;
      _map[17] = _Op.pow;
      _map[18] = _Op.div;
      _map[19] = _Op.idiv;
      _map[20] = _Op.band;
      _map[21] = _Op.bor;
      _map[22] = _Op.bxor;
      _map[23] = _Op.shl;
      _map[24] = _Op.shr;
      _map[25] = _Op.unm;
      _map[26] = _Op.bnot;
      _map[27] = _Op.not;
      _map[28] = _Op.len;
      _map[29] = _Op.concat;
      _map[30] = _Op.jmp;
      _map[31] = _Op.eq;
      _map[32] = _Op.lt;
      _map[33] = _Op.le;
      _map[34] = _Op.test;
      _map[35] = _Op.testset;
      _map[36] = _Op.call;
      _map[37] = _Op.tailcall;
      _map[38] = _Op.return_;
      _map[39] = _Op.forloop;
      _map[40] = _Op.forprep;
      _map[41] = _Op.tforcall;
      _map[42] = _Op.tforloop;
      _map[43] = _Op.setlist;
      _map[44] = _Op.closure;
      _map[45] = _Op.vararg;
      _map[46] = _Op.extraarg;
    }
  }

  _Op? get(int opNumber) {
    if (opNumber >= 0 && opNumber < _map.length) {
      return _map[opNumber];
    }
    return null;
  }
}

class _Code51Extract implements _CodeExtract {
  const _Code51Extract();

  @override
  int extractA(int codepoint) => (codepoint >> 6) & 0xFF;

  @override
  int extractC(int codepoint) => (codepoint >> 14) & 0x1FF;

  @override
  int extractB(int codepoint) => codepoint >> 23;

  @override
  int extractBx(int codepoint) => codepoint >> 14;

  @override
  int extractSBx(int codepoint) => (codepoint >> 14) - 131071;

  @override
  int extractOp(int codepoint) => codepoint & 0x3F;
}

/// Reads and decodes a function's bytecode instruction stream.
class _Code {
  static const _CodeExtract code51 = _Code51Extract();

  final _CodeExtract _extractor;
  final _OpcodeMap _map;
  final List<int> _code;

  _Code(_LFunction function)
    : _code = function.code,
      _map = function.header.version.getOpcodeMap(),
      _extractor = function.header.extractor;

  _Op? op(int line) => _map.get(opcode(line));

  int opcode(int line) => _code[line - 1] & 0x3F;

  int A(int line) => _extractor.extractA(_code[line - 1]);

  int C(int line) => _extractor.extractC(_code[line - 1]);

  int B(int line) => _extractor.extractB(_code[line - 1]);

  int Bx(int line) => _extractor.extractBx(_code[line - 1]);

  int sBx(int line) => _extractor.extractSBx(_code[line - 1]);

  int codepoint(int line) => _code[line - 1];

  int length() => _code.length;

  String toStringAt(int line) =>
      op(line)!.codePointToString(codepoint(line), _extractor);
}

class _Code50 implements _CodeExtract {
  late final int shiftA;
  late final int shiftB;
  late final int shiftBx;
  late final int shiftC;
  late final int maskOp;
  late final int maskA;
  late final int maskB;
  late final int maskBx;
  late final int maskC;
  late final int excessK;

  _Code50(int sizeOp, int sizeA, int sizeB, int sizeC) {
    shiftC = sizeOp;
    shiftB = sizeC + sizeOp;
    shiftBx = sizeOp;
    shiftA = sizeB + sizeC + sizeOp;
    maskOp = (1 << sizeOp) - 1;
    maskA = (1 << sizeA) - 1;
    maskB = (1 << sizeB) - 1;
    maskBx = (1 << (sizeB + sizeC)) - 1;
    maskC = (1 << sizeC) - 1;
    excessK = maskBx ~/ 2;
  }

  @override
  int extractA(int codepoint) => (codepoint >> shiftA) & maskA;

  @override
  int extractC(int codepoint) => (codepoint >> shiftC) & maskC;

  @override
  int extractB(int codepoint) => (codepoint >> shiftB) & maskB;

  @override
  int extractBx(int codepoint) => (codepoint >> shiftBx) & maskBx;

  @override
  int extractSBx(int codepoint) => ((codepoint >> shiftBx) & maskBx) - excessK;

  @override
  int extractOp(int codepoint) => codepoint & maskOp;
}

abstract class _CodeExtract {
  int extractA(int codepoint);
  int extractC(int codepoint);
  int extractB(int codepoint);
  int extractBx(int codepoint);
  int extractSBx(int codepoint);
  int extractOp(int codepoint);
}
