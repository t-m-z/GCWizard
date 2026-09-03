part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

const int interleaveSeed = 226759;
const int _uint32Max = 4294967295;

/// `void interleaveData(jab_data* data)` – in-place Interleaving.
void interleaveData(JabData data) {
  setSeed(interleaveSeed);
  final length = data.length;
  final buf = data.data;
  for (int i = 0; i < length; i++) {
    final pos = (lcg64Temper() / _uint32Max * (length - i)).toInt();
    final tmp = buf[length - 1 - i];
    buf[length - 1 - i] = buf[pos];
    buf[pos] = tmp;
  }
}

/// `void deinterleaveData(jab_data* data)` – in-place Deinterleaving.
void deinterleaveData(JabData data) {
  final length = data.length;
  final index = List<int>.generate(length, (i) => i);

  setSeed(interleaveSeed);
  for (int i = 0; i < length; i++) {
    final pos = (lcg64Temper() / _uint32Max * (length - i)).toInt();
    final tmp = index[length - 1 - i];
    index[length - 1 - i] = index[pos];
    index[pos] = tmp;
  }

  final tmpData = Uint8List.fromList(data.data.sublist(0, length));
  for (int i = 0; i < length; i++) {
    data.data[index[i]] = tmpData[i];
  }
}
