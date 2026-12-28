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

  test('lokale Parameter sind keine Felder (NAV-007)', () {
    final target = parseToolLink(
      Uri.parse('/tool/divide?_tab=t1&_resume=1&numerator=6'),
    );
    expect(target!.values, {'numerator': '6'});
  });

  test('toolLocation und parseToolLink passen zusammen', () {
    final location = toolLocation(
      'number_sequences',
      values: const {'member': 'fibonacci', 'index': 10, 'x': 'a&b c'},
      tabId: 't1',
    );
    expect(location.path, '/tool/number_sequences/fibonacci');
    final target = parseToolLink(location)!;
    expect(target.toolId, 'number_sequences');
    expect(target.values, {'member': 'fibonacci', 'index': '10', 'x': 'a&b c'});
    expect('${toolLocation('divide')}', '/tool/divide');
  });

  test('kein Tool-Pfad', () {
    expect(parseToolLink(Uri.parse('https://gcwizard.net/about')), isNull);
  });
}
