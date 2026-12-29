// Verschleierte Texte und Hashwerte aus Wherigo-Cartridges. Mit der alten App
// verglichen; Umlaute und Steuerzeichen zählen hier wie in Lua als Bytes.
import 'package:gcw_core/domain/wherigo/earwigo.dart';
import 'package:gcw_core/domain/wherigo/urwigo.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  group('Earwigo', () {
    // Aus den Tests der alten App.
    const gsub = {
      'Leider falsch...': 'CUXRRd PRbhQUxwv',
      'Probier es weiter...': 'GhdPVQc Vi kRUeOi10z',
      ' Soehne - Die Ofenbauer von Auschwitz':
          ' IdSUZP 3 6WR ~PVdQOhQc mec 1gdMYmXhm',
    };
    const wwb = {
      'Schrein zu Ehren des Hl. Hubertus.':
          'bms3rw2 84 Qu5t3 np4 V0N R5nr58@1H',
      'Entschuldigung! Bitte kommen Sie dem Versuchsgelände nicht zu nahe.':
          'Nx44pv91msr60u! Ks45r z4vwpz gxu npy jt714nt5ut1äypr 2ylr4 -8 3jrpJ',
    };
    test('hin und zurück', () {
      for (final (method, texts) in [
        (EarwigoMethod.gsubWig, gsub),
        (EarwigoMethod.wwbDeobf, wwb),
      ]) {
        for (final MapEntry(key: text, value: source) in texts.entries) {
          expect(obfuscateEarwigo(text, method), source);
          expect(deobfuscateEarwigo(source, method), text);
        }
        const text = 'Größe: 5 €\nZeile <2> & mehr';
        expect(
          deobfuscateEarwigo(obfuscateEarwigo(text, method), method),
          text,
        );
      }
    });

    test('Text aus einer Cartridge mit Umlauten und Zeilenumbruch', () {
      expect(
        deobfuscateEarwigo(
          r'Qo, fwt! Rtq4 x82 üos6quv e2s67ko2qvqwN eyp o2wnpl457 -n1oq0 sq0p tvs6 n135 5tsq3 zvqw91H<\001\002>\n\003\003\003\003Xrut3 ctq o01n Rqts282äzqs -rooq4 p3 ss3r1 fuk4. 82t 5p3yo78nx evs tj2 SrzäwnpJ',
          EarwigoMethod.wwbDeobf,
        ),
        'He, Sie! Hier ist überall Sperrbereich. Und angefasst werden darf hier '
        'erst recht nichts.<BR>\nLegen Sie alle Gegenstände wieder an ihren '
        'Platz und verlassen Sie das Gelände.',
      );
    });

    test('Tool zeigt beide Verfahren', () async {
      final output = await runOk('earwigo_textdeobfuscation', {
        'input': 'CUXRRd PRbhQUxwv',
        'mode': 'decode',
      }) as SectionsOutput;
      expect(
        (output.sections[0].output as TextOutput).value,
        'Leider falsch...',
      );
      expect(output.sections, hasLength(2));
    });
  });

  group('Urwigo', () {
    // GC7HCQG, aus den Tests der alten App.
    const dtable =
        r'''2;f\nV\018\0054?'_GUJD\001\r+pN\016k,neO5}{$=6[\a\023]\015SF\024L\019\"mYr 9\002Z0KRw<\027E|\\\003:-qPx(sg@th1X\bcuz\031\025CQMi\021!\014&%\029\017\fI\t\020Tj`)dy.\022/\v3\000vo*W8bH7\006\028BAl~^a>\030\026\004#''';
    const texts = {
      'Erzaehler': r'9.Mz\025Gw\025.',
      'Wie lautet die Kombination?':
          r'nS\025/wzLF\025F/cS\025/4l,pS\024zFSl\024\t',
    };
    test('hin und zurück', () {
      for (final MapEntry(key: text, value: source) in texts.entries) {
        expect(obfuscateUrwigo(text, dtable), source);
        expect(deobfuscateUrwigo(source, dtable), text);
      }
      // Umlaute bleiben Bytes; die alte App machte aus ä ein å.
      expect(obfuscateUrwigo('ä', dtable), r'\195\164');
      expect(deobfuscateUrwigo(r'\195\164', dtable), 'ä');
      // Manche Cartridges speichern Latin-1.
      expect(deobfuscateUrwigo(r'\228', dtable), 'ä');
      expect(
        deobfuscateUrwigo('CUXRRd PRbhQUxwv', earwigoPalette),
        'Leider falsch...',
      );
    });

    test('Fehler', () async {
      Future<String> error(String mode, String input) async => (await runErr(
        'urwigo_textdeobfuscation',
        {'mode': mode, 'dtable': 'abc', 'input': input},
      )).code;
      expect(await error('encode', 'xyz'), 'error_urwigo_character');
      expect(await error('decode', 'xyz'), 'error_urwigo_short');
    });

    test('Hash', () {
      for (final (answer, hash) in [
        ('', 0),
        ('29735', 0),
        ('220468', 7451),
        ('170505', 7451),
        ('GCWizard', 2663),
        ('ivkp', 2663),
      ]) {
        expect(urwigoHash(answer), hash);
      }
    });

    test('Antworten zu einem Hash', () async {
      for (final (hash, letters, digits) in [
        (0, 'bgqv', '29735'),
        (7451, 'mbzc', '170505'),
        (2663, 'ivkp', null),
        (23180, 'cvyz', null),
      ]) {
        final output = await runOk('urwigo_hashbreaker', {
          'mode': 'decode',
          'hash': hash,
        }) as TableOutput;
        expect(output.rows[0][1], letters);
        if (digits != null) expect(output.rows[1][1], digits);
        for (final [_, answer] in output.rows) {
          expect(urwigoHash(answer), hash);
        }
      }
    });
  });
}
