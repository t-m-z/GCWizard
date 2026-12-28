// QR-Codes (NAV-032).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

const _finder = [
  '#######',
  '#.....#',
  '#.###.#',
  '#.###.#',
  '#.###.#',
  '#.....#',
  '#######',
];

List<String> _corner(List<List<bool>> qr, int top, int left) => [
  for (var y = top; y < top + 7; y++)
    [for (var x = left; x < left + 7; x++) qr[y][x] ? '#' : '.'].join(),
];

void main() {
  test('quadratisch, mit den drei Suchmustern', () {
    final qr = qrModules('https://gcwizard.net/tool/divide');
    final size = qr.length;
    expect(size, 25); // Version 2: 32 Bytes bei Stufe L
    expect(qr.every((row) => row.length == size), isTrue);
    expect(_corner(qr, 0, 0), _finder);
    expect(_corner(qr, 0, size - 7), _finder);
    expect(_corner(qr, size - 7, 0), _finder);
  });

  test('anderer Text, anderer Code', () {
    expect(qrModules('abc'), qrModules('abc'));
    expect(qrModules('abc'), isNot(qrModules('abd')));
  });

  test('der längste Teilen-Link passt, zu viel wirft', () {
    expect(qrModules('x' * qrMaxBytes), isNotEmpty);
    expect(() => qrModules('x' * 2954), throwsArgumentError);
  });
}
