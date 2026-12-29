// Nadeltelegraphen. Die Sollwerte stammen aus den Tests der alten App; der
// Kommentar nennt, wo sie falsch waren.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/gauss_weber_telegraph/codes.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> convert(String member, String input, [String? mode]) async {
  final output = await runOk('gauss_weber_telegraph', {
    'member': member,
    'input': input,
    'mode': ?mode,
  });
  return (output as TextOutput).value;
}

void main() {
  const encoded = {
    'gauss_weber': '++--+ +++-+ -+-+- +-+++ --+++ +++++ -++++ +++--',
    'gauss_weber_adapted': 'lrlrr rrrlr llllr llrll rrlrl rrrrr rrrll rrlrr',
    'gauss_weber_short': '+++ ++ +--- +-+ -+-+ + ++-+ +-',
    'gauss_weber_short_adapted': 'lrr rrr lrrr rr rrll r rrrl rrl',
    'wheatstone_cooke_one': r'//\ \\\\ \\\/ ///\ /\\/ \\ \/ /\',
    // Alte App: A mit zwei Leerzeichen, darum nicht lesbar.
    'wheatstone_cooke_two': r'[/// |] [\/ |] [/ /] [| \\]  [\\ |] [\ \] [/\ |]',
    // Alte App: W als `|||/` mit nur vier Nadeln.
    'wheatstone_cooke_five': r'||/|\  |\||/ |/\||  /|||\ \|/|| |/||\',
  };
  for (final MapEntry(key: member, value: codes) in encoded.entries) {
    test('$member verschlüsselt gcwizard', () async {
      expect(await convert(member, 'gcwizard'), codes);
    });
  }

  const decoded = {
    'gauss_weber': 'GCWIZARD',
    // Hier teilen sich G/J, I/Y und S/Z einen Code, unten C/K und F/V.
    'gauss_weber_adapted': 'JCWYZARD',
    'gauss_weber_short': 'GCWIZARD',
    'gauss_weber_short_adapted': 'GKWIZARD',
    'wheatstone_cooke_one': 'GCWIZARD',
    'wheatstone_cooke_two': 'GCWIARD',
    'wheatstone_cooke_five': 'GWIARD',
  };
  for (final MapEntry(key: member, value: text) in decoded.entries) {
    test('$member entschlüsselt', () async {
      expect(await convert(member, encoded[member]!, 'decode'), text);
    });
  }

  test('jeder Code hat die Form seines Telegraphen und ist lesbar', () async {
    const shapes = {
      'gauss_weber': r'^[+-]{5}$',
      'gauss_weber_adapted': r'^[lr]{5}$',
      'gauss_weber_short': r'^[+-]{1,4}$',
      'gauss_weber_short_adapted': r'^[lr]{1,4}$',
      'schilling_canstatt': r'^[lr]{1,5}$',
      'wheatstone_cooke_one': r'^[\\/]{1,4}$',
      'wheatstone_cooke_two': r'^\[[\\/|]{1,3} [\\/|]{1,3}\]$',
      'wheatstone_cooke_five': r'^[\\/|]{5}$',
    };
    expect(shapes.keys.toSet(), telegraphCodes.keys.toSet());
    for (final MapEntry(key: member, value: codes) in telegraphCodes.entries) {
      for (final code in codes.values) {
        expect(code, matches(shapes[member]!), reason: member);
        final char = codes.keys.lastWhere((k) => codes[k] == code);
        expect(await convert(member, code, 'decode'), char);
      }
    }
    // Fünf Nadeln: Es zeigen immer genau zwei auf einen Buchstaben.
    for (final code in telegraphCodes['wheatstone_cooke_five']!.values) {
      expect(code.replaceAll('|', '').split('')..sort(), ['/', r'\']);
    }
  });

  test('eine Nadel: Umschalten zwischen Buchstaben und Ziffern', () async {
    const member = 'wheatstone_cooke_one';
    const codes = r'\\ \/\/\/ / /\/ /\/\/\ \\\';
    expect(await convert(member, 'a10b'), codes);
    expect(await convert(member, codes, 'decode'), 'A10B');
    // A ist keine Ziffer; die alte App schrieb hier „null“.
    expect(await convert(member, r'\/\/\/ \\ /', 'decode'), '1');
  });

  test('Schilling: Steuerzeichen, Groß- und Kleinschreibung', () async {
    const member = 'schilling_canstatt';
    expect(await convert(member, 'Hallo'), 'rlll rl lrrr lrrr rlr');
    expect(
      await convert(member, 'RLLL rl lrll llrl', 'decode'),
      'HA[STOP][FINISH]',
    );
  });

  test('alte IDs führen zum passenden Code', () {
    for (final MapEntry(key: id, value: member) in {
      'telegraph_gausswebertelegraph': 'gauss_weber',
      'telegraph_schillingcanstatt': 'schilling_canstatt',
      'telegraph_wheatstonecooke_needle': 'wheatstone_cooke_five',
    }.entries) {
      final tool = toolDefinitions.firstWhere(
        (t) => t.id == 'gauss_weber_telegraph',
      );
      final alias = tool.aliases.firstWhere((a) => a.id == id);
      expect(alias.values, {'member': member});
    }
  });
}
