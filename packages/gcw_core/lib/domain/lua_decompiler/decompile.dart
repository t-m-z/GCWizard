/// Turns compiled Lua (5.0 to 5.3) back into source text.
///
/// A port of `unluac` in the version of Hans Wessels
/// (https://github.com/HansWessels/unluac), written in Java and free to use.
/// The names follow the original, so that a later version can be compared.
library;

import 'dart:typed_data';

part 'blocks.dart';
part 'branches.dart';
part 'constants.dart';
part 'decompiler.dart';
part 'expressions.dart';
part 'opcodes.dart';
part 'operations.dart';
part 'output.dart';
part 'parse.dart';
part 'registers.dart';
part 'statements.dart';
part 'targets.dart';
part 'version.dart';

class _StringBufferOutputProvider implements _OutputProvider {
  final StringBuffer buffer = StringBuffer();

  @override
  void printString(String s) => buffer.write(s);

  @override
  void printByte(int b) => buffer.writeCharCode(b & 0xFF);

  @override
  void println() => buffer.writeln();
}

/// Turns compiled Lua (5.0 to 5.3) back into source text.
///
/// Throws a [FormatException] if [bytecode] is no Lua chunk or if it is
/// damaged. Whatever goes wrong inside arrives as this one exception, because
/// damaged code can break any step of the way.
String decompileLua(Uint8List bytecode) {
  _lc = 0;
  _backup = null;
  try {
    final provider = _StringBufferOutputProvider();
    final header = _BHeader(_ByteReader(bytecode));
    final decompiler = _Decompiler(header.main);
    decompiler.decompile();
    decompiler.print(_Output(provider));
    return provider.buffer.toString();
  } on Object catch (error) {
    throw FormatException(error is StateError ? error.message : '$error');
  }
}
