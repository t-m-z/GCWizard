import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/deeplink.dart';

void main() {
  test('Tool-Pfad mit Mitglied und Feldern', () {
    final target = parseToolLink(
      Uri.parse(
        'https://gcwizard.net/tool/numbersequence_nth/fibonacci?position=10',
      ),
    );
    expect(target, isNotNull);
    expect(target!.toolId, 'numbersequence_nth');
    expect(target.member, 'fibonacci');
    expect(target.values['position'], '10');
    expect(target.values['member'], 'fibonacci');
  });

  test('Query-Variante', () {
    final target = parseToolLink(
      Uri.parse(
        'https://gcwizard.net/tool/numbersequence_nth?member=primes&position=4',
      ),
    );
    expect(target!.member, 'primes');
    expect(target.values['position'], '4');
  });

  test('lokale Parameter sind keine Felder (NAV-007)', () {
    final target = parseToolLink(
      Uri.parse('/tool/divide?_tab=t1&_resume=1&numerator=6'),
    );
    expect(target!.values, {'numerator': '6'});
  });

  test('toolLocation und parseToolLink passen zusammen', () {
    final location = toolLocation(
      'numbersequence_nth',
      values: const {'member': 'fibonacci', 'position': 10, 'x': 'a&b c'},
      tabId: 't1',
    );
    expect(location.path, '/tool/numbersequence_nth/fibonacci');
    final target = parseToolLink(location)!;
    expect(target.toolId, 'numbersequence_nth');
    expect(target.values, {
      'member': 'fibonacci',
      'position': '10',
      'x': 'a&b c',
    });
    expect('${toolLocation('divide')}', '/tool/divide');
  });

  test('kein Tool-Pfad', () {
    expect(parseToolLink(Uri.parse('https://gcwizard.net/about')), isNull);
  });
}
