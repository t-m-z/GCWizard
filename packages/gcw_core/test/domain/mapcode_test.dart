import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

/// MapCode: Beispiele aus dem Referenzcode der Mapcode Foundation, wie sie auch
/// die alte App prüft.
void main() {
  final mapcode = coordinateFormatByKey('coords_mapcode')!;

  Coordinate? read(String text) =>
      mapcode.parse(text, mapcode.options(), whole: true);

  String write(double lat, double lon, String subtype) => mapcode.format(
    Coordinate(lat, lon),
    mapcode.options('coords_mapcode_$subtype'),
  );

  test('Referenzwerte lesen und schreiben', () {
    for (final (code, lat, lon) in const <(String, double, double)>[
      ('ZH0H0.H1HG', 90, 0),
      ('MAC 12.XX', 22.123545, 113.530764500),
      ('GMB D00.XX', 13.511594, -16.553913750),
      ('BDI Y00.XX', -2.599486, 30.038890000),
      ('NLD P12.XXX', 51.9964325, 4.943125000),
      ('BIH C12.XXX', 44.393371, 16.087234000),
      ('PAN 500.XX', 9.479524, -82.554831500),
      ('AZE K12.XXX', 40.951619, 48.905678000),
      ('KOR 012.XXX', 38.579595, 126.958994500),
      ('LBR M00.XX', 4.660515, -8.281278875),
      ('PRK 80.XXX', 39.979304, 127.386137625),
      ('TJK 71.XXXX', 38.238703, 72.094365500),
      ('SEN Z00.XX', 12.484364, -16.569302000),
      ('UGA LK0.00', 3.397804, 30.937673125),
      ('PHL 0123.XX', 7.01358, 125.466405000),
      ('VNM 500.XX', 16.506424, 107.551025875),
      ('PRY J00.XX', -25.736376, -56.505186125),
      ('TKM D00.XX', 37.337824, 62.305324500),
      ('BWA B123.XX', -23.91302, 22.550680500),
      ('ZMB 200.XX', -13.121115, 28.355585250),
      ('NAM 100.XX', -17.741976, 15.732772125),
      ('ETH 700.XX', 7.713024, 36.799781375),
      ('NER 123.XXX', 15.4274955, 5.286038500),
      ('IDN 000.XX', -7.206455, 112.660226875),
      ('MX-SON 1123.XX', 31.918771, -114.458483500),
      ('DZA 6123.XXX', 21.5713275, -1.248994000),
      ('IN-HR Z00.XX', 29.553824, 75.407131625),
      ('IN-JH 61.XXXX', 22.425555, 86.432404500),
      ('IN-AP 1123.XX', 17.471409, 83.008848000),
      ('BR-PE 12.XX', -8.0181, -34.929490000),
      ('US-WV J12.XXX', 38.702917, -82.568586500),
      ('US-MS B123.XX', 31.595916, -90.010060500),
      ('US-IA D1.XXXX', 41.085505, -95.979539500),
      ('US-AZ 212.XX', 33.689729, -112.239070000),
      ('CA-SK T00.XX', 54.107614, -108.548186500),
      ('RU-SMO 112.XXX', 55.9146985, 33.532736000),
      ('RU-TA W00.XX', 56.336214, 50.152111625),
      ('RU-SA R00.XX', 62.223034, 117.454966875),
      ('CN-HB D3PT.WV7', 31.16, 112.260000000),
    ]) {
      final point = read(code);
      expect(point, isNotNull, reason: code);
      expect(point!.latitude, closeTo(lat, 1.2e-4), reason: code);
      // Zum Pol hin wird ein Meter in der Länge zu immer mehr Grad.
      if (lat.abs() < 80) {
        expect(point.longitude, closeTo(lon, 2.4e-4), reason: code);
      }
      for (final subtype in ['local', 'international']) {
        final text = write(lat, lon, subtype);
        final back = read(text);
        expect(back, isNotNull, reason: text);
        expect(back!.latitude, closeTo(lat, 1.2e-4), reason: text);
      }
    }
  });

  test('ungültige Codes', () {
    for (final code in const [
      '',
      'NLD 00.00',
      '12345.6789',
      '12345.6789-X',
      'GGG XX.XX',
      'GGG-GG XX.XX',
      'NLDX XX.XX',
      'NLDNLDNLD XX.XX',
      'USAUSA-CA XX.XX',
      'USA-CACA XX.XX',
      'US-CACACA XX.XX',
      'US-US XX00.XX00',
      'US-RU XX00.XX00',
      'CA-CA XX00.XX00',
      'US-GG XX.XX',
      'RU-CA XX.XX',
      'RUS-CA XX.XX',
      'NLD-CA XX.XX',
      'NLD X.XXX',
      'NLD XXXXXX.XX',
      'NLD XXX.X',
      'NLD XXX.XXXXX',
      'NLD XXXXX.XXX',
      'NLD XXXX.XXXX',
      'NLD XXXX',
      'NLD XXXXX',
      'NLD XXX.',
      'NLD .XXX',
      'AAA x234.6789',
      'x234.6789',
      'NLD XXX..XXX',
      'NLD XXX.XX.X',
      'NLD XX.XX-Z',
      'NLD XX.XX-1Z',
      'NLD XX.XX-X-',
      'NLD XX.XX-X-X',
      'NLD XX.XX-123456789',
      'NLD XXX.#XX',
      'NLD XXX.UXX',
      'NLD 123.A45',
      'NLD 123.E45',
      'NLD 123.U45',
      'NLD 123.1UE',
      'NLD 123.1UU',
      'NLD x23.1A0',
      'NLD 1x3.1A0',
      'NLD 12x.1A0',
      'NLD 123.xA0',
      'NLD 123.1U#',
      'NLD ZZ.ZZ',
      'NLD Q000.000',
      'NLD ZZZ.ZZZ',
      'NLD L222.222',
    ]) {
      expect(read(code), isNull, reason: code);
    }
  });
}
