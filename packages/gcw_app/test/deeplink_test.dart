import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/deeplink.dart';

void main() {
  test('Tool-Pfad mit Mitglied und Feldern', () {
    final target = parseToolLink(
      Uri.parse(
        'https://gcwizard.net/tool/number_sequences/fibonacci?index=10',
      ),
    );
    expect(target, isNotNull);
    expect(target!.toolId, 'number_sequences');
    expect(target.member, 'fibonacci');
    expect(target.values['index'], '10');
    expect(target.values['member'], 'fibonacci');
  });

  test('Query-Variante', () {
    final target = parseToolLink(
      Uri.parse(
        'https://gcwizard.net/tool/number_sequences?member=primes&index=4',
      ),
    );
    expect(target!.member, 'primes');
    expect(target.values['index'], '4');
  });

  test('Hash-Link der alten App', () {
    final target = parseToolLink(
      Uri.parse('https://gcwizard.net/#/rot13?input=Hello%20World'),
    );
    expect(target!.toolId, 'rot13');
    expect(target.values, {'input': 'Hello World'});
    for (final url in ['/#/', '/#', '/#/?', '/#abc']) {
      expect(parseToolLink(Uri.parse('https://gcwizard.net$url')), isNull);
    }
  });

  test('kein Tool-Pfad', () {
    expect(parseToolLink(Uri.parse('https://gcwizard.net/about')), isNull);
  });
}
