// Ave-Maria-Code. Die alte App hatte dafür keine Tests.
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String mode, String input) async =>
      (await runOk('avemaria', {'mode': mode, 'input': input})).copy;

  test('encode wechselt je Buchstabe zwischen beiden Wörtern', () async {
    expect(
      await run('encode', 'HELLO'),
      'arbiter magnus illustrator immortalis imperator',
    );
    expect(await run('encode', 'AAA'), 'deus clemens deus');
  });

  test('J, V und W stehen als I und U', () async {
    expect(await run('encode', 'ij'), 'iudex sapientissimus');
    expect(await run('encode', 'UVW'), 'auctor misericors auctor');
  });

  test('Leerraum wird zur Wortlücke', () async {
    expect(await run('encode', 'A B'), 'deus   creator');
    expect(await run('encode', 'A  B'), 'deus   creator');
    expect(await run('encode', 'A\nB'), 'deus   creator');
    expect(await run('encode', ' A 1 B '), 'deus   creator');
    expect(await run('encode', 'Ä1!'), '');
  });

  test('decode', () async {
    expect(await run('decode', ''), '');
    expect(
      await run('decode', 'arbiter dominus immortalis illustrator imperator'),
      'HELLO',
    );
    expect(await run('decode', 'Deus,\nCreator'), 'AB');
    expect(await run('decode', 'deus  creator'), 'A B');
    expect(await run('decode', 'deus foo creator'), 'A B');
  });

  test('hin und zurück', () async {
    const text = 'THE QUICK BROWN FOX';
    final code = await run('encode', text);
    expect(await run('decode', code!), 'THE QUICK BROUN FOX');
  });
}
