part of 'decompile.dart';

const List<int> _signature = [0x1B, 0x4C, 0x75, 0x61];

class _BHeader {
  late final _Version version;
  late final _LHeader lheader;
  late final _BIntegerType integer;
  late final _BSizeTType sizeT;
  late final _LBooleanType bool;
  late final _LNumberType? number;
  late final _LNumberType? linteger;
  late final _LNumberType? lfloat;
  late final _LStringType string;
  late final _LConstantType constant;
  late final _LLocalType local;
  late final _LUpvalueType upvalue;
  late final _LFunctionType function;
  late final _CodeExtract extractor;

  late final _LFunction main;

  _BHeader(_ByteReader buffer) {
    for (var i = 0; i < _signature.length; i++) {
      if (buffer.get() != _signature[i]) {
        throw StateError(
          'The input file does not have the signature of a valid Lua file.',
        );
      }
    }
    final versionNumber = buffer.get() & 0xFF;
    switch (versionNumber) {
      case 0x50:
        version = _Version.lua50;
        break;
      case 0x51:
        version = _Version.lua51;
        break;
      case 0x52:
        version = _Version.lua52;
        break;
      case 0x53:
        version = _Version.lua53;
        break;
      default:
        final major = versionNumber >> 4;
        final minor = versionNumber & 0x0F;
        throw StateError(
          "The input chunk's Lua version is $major.$minor; unluac can only handle Lua 5.0 - Lua 5.3.",
        );
    }
    lheader = version.getLHeaderType().parse(buffer, this);
    integer = lheader.integer;
    sizeT = lheader.sizeT;
    bool = lheader.bool;
    number = lheader.number;
    linteger = lheader.linteger;
    lfloat = lheader.lfloat;
    string = lheader.string;
    constant = lheader.constant;
    local = lheader.local;
    upvalue = lheader.upvalue;
    function = lheader.function;
    extractor = lheader.extractor;

    int upvalues = -1;
    if (versionNumber >= 0x53) {
      upvalues = buffer.get() & 0xFF;
    }
    main = function.parse(buffer, this);
    if (upvalues >= 0) {
      if (main.numUpvalues != upvalues) {
        throw StateError(
          'The main chunk has the wrong number of upvalues: ${main.numUpvalues} ($upvalues expected)',
        );
      }
    }
    if (main.numUpvalues >= 1 &&
        versionNumber >= 0x52 &&
        (main.upvalues[0].name == null || main.upvalues[0].name!.isEmpty)) {
      main.upvalues[0].name = '_ENV';
    }
  }
}

/// A parsed integer value from the bytecode stream. Sizes from 8 bytes on are
/// read as BigInt, because an `int` holds only 53 bits in the browser.
class _BInteger extends _BObject {
  final BigInt? _big;
  final int _n;

  _BInteger(int n) : _big = null, _n = n;

  _BInteger.big(BigInt big) : _big = big, _n = 0;

  int asInt() {
    if (_big == null) {
      return _n;
    }
    final big = _big;
    if (big.bitLength > 52) {
      throw StateError(
        'The size of an integer is outside the range that unluac can handle.',
      );
    }
    return big.toInt();
  }
}

class _BIntegerType extends _BObjectType<_BInteger> {
  final int intSize;

  _BIntegerType(this.intSize);

  _BInteger rawParse(_ByteReader buffer, _BHeader header) {
    switch (intSize) {
      case 0:
        return _BInteger(0);
      case 1:
        return _BInteger(buffer.get());
      case 2:
        return _BInteger(buffer.getShort());
      case 4:
        return _BInteger(buffer.getInt());
      case 8:
        return _BInteger.big(buffer.getLong());
      default:
        final bytes = Uint8List(intSize);
        int start = 0;
        int delta = 1;
        if (buffer.order == Endian.little) {
          start = intSize - 1;
          delta = -1;
        }
        for (var i = start; i >= 0 && i < intSize; i += delta) {
          bytes[i] = buffer.get() & 0xFF;
        }
        // Interpret as a big-endian two's complement value of `intSize` bytes.
        var value = BigInt.zero;
        for (final b in bytes) {
          value = (value << 8) | BigInt.from(b);
        }
        if (bytes.isNotEmpty && (bytes[0] & 0x80) != 0) {
          value -= BigInt.one << (intSize * 8);
        }
        return _BInteger.big(value);
    }
  }

  @override
  _BInteger parse(_ByteReader buffer, _BHeader header) {
    return rawParse(buffer, header);
  }
}

class _BList<T extends _BObject> extends _BObject {
  final int length;
  final List<T> values;

  _BList(this.length, this.values);

  T get(int index) => values[index];

  List<T> asList() => values;
}

/// Marker base class for all objects parsed straight out of the bytecode
/// stream (mirrors unluac.parse.BObject).
abstract class _BObject {}

abstract class _BObjectType<T extends _BObject> {
  T parse(_ByteReader buffer, _BHeader header);

  _BList<T> parseList(_ByteReader buffer, _BHeader header) {
    final length = header.integer.parse(buffer, header).asInt();
    final values = <T>[];
    for (var i = 0; i < length; i++) {
      values.add(parse(buffer, header));
    }
    return _BList<T>(length, values);
  }
}

class _BSizeT extends _BInteger {
  _BSizeT(super.n);
}

class _BSizeTType extends _BObjectType<_BSizeT> {
  final int sizeTSize;
  late final _BIntegerType _integerType;

  _BSizeTType(this.sizeTSize) {
    _integerType = _BIntegerType(sizeTSize);
  }

  @override
  _BSizeT parse(_ByteReader buffer, _BHeader header) {
    final raw = _integerType.rawParse(buffer, header);
    return _BSizeT(raw.asInt());
  }
}

/// Replacement for Java's java.nio.ByteBuffer, tailored to what BHeader and
/// friends need: a cursor, configurable endianness, primitive reads, and a
/// single mark/reset pair (used once, by the Lua 5.0 header sniffer).
class _ByteReader {
  final ByteData _data;
  final Uint8List _bytes;
  int _pos = 0;
  int _mark = 0;
  Endian order = Endian.big;

  _ByteReader(Uint8List bytes)
    : _bytes = bytes,
      _data = ByteData.sublistView(bytes);

  int get position => _pos;

  bool get hasRemaining => _pos < _bytes.length;

  /// Moves on by [count] bytes and returns where they start. A web build may
  /// not check list bounds, so the end of the data is checked here.
  int _take(int count) {
    if (count < 0 || count > _bytes.length - _pos) {
      throw StateError('The input chunk ends too early.');
    }
    final start = _pos;
    _pos += count;
    return start;
  }

  /// Reads one signed byte, exactly like ByteBuffer.get().
  int get() => _data.getInt8(_take(1));

  int getShort() => _data.getInt16(_take(2), order);

  int getInt() => _data.getInt32(_take(4), order);

  /// Reads a 4-byte word as an unsigned value in [0, 2^32). Lua instruction
  /// words are treated as unsigned bit patterns throughout this port.
  int getUint32() => _data.getUint32(_take(4), order);

  /// Reads 8 bytes. `getInt64` does not exist in the browser.
  BigInt getLong() {
    final start = _take(8);
    final little = order == Endian.little;
    final high = _data.getInt32(little ? start + 4 : start, order);
    final low = _data.getUint32(little ? start : start + 4, order);
    return BigInt.from(high) * BigInt.from(0x100000000) + BigInt.from(low);
  }

  double getFloat() => _data.getFloat32(_take(4), order);

  double getDouble() => _data.getFloat64(_take(8), order);

  List<int> getBytes(int count) {
    final start = _take(count);
    return _bytes.sublist(start, start + count);
  }

  void mark() {
    _mark = _pos;
  }

  void reset() {
    _pos = _mark;
  }
}

class _LBoolean extends _LObject {
  static final _LBoolean ltrue = _LBoolean._(true);
  static final _LBoolean lfalse = _LBoolean._(false);

  final bool value;

  _LBoolean._(this.value);

  @override
  String toString() => value.toString();
}

class _LBooleanType extends _BObjectType<_LBoolean> {
  @override
  _LBoolean parse(_ByteReader buffer, _BHeader header) {
    final value = buffer.get();
    if ((value & 0xFFFFFFFE) != 0) {
      throw StateError('Invalid boolean constant value: $value');
    }
    return value == 0 ? _LBoolean.lfalse : _LBoolean.ltrue;
  }
}

abstract class _LConstantType extends _BObjectType<_LObject> {
  _LConstantType._();

  factory _LConstantType.type50() = _LConstantType50;
  factory _LConstantType.type53() = _LConstantType53;
}

class _LConstantType50 extends _LConstantType {
  _LConstantType50() : super._();

  @override
  _LObject parse(_ByteReader buffer, _BHeader header) {
    final type = buffer.get() & 0xFF;
    switch (type) {
      case 0:
        return _LNil.nil;
      case 1:
        return header.bool.parse(buffer, header);
      case 3:
        return header.number!.parse(buffer, header);
      case 4:
        return header.string.parse(buffer, header);
      default:
        throw StateError('Illegal constant type: $type');
    }
  }
}

class _LConstantType53 extends _LConstantType {
  _LConstantType53() : super._();

  @override
  _LObject parse(_ByteReader buffer, _BHeader header) {
    final type = buffer.get() & 0xFF;
    switch (type) {
      case 0:
        return _LNil.nil;
      case 1:
        return header.bool.parse(buffer, header);
      case 3:
        return header.lfloat!.parse(buffer, header);
      case 0x13:
        return header.linteger!.parse(buffer, header);
      case 4:
      case 0x14:
        return header.string.parse(buffer, header);
      default:
        throw StateError('Illegal constant type: $type');
    }
  }
}

class _LFunction extends _BObject {
  late _BHeader header;
  _LFunction? parent;
  List<int> code;
  List<_LLocal> locals;
  List<_LObject> constants;
  List<_LUpvalue> upvalues;
  List<_LFunction> functions;
  int maximumStackSize;
  int numUpvalues;
  int numParams;
  int vararg;
  bool stripped = false;

  _LFunction(
    this.code,
    this.locals,
    this.constants,
    this.upvalues,
    this.functions,
    this.maximumStackSize,
    this.numUpvalues,
    this.numParams,
    this.vararg,
  );
}

class _ParseStateLFunction {
  _LString? name;
  int lineBegin = 0;
  int lineEnd = 0;
  int lenUpvalues = 0;
  int lenParameter = 0;
  int vararg = 0;
  int maximumStackSize = 0;
  int length = 0;
  List<int> code = const [];
  _BList<_LObject>? constants;
  _BList<_LFunction>? functions;
  _BList<_BInteger>? lines;
  _BList<_LLocal>? locals;
  List<_LUpvalue> upvalues = const [];
}

class _LFunctionType extends _BObjectType<_LFunction> {
  static final _LFunctionType type50 = _LFunctionType50();
  static final _LFunctionType type51 = _LFunctionType._();
  static final _LFunctionType type52 = _LFunctionType52();
  static final _LFunctionType type53 = _LFunctionType53();

  _LFunctionType._();

  @override
  _LFunction parse(_ByteReader buffer, _BHeader header) {
    final s = _ParseStateLFunction();
    parseMain(buffer, header, s);
    final lfunc = _LFunction(
      s.code,
      s.locals!.asList(),
      s.constants!.asList(),
      s.upvalues,
      s.functions!.asList(),
      s.maximumStackSize,
      s.lenUpvalues,
      s.lenParameter,
      s.vararg,
    );
    lfunc.header = header;
    for (final child in lfunc.functions) {
      child.parent = lfunc;
    }
    if (s.lines!.length == 0 && s.locals!.length == 0) {
      lfunc.stripped = true;
    }
    return lfunc;
  }

  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.name = header.string.parse(buffer, header);
    s.lineBegin = header.integer.parse(buffer, header).asInt();
    s.lineEnd = header.integer.parse(buffer, header).asInt();
    s.lenUpvalues = buffer.get() & 0xFF;
    s.lenParameter = buffer.get() & 0xFF;
    s.vararg = buffer.get() & 0xFF;
    s.maximumStackSize = buffer.get() & 0xFF;
    parseCode(buffer, header, s);
    parseConstants(buffer, header, s);
    parseUpvalues(buffer, header, s);
    parseDebug(buffer, header, s);
  }

  void parseCode(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.length = header.integer.parse(buffer, header).asInt();
    s.code = List<int>.generate(s.length, (_) => buffer.getUint32());
  }

  void parseConstants(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLFunction s,
  ) {
    s.constants = header.constant.parseList(buffer, header);
    s.functions = header.function.parseList(buffer, header);
  }

  void parseDebug(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.lines = header.integer.parseList(buffer, header);
    s.locals = header.local.parseList(buffer, header);
    final upvalueNames = header.string.parseList(buffer, header);
    for (var i = 0; i < upvalueNames.length; i++) {
      s.upvalues[i].name = upvalueNames.get(i).deref();
    }
  }

  void parseUpvalues(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLFunction s,
  ) {
    s.upvalues = List<_LUpvalue>.generate(s.lenUpvalues, (_) => _LUpvalue());
  }
}

class _LFunctionType52 extends _LFunctionType {
  _LFunctionType52() : super._();

  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.lineBegin = header.integer.parse(buffer, header).asInt();
    s.lineEnd = header.integer.parse(buffer, header).asInt();
    s.lenParameter = buffer.get() & 0xFF;
    s.vararg = buffer.get() & 0xFF;
    s.maximumStackSize = buffer.get() & 0xFF;
    parseCode(buffer, header, s);
    parseConstants(buffer, header, s);
    parseUpvalues(buffer, header, s);
    parseDebug(buffer, header, s);
  }

  @override
  void parseDebug(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.name = header.string.parse(buffer, header);
    super.parseDebug(buffer, header, s);
  }

  @override
  void parseUpvalues(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLFunction s,
  ) {
    final upvalues = header.upvalue.parseList(buffer, header);
    s.lenUpvalues = upvalues.length;
    s.upvalues = upvalues.asList();
  }
}

class _LFunctionType53 extends _LFunctionType {
  _LFunctionType53() : super._();

  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.name = header.string.parse(buffer, header);
    s.lineBegin = header.integer.parse(buffer, header).asInt();
    s.lineEnd = header.integer.parse(buffer, header).asInt();
    s.lenParameter = buffer.get() & 0xFF;
    s.vararg = buffer.get() & 0xFF;
    s.maximumStackSize = buffer.get() & 0xFF;
    parseCode(buffer, header, s);
    s.constants = header.constant.parseList(buffer, header);
    parseUpvalues(buffer, header, s);
    s.functions = header.function.parseList(buffer, header);
    parseDebug(buffer, header, s);
  }

  @override
  void parseUpvalues(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLFunction s,
  ) {
    final upvalues = header.upvalue.parseList(buffer, header);
    s.lenUpvalues = upvalues.length;
    s.upvalues = upvalues.asList();
  }
}

class _LFunctionType50 extends _LFunctionType {
  _LFunctionType50() : super._();

  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLFunction s) {
    s.name = header.string.parse(buffer, header);
    s.lineBegin = header.integer.parse(buffer, header).asInt();
    s.lineEnd = 0;
    s.lenUpvalues = buffer.get() & 0xFF;
    s.upvalues = List<_LUpvalue>.generate(s.lenUpvalues, (_) => _LUpvalue());
    s.lenParameter = buffer.get() & 0xFF;
    s.vararg = buffer.get() & 0xFF;
    s.maximumStackSize = buffer.get() & 0xFF;
    parseDebug(buffer, header, s);
    parseConstants(buffer, header, s);
    parseCode(buffer, header, s);
  }

  @override
  void parseUpvalues(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLFunction s,
  ) {
    final upvalues = header.upvalue.parseList(buffer, header);
    s.lenUpvalues = upvalues.length;
    s.upvalues = upvalues.asList();
  }
}

class _LHeader extends _BObject {
  final int format;
  final _BIntegerType integer;
  final _BSizeTType sizeT;
  final _LBooleanType bool;
  final _LNumberType? number;
  final _LNumberType? linteger;
  final _LNumberType? lfloat;
  final _LStringType string;
  final _LConstantType constant;
  final _LLocalType local;
  final _LUpvalueType upvalue;
  final _LFunctionType function;
  final _CodeExtract extractor;

  _LHeader(
    this.format,
    this.integer,
    this.sizeT,
    this.bool,
    this.number,
    this.linteger,
    this.lfloat,
    this.string,
    this.constant,
    this.local,
    this.upvalue,
    this.function,
    this.extractor,
  );
}

class _ParseStateLHeader {
  late _BIntegerType integer;
  late _BSizeTType sizeT;
  _LNumberType? number;
  _LNumberType? linteger;
  _LNumberType? lfloat;
  late _LStringType string;
  late _LConstantType constant;
  late _LFunctionType function;
  late _CodeExtract extractor;

  int format = 0;

  int lNumberSize = 0;
  bool lNumberIntegrality = false;

  int lIntegerSize = 0;
  int lFloatSize = 0;
}

abstract class _LHeaderType extends _BObjectType<_LHeader> {
  static final _LHeaderType type50 = _LHeaderType50();
  static final _LHeaderType type51 = _LHeaderType51();
  static final _LHeaderType type52 = _LHeaderType52();
  static final _LHeaderType type53 = _LHeaderType53();

  static const List<int> _luacTail = [0x19, 0x93, 0x0D, 0x0A, 0x1A, 0x0A];

  @override
  _LHeader parse(_ByteReader buffer, _BHeader header) {
    final s = _ParseStateLHeader();
    parseMain(buffer, header, s);
    final bool = _LBooleanType();
    final local = _LLocalType();
    final upvalue = _LUpvalueType();
    return _LHeader(
      s.format,
      s.integer,
      s.sizeT,
      bool,
      s.number,
      s.linteger,
      s.lfloat,
      s.string,
      s.constant,
      local,
      upvalue,
      s.function,
      s.extractor,
    );
  }

  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLHeader s);

  void parseFormat(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    final format = buffer.get() & 0xFF;
    if (format != 0) {
      throw StateError(
        'The input chunk reports a non-standard lua format: $format',
      );
    }
    s.format = format;
  }

  void parseEndianness(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final endianness = buffer.get() & 0xFF;
    switch (endianness) {
      case 0:
        buffer.order = Endian.big;
        break;
      case 1:
        buffer.order = Endian.little;
        break;
      default:
        throw StateError(
          'The input chunk reports an invalid endianness: $endianness',
        );
    }
  }

  void parseIntSize(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    final intSize = buffer.get() & 0xFF;
    s.integer = _BIntegerType(intSize);
  }

  void parseSizeTSize(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final sizeTSize = buffer.get() & 0xFF;
    s.sizeT = _BSizeTType(sizeTSize);
  }

  void parseInstructionSize(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final instructionSize = buffer.get() & 0xFF;
    if (instructionSize != 4) {
      throw StateError(
        'The input chunk reports an unsupported instruction size: $instructionSize bytes',
      );
    }
  }

  void parseNumberSize(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    s.lNumberSize = buffer.get() & 0xFF;
  }

  void parseNumberIntegrality(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final code = buffer.get() & 0xFF;
    if (code > 1) {
      throw StateError(
        'The input chunk reports an invalid code for lua number integrality: $code',
      );
    }
    s.lNumberIntegrality = code == 1;
  }

  void parseExtractor(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final sizeOp = buffer.get() & 0xFF;
    final sizeA = buffer.get() & 0xFF;
    final sizeB = buffer.get() & 0xFF;
    final sizeC = buffer.get() & 0xFF;
    s.extractor = _Code50(sizeOp, sizeA, sizeB, sizeC);
  }

  void parseTail(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    for (var i = 0; i < _luacTail.length; i++) {
      if ((buffer.get() & 0xFF) != _luacTail[i]) {
        throw StateError(
          'The input file does not have the header tail of a valid Lua file (it may be corrupted).',
        );
      }
    }
  }
}

class _LHeaderType50 extends _LHeaderType {
  static const double _testNumber = 3.14159265358979323846E7;

  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    s.format = 0;
    parseEndianness(buffer, header, s);
    parseIntSize(buffer, header, s);
    parseSizeTSize(buffer, header, s);
    parseInstructionSize(buffer, header, s);
    parseExtractor(buffer, header, s);
    parseNumberSize(buffer, header, s);
    final lfloat = _LNumberType(s.lNumberSize, false, _NumberMode.modeNumber);
    final linteger = _LNumberType(s.lNumberSize, true, _NumberMode.modeNumber);
    buffer.mark();
    final floatcheck = lfloat.parse(buffer, header).value();
    buffer.reset();
    final intcheck = linteger.parse(buffer, header).value();
    if (floatcheck == lfloat.convert(_testNumber)) {
      s.number = lfloat;
    } else if (intcheck == linteger.convert(_testNumber)) {
      s.number = linteger;
    } else {
      throw StateError(
        'The input chunk is using an unrecognized number format: $intcheck',
      );
    }
    s.function = _LFunctionType.type50;
    s.string = _LStringType.type50();
    s.constant = _LConstantType.type50();
  }
}

class _LHeaderType51 extends _LHeaderType {
  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    parseFormat(buffer, header, s);
    parseEndianness(buffer, header, s);
    parseIntSize(buffer, header, s);
    parseSizeTSize(buffer, header, s);
    parseInstructionSize(buffer, header, s);
    parseNumberSize(buffer, header, s);
    parseNumberIntegrality(buffer, header, s);
    s.number = _LNumberType(
      s.lNumberSize,
      s.lNumberIntegrality,
      _NumberMode.modeNumber,
    );
    s.function = _LFunctionType.type51;
    s.string = _LStringType.type50();
    s.constant = _LConstantType.type50();
    s.extractor = _Code.code51;
  }
}

class _LHeaderType52 extends _LHeaderType {
  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    parseFormat(buffer, header, s);
    parseEndianness(buffer, header, s);
    parseIntSize(buffer, header, s);
    parseSizeTSize(buffer, header, s);
    parseInstructionSize(buffer, header, s);
    parseNumberSize(buffer, header, s);
    parseNumberIntegrality(buffer, header, s);
    parseTail(buffer, header, s);
    s.number = _LNumberType(
      s.lNumberSize,
      s.lNumberIntegrality,
      _NumberMode.modeNumber,
    );
    s.function = _LFunctionType.type52;
    s.string = _LStringType.type50();
    s.constant = _LConstantType.type50();
    s.extractor = _Code.code51;
  }
}

class _LHeaderType53 extends _LHeaderType {
  void parseIntegerSize(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    final lIntegerSize = buffer.get() & 0xFF;
    if (lIntegerSize < 2) {
      throw StateError(
        'The input chunk reports an integer size that is too small: $lIntegerSize',
      );
    }
    s.lIntegerSize = lIntegerSize;
  }

  void parseFloatSize(
    _ByteReader buffer,
    _BHeader header,
    _ParseStateLHeader s,
  ) {
    s.lFloatSize = buffer.get() & 0xFF;
  }

  @override
  void parseMain(_ByteReader buffer, _BHeader header, _ParseStateLHeader s) {
    parseFormat(buffer, header, s);
    parseTail(buffer, header, s);
    parseIntSize(buffer, header, s);
    parseSizeTSize(buffer, header, s);
    parseInstructionSize(buffer, header, s);
    parseIntegerSize(buffer, header, s);
    parseFloatSize(buffer, header, s);
    final endianness = List<int>.generate(
      s.lIntegerSize,
      (_) => buffer.get() & 0xFF,
    );
    if (endianness[0] == 0x78 && endianness[1] == 0x56) {
      buffer.order = Endian.little;
    } else if (endianness[s.lIntegerSize - 1] == 0x78 &&
        endianness[s.lIntegerSize - 2] == 0x56) {
      buffer.order = Endian.big;
    } else {
      throw StateError(
        'The input chunk reports an invalid endianness: $endianness',
      );
    }
    s.linteger = _LNumberType(s.lIntegerSize, true, _NumberMode.modeInteger);
    s.lfloat = _LNumberType(s.lFloatSize, false, _NumberMode.modeFloat);
    s.function = _LFunctionType.type53;
    s.string = _LStringType.type53();
    s.constant = _LConstantType.type53();
    s.extractor = _Code.code51;
    final floatcheck = s.lfloat!.parse(buffer, header).value();
    if (floatcheck != s.lfloat!.convert(370.5)) {
      throw StateError(
        'The input chunk is using an unrecognized floating point format: $floatcheck',
      );
    }
  }
}

class _LLocal extends _BObject {
  final _LString name;
  final int start;
  final int end;

  /// Used by the decompiler for annotation.
  bool forLoop = false;

  _LLocal(this.name, this.start, this.end);

  @override
  String toString() => name.deref();
}

class _LLocalType extends _BObjectType<_LLocal> {
  @override
  _LLocal parse(_ByteReader buffer, _BHeader header) {
    final name = header.string.parse(buffer, header);
    final start = header.integer.parse(buffer, header).asInt();
    final end = header.integer.parse(buffer, header).asInt();
    return _LLocal(name, start, end);
  }
}

class _LNil extends _LObject {
  static final _LNil nil = _LNil._();

  _LNil._();
}

abstract class _LNumber extends _LObject {
  static _LNumber makeInteger(int number) => _LIntNumber(number);

  double value();
}

class _LFloatNumber extends _LNumber {
  final double number; // stored at float precision by the reader
  final _NumberMode mode;

  _LFloatNumber(this.number, this.mode);

  @override
  String toString() {
    if (mode == _NumberMode.modeNumber && _isWhole(number)) {
      return number == 0 ? '0' : number.toStringAsFixed(0);
    }
    return _formatDouble(number);
  }

  @override
  double value() => number;
}

class _LDoubleNumber extends _LNumber {
  final double number;
  final _NumberMode mode;

  _LDoubleNumber(this.number, this.mode);

  @override
  String toString() {
    if (mode == _NumberMode.modeNumber && _isWhole(number)) {
      return number == 0 ? '0' : number.toStringAsFixed(0);
    }
    return _formatDouble(number);
  }

  @override
  double value() => number;
}

class _LIntNumber extends _LNumber {
  final int number;

  _LIntNumber(this.number);

  @override
  String toString() => number.toString();

  @override
  double value() => number.toDouble();
}

class _LLongNumber extends _LNumber {
  final BigInt number;

  _LLongNumber(this.number);

  @override
  String toString() => number.toString();

  @override
  double value() => number.toDouble();
}

/// Whether [number] has no fraction and fits into 64 bits, as the original
/// checks with `Math.round`. Anything else keeps its exponent.
bool _isWhole(double number) =>
    number.abs() < 9223372036854775808.0 && number == number.truncateToDouble();

/// Approximates Java's Double.toString/Float.toString formatting closely
/// enough for decompiled source (Lua just needs a value that reads back the
/// same number; exact digit-for-digit fidelity with Java isn't required).
String _formatDouble(double value) {
  if (value.isNaN) return '(0/0)';
  if (value.isInfinite) return value > 0 ? '(1/0)' : '(-1/0)';
  if (value == 0) return (1 / value < 0) ? '-0.0' : '0.0';
  final abs = value.abs();
  if (abs >= 1e-3 && abs < 1e7) {
    final s = value.toString();
    return s.contains('.') ? s : '$s.0';
  }
  // Scientific notation, matching java.lang.Double.toString's "E" form
  // (uppercase E, no leading '+', no zero-padded exponent). Dart's own
  // double.toString() already produces the correct shortest round-trip
  // digit string (just in a different layout/threshold), so digits are
  // extracted from that rather than reconstructed via log10/pow, which
  // loses precision for 16-17 significant digit values.
  final digits = _significantDigits(abs);
  final mantissa = digits.digits.length == 1
      ? digits.digits
      : '${digits.digits[0]}.${digits.digits.substring(1)}';
  final mstr = digits.digits.length == 1 ? '$mantissa.0' : mantissa;
  final sign = value < 0 ? '-' : '';
  return '$sign${mstr}E${digits.exponent}';
}

class _Digits {
  final String digits; // significant digits, no leading/trailing zeros
  final int exponent; // value == 0.d1d2d3... * 10^(exponent+1), i.e. d1.d2d3 * 10^exponent
  _Digits(this.digits, this.exponent);
}

_Digits _significantDigits(double abs) {
  final raw = abs.toString();
  String mantissaPart;
  int exp;
  final eIdx = raw.indexOf('e');
  if (eIdx >= 0) {
    mantissaPart = raw.substring(0, eIdx);
    exp = int.parse(raw.substring(eIdx + 1).replaceFirst('+', ''));
  } else {
    mantissaPart = raw;
    exp = 0;
  }
  final dotIdx = mantissaPart.indexOf('.');
  final intPart = dotIdx >= 0
      ? mantissaPart.substring(0, dotIdx)
      : mantissaPart;
  final fracPart = dotIdx >= 0 ? mantissaPart.substring(dotIdx + 1) : '';
  final allDigits = intPart + fracPart;
  var firstNonZero = allDigits.indexOf(RegExp(r'[1-9]'));
  if (firstNonZero < 0) firstNonZero = allDigits.length - 1;
  exp += intPart.length - 1 - firstNonZero;
  var digits = allDigits.substring(firstNonZero);
  digits = digits.replaceFirst(RegExp(r'0+$'), '');
  if (digits.isEmpty) digits = '0';
  return _Digits(digits, exp);
}

/// Parser/config for LNumber values (mirrors unluac's LNumberType).
class _LNumberType extends _BObjectType<_LNumber> {
  final int size;
  final bool integral;
  final _NumberMode mode;

  _LNumberType(this.size, this.integral, this.mode) {
    if (!(size == 4 || size == 8)) {
      throw StateError(
        'The input chunk has an unsupported Lua number size: $size',
      );
    }
  }

  double convert(double number) {
    if (integral) {
      switch (size) {
        case 4:
          return number.truncate().toSigned(32).toDouble();
        case 8:
          return number.truncate().toSigned(64).toDouble();
      }
    } else {
      switch (size) {
        case 4:
          // Round-trip through 32-bit float precision.
          return _toFloat32(number);
        case 8:
          return number;
      }
    }
    throw StateError('The input chunk has an unsupported Lua number format');
  }

  @override
  _LNumber parse(_ByteReader buffer, _BHeader header) {
    _LNumber? value;
    if (integral) {
      switch (size) {
        case 4:
          value = _LIntNumber(buffer.getInt());
          break;
        case 8:
          value = _LLongNumber(buffer.getLong());
          break;
      }
    } else {
      switch (size) {
        case 4:
          value = _LFloatNumber(buffer.getFloat(), mode);
          break;
        case 8:
          value = _LDoubleNumber(buffer.getDouble(), mode);
          break;
      }
    }
    if (value == null) {
      throw StateError('The input chunk has an unsupported Lua number format');
    }
    return value;
  }
}

double _toFloat32(double value) {
  final bd = ByteData(4);
  bd.setFloat32(0, value);
  return bd.getFloat32(0);
}

enum _NumberMode {
  modeNumber, // Lua 5.0 - 5.2: numbers can represent integers or floats
  modeFloat, // Lua 5.3 floats
  modeInteger, // Lua 5.3 integers
}

abstract class _LObject extends _BObject {
  String deref() {
    throw StateError('LObject.deref() not supported on this type');
  }
}

class _LString extends _LObject {
  final int size;
  final String value;

  _LString(this.size, String value)
    : value = value.isEmpty ? '' : value.substring(0, value.length - 1);

  @override
  String deref() => value;

  @override
  String toString() => '"$value"';
}

abstract class _LStringType extends _BObjectType<_LString> {
  _LStringType._();

  factory _LStringType.type50() = _LStringType50;
  factory _LStringType.type53() = _LStringType53;
}

class _LStringType50 extends _LStringType {
  _LStringType50() : super._();

  @override
  _LString parse(_ByteReader buffer, _BHeader header) {
    final size = header.sizeT.parse(buffer, header).asInt();
    final s = String.fromCharCodes(buffer.getBytes(size));
    return _LString(size, s);
  }
}

class _LStringType53 extends _LStringType {
  _LStringType53() : super._();

  @override
  _LString parse(_ByteReader buffer, _BHeader header) {
    int size = buffer.get() & 0xFF;
    if (size == 0xFF) {
      size = header.sizeT.parse(buffer, header).asInt();
    }
    // `size` counts one more than the bytes actually stored (matching
    // Lua's convention of length+1, with 0 meaning empty); the first
    // "tick" of the original iteration is a no-op, so size-1 bytes follow.
    final bytes = [if (size > 0) ...buffer.getBytes(size - 1), 0];
    final s = String.fromCharCodes(bytes);
    return _LString(size, s);
  }
}

class _LUpvalue extends _BObject {
  bool instack = false;
  int idx = 0;
  String? name;
}

class _LUpvalueType extends _BObjectType<_LUpvalue> {
  @override
  _LUpvalue parse(_ByteReader buffer, _BHeader header) {
    final upvalue = _LUpvalue();
    upvalue.instack = buffer.get() != 0;
    upvalue.idx = buffer.get() & 0xFF;
    return upvalue;
  }
}
