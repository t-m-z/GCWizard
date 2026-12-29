// Chiffren mit Buchstabenquadrat und Gespreiztes Schachbrett. Die Tabellen
// stammen aus den Tests der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Tool → Einstellungen, Richtung, Eingabe, Ergebnis.
const _cases = <String, List<(Map<String, Object>, String, String, String)>>{
  'polybios': [
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'ABC',
      '11 12 13',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'ABC',
      '11 12 13',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'HALLO',
      '23 11 31 31 34',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'Hallo',
      '23 11 31 31 34',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'Hallo123',
      '23 11 31 31 34',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'jippie',
      '24 24 35 35 24 15',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'HALLO',
      '22 11 26 26 33',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'Hallo',
      '22 11 26 26 33',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'Hallo123',
      '22 11 26 26 33 54 55 56',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'Hallo123!',
      '22 11 26 26 33 54 55 56',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'Jippie',
      '24 23 34 34 23 15',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'encode',
      'AB CD.12 23 AB',
      'CA EC EA CC CA EC',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'encode',
      'JM',
      'BC EE',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDJ',
      },
      'encode',
      'AB CD.12 23 AB',
      'CA JC JA CC CA JC',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3',
      },
      'encode',
      'AB CD.12 23 AB',
      'CS 3C 3S CC CS 3C',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDEF',
      },
      'encode',
      'AB CD.12 23 AB',
      'BE DF DD CA ED EE EE EF BE DF',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDJF',
      },
      'encode',
      'AB CD.12 23 AB',
      'BJ DF DD CA JD JJ JJ JF BJ DF',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3t',
      },
      'encode',
      'AB CD.12 23 AB',
      'E3 RT RR CS 3R 33 33 3T E3 RT',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '12345',
      },
      'encode',
      'AB CD.12 23 AB',
      '31 53 51 33 31 53',
    ),
    (
      {
        'key': 'QWRTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'encode',
      'AB CD.12 23 AB',
      'BE EB DE CB BE EB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123;_()=.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3',
      },
      'encode',
      'AB CD.12 23 AB',
      'CS 3C 3S CC CS 3C',
    ),
    (
      {
        'key': 'QWRTZUIOPASDFGHKLYXJCVBNM0123456789.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE9',
      },
      'encode',
      'AB CD.12 23 AB',
      'BD DE DC B9 99 EC ED ED EE BD DE',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123;_()=.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3t',
      },
      'encode',
      'AB CD.12 23 AB',
      'E3 RT RR CS TT 3R 33 33 3T E3 RT',
    ),
    (
      {'key': 'QWERTZUIOPA', 'order': 'az09', 'merge': 'j_i', 'rows': 'ABCDE'},
      'encode',
      'AB CD.12 23 AB',
      'CA CB CC CD CA CB',
    ),
    (
      {
        'key': 'AAAAAAAAAAAAAAAAAAAAAAAAA',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'encode',
      'AB CD.12 23 AB',
      'AA AB AC AD AA AB',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 24 13 25 52 51 41',
    ),
    (
      {'order': 'az09', 'merge': 'c_k', 'rows': '12345'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 23 25 25 52 51 41',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '12345'},
      'encode',
      'ABJICKWVQ',
      '11 12 25 24 13 31 52 52 52 42',
    ),
    (
      {'order': 'az09', 'merge': 'no_q', 'rows': '12345'},
      'encode',
      'ABJICKWVQ',
      '11 12 25 24 13 31 52 51',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '12345',
      },
      'encode',
      'ABJICKWVQ',
      '31 53 23 23 51 42 12 52 11',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'c_k',
        'rows': '12345',
      },
      'encode',
      'ABJICKWVQ',
      '31 53 51 23 42 42 12 52 11',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'w_vv',
        'rows': '12345',
      },
      'encode',
      'ABJICKWVQ',
      '25 53 45 22 51 41 52 52 52 11',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'no_q',
        'rows': '12345',
      },
      'encode',
      'ABJICKWVQ',
      '25 53 45 22 51 41 11 52',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {'order': 'az09', 'merge': 'c_k', 'rows': '123456'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '123456'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {'order': 'az09', 'merge': 'no_q', 'rows': '123456'},
      'encode',
      'ABJICKWVQ',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '12345', 'columns': '54321'},
      'encode',
      'FXPIZTYYYE',
      '25 53 45 22 51 41 52 52 52 11',
    ),
    (
      {
        'key': 'secret',
        'order': 'az09',
        'merge': 'w_vv',
        'rows': '12345',
        'columns': '54321',
      },
      'encode',
      'AXMFZQYYYT',
      '25 53 45 22 51 41 52 52 52 11',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456', 'columns': '654321'},
      'encode',
      'FEIJDHTUN',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {
        'key': 'secret',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '123456',
        'columns': '654321',
      },
      'encode',
      'ATFGRDQUK',
      '11 12 24 23 13 25 45 44 35',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'decode',
      '12 34',
      'BO',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '12 34',
      'BP',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'decode',
      '23 11 31 31 34',
      'HALLO',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'decode',
      '23 11 31 31 34 2',
      'HALLO',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'decode',
      '24 24 35 35 24 15',
      'IIPPIE',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '22 11 26 26 33',
      'HALLO',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '22 11 26 26 33 54 55 56',
      'HALLO123',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '22 11 26 26 33 54 55 56 4',
      'HALLO123',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '24 23 34 34 23 15',
      'JIPPIE',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'decode',
      'CA EC EA CC CA EC',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'decode',
      'BC EE',
      'IM',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDJ',
      },
      'decode',
      'CA JC JA CC CA JC',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3',
      },
      'decode',
      'CS 3C 3S CC CS 3C',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDEF',
      },
      'decode',
      'BE DF DD CA ED EE EE EF BE DF',
      'ABCD1223AB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDJF',
      },
      'decode',
      'BJ DF DD CA JD JJ JJ JF BJ DF',
      'ABCD1223AB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3t',
      },
      'decode',
      'E3 RT RR CS 3R 33 33 3T E3 RT',
      'ABCD1223AB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '12345',
      },
      'decode',
      '31 53 51 33 31 53',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWRTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'decode',
      'BE EB DE CB BE EB',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123;_()=.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3',
      },
      'decode',
      'CS 3C 3S CC CS 3C',
      'ABCDAB',
    ),
    (
      {
        'key': 'QWRTZUIOPASDFGHKLYXJCVBNM0123456789.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE9',
      },
      'decode',
      'BD DE DC B9 99 EC ED ED EE BD DE',
      'ABCD.1223AB',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123;_()=.',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'Secr3t',
      },
      'decode',
      'E3 RT RR CS TT 3R 33 33 3T E3 RT',
      'ABCD.1223AB',
    ),
    (
      {
        'key': 'AAAAAAAAAAAAAAAAAAAAAAAAA',
        'order': 'az09',
        'merge': 'j_i',
        'rows': 'ABCDE',
      },
      'decode',
      'AA AB AC AD AA AB',
      'ABCDAB',
    ),
    (
      {'key': 'QWERTZUIOPA', 'order': 'az09', 'merge': 'j_i', 'rows': 'ABCDE'},
      'decode',
      'CA CB CC CD CA CB',
      'ABCDAB',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '12345'},
      'decode',
      '11 12 24 24 13 25 52 51 41',
      'ABIICKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'c_k', 'rows': '12345'},
      'decode',
      '11 12 24 23 25 25 52 51 41',
      'ABJIKKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '12345'},
      'decode',
      '11 12 25 24 13 31 52 52 52 42',
      'ABJICKVVVQ',
    ),
    (
      {'order': 'az09', 'merge': 'no_q', 'rows': '12345'},
      'decode',
      '11 12 25 24 13 31 52 51',
      'ABJICKWV',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '12345',
      },
      'decode',
      '31 53 23 23 51 42 12 52 11',
      'ABIICKWVQ',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'c_k',
        'rows': '12345',
      },
      'decode',
      '31 53 51 23 42 42 12 52 11',
      'ABJIKKWVQ',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'w_vv',
        'rows': '12345',
      },
      'decode',
      '25 53 45 22 51 41 52 52 52 11',
      'ABJICKVVVQ',
    ),
    (
      {
        'key': 'QWERTZUIOPASDFGHKLYXJCVBNM0123456789',
        'order': 'az09',
        'merge': 'no_q',
        'rows': '12345',
      },
      'decode',
      '25 53 45 22 51 41 11 52',
      'ABJICKWV',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456'},
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'ABJICKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'c_k', 'rows': '123456'},
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'ABJICKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '123456'},
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'ABJICKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'no_q', 'rows': '123456'},
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'ABJICKWVQ',
    ),
    (
      {'order': 'az09', 'merge': 'w_vv', 'rows': '12345', 'columns': '54321'},
      'decode',
      '25 53 45 22 51 41 52 52 52 11',
      'FXPIZTYYYE',
    ),
    (
      {
        'key': 'secret',
        'order': 'az09',
        'merge': 'w_vv',
        'rows': '12345',
        'columns': '54321',
      },
      'decode',
      '25 53 45 22 51 41 52 52 52 11',
      'AXMFZQYYYT',
    ),
    (
      {'order': 'az09', 'merge': 'j_i', 'rows': '123456', 'columns': '654321'},
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'FEIJDHTUN',
    ),
    (
      {
        'key': 'secret',
        'order': 'az09',
        'merge': 'j_i',
        'rows': '123456',
        'columns': '654321',
      },
      'decode',
      '11 12 24 23 13 25 45 44 35',
      'ATFGRDQUK',
    ),
  ],
  'playfair': [
    ({'merge': 'j_i'}, 'encode', 'A', 'CV'),
    ({'merge': 'j_i'}, 'encode', 'AX', 'CV'),
    ({'merge': 'j_i'}, 'encode', 'AA', 'CV CV'),
    ({'merge': 'j_i'}, 'encode', 'AXA', 'CV CV'),
    ({'merge': 'j_i'}, 'encode', 'X', 'VS'),
    ({'merge': 'j_i'}, 'encode', 'XQ', 'VS'),
    ({'merge': 'j_i'}, 'encode', 'XX', 'VS VS'),
    ({'merge': 'j_i'}, 'encode', 'Q', 'SV'),
    ({'merge': 'j_i'}, 'encode', 'QX', 'SV'),
    ({'merge': 'j_i'}, 'encode', 'QQ', 'SV SV'),
    ({'merge': 'j_i'}, 'encode', 'BAA', 'CB CV'),
    ({'merge': 'j_i'}, 'encode', 'BAAA', 'CB CV CV'),
    ({'merge': 'j_i'}, 'encode', 'BAAAD', 'CB CV BE'),
    ({'merge': 'j_i'}, 'encode', 'AAA', 'CV CV CV'),
    ({'merge': 'j_i'}, 'encode', 'AAAB', 'CV CV BC'),
    (
      {'key': 'playfair example', 'merge': 'j_i'},
      'encode',
      'Hide the gold in the tree stump',
      'BM OD ZB XD NA BE KU DM UI XM MO UV IF',
    ),
    (
      {'key': 'DEATH', 'merge': 'j_i'},
      'encode',
      'Laboulaye lady will lead to Cibola temples of gold',
      'ME IK QO TX CQ TE ZX CO MW QC TE HN FB IK ME HA KR QC UN GI KM AV',
    ),
    ({'merge': 'j_i'}, 'decode', 'CV', 'AX'),
    ({'merge': 'j_i'}, 'decode', 'CV CV', 'AXAX'),
    ({'merge': 'j_i'}, 'decode', 'VS', 'XQ'),
    ({'merge': 'j_i'}, 'decode', 'VS VS', 'XQXQ'),
    ({'merge': 'j_i'}, 'decode', 'SV', 'QX'),
    ({'merge': 'j_i'}, 'decode', 'SV SV', 'QXQX'),
    ({'merge': 'j_i'}, 'decode', 'CB CV', 'BAAX'),
    ({'merge': 'j_i'}, 'decode', 'CB CV CV', 'BAAXAX'),
    ({'merge': 'j_i'}, 'decode', 'CB CV BE', 'BAAXAD'),
    ({'merge': 'j_i'}, 'decode', 'CV CV CV', 'AXAXAX'),
    ({'merge': 'j_i'}, 'decode', 'CV CV BC', 'AXAXAB'),
    (
      {'key': 'playfair example', 'merge': 'j_i'},
      'decode',
      'BM OD ZB XD NA BE KU DM UI XM MO UV IF',
      'HIDETHEGOLDINTHETREXESTUMP',
    ),
    (
      {'key': 'DEATH', 'merge': 'j_i'},
      'decode',
      'MEIKQOTXCQTEZXCOMWQCTEHNFBIKMEHAKRQCUNGIKMAV',
      'LABOULAYELADYWILLXLEADTOCIBOLATEMPLESOFGOLDX',
    ),
  ],
  'adfgvx': [
    (
      {'labels': 'adfgx', 'order': 'za90'},
      'encode',
      'Munitionierung beschleunigen Punkt Soweit nicht eingesehen auch bei Tag',
      'FGDAF FGDDD GDFDF FGDXA DGDAF FGGXG XADFX FGFFX XADAF FGDGG XAFFF ADAFF GADDD FFDAG XAGDD DFFGD XFGFD DXAGD FFGGX ADFXA GFXAF FXXDA XFGFX GXAGD DDXXG G',
    ),
    (
      {
        'labels': 'adfgx',
        'order': 'za90',
        'transposition': 'Beobachtungsliste',
      },
      'encode',
      'Munitionierung beschleunigen Punkt Soweit nicht eingesehen auch bei Tag',
      'FGFAG DXXFD XAADX DADFF AGFXF DXDDF XGGXF FGXAD GFXDD FGGGF AGAGG AXADF DGDXD DFXGF GGDXF XDGAG FXFDA GFXAF DDXFD DDFFA GFGAX DFAFD GAFDG FFGAD FDFFG X',
    ),
    (
      {'labels': 'adfgx', 'key': 'Wikipedia', 'order': 'za90'},
      'encode',
      'Munitionierung beschleunigen Punkt Soweit nicht eingesehen auch bei Tag',
      'GGFDG FADFF ADGDG FADAX FXFDG FXDXX AXFGX GXAGX AXFDG FADXD AXGFA GFDGF AFFFF GGDAA AXADF FGFAD XGXAF FAXAD GFXDA XFGAX XAAXG FDDFD XGXAX XAXAD FFDDX D',
    ),
    (
      {
        'labels': 'adfgx',
        'key': 'Wikipedia',
        'order': 'za90',
        'transposition': 'Beobachtungsliste',
      },
      'encode',
      'Munitionierung beschleunigen Punkt Soweit nicht eingesehen auch bei Tag',
      'GXGGA DDDGD XXAFA DDFAA XAFDF FXFDG DXGAG GAAXF AGADF AAADG FAXXA DADFF FDDAD FGAXG XAFXG XFXDA FAGFX XFAXG FDXFF DFAGX XGXXA DGXGF XDFFD GAXXF FFFGD X',
    ),
    (
      {
        'labels': 'adfgx',
        'key': 'geocaching',
        'order': 'za90',
        'transposition': 'travelbug',
      },
      'encode',
      'SECHSUNDZWANZIGXKOMMA',
      'AGAAG DGDDA FDAAG GDFGX FXXAF DAXGA FDGAD GADDX FX',
    ),
    (
      {
        'labels': 'adfgvx',
        'key': 'nachtbommenwerper',
        'order': 'za90',
        'transposition': 'PRIVACY',
      },
      'encode',
      'attack at 1200am',
      'AFXDV AGDAF XXADA XDAVX VGVAA DXD',
    ),
    (
      {
        'labels': 'adfgvx',
        'key': 'C08XF4MK3AZ9NW1OJD5SIYHUPLVB6REQ7T2G',
        'order': 'az09',
        'transposition': 'FPGEQBNJOIMAULDHSCKTR',
      },
      'encode',
      'Munitionierung beschleunigen Punkt Soweit nicht eingesehen auch bei Tag',
      'FGAXA XAXFF FAFVA AVDFA GAXFX FAFAG DXGGX AGXFD XGAGX GAXGX AGXVF VXXAG XDDAX GGAAF DGGAF FXGGX XDFAX GXAXV AGXGG DFAGG GXVAX VFXGV FFGGA XDGAX FDVGG A',
    ),
    (
      {'labels': 'adfgx', 'order': 'za90'},
      'decode',
      'FGDAF FGDDD GDFDF FGDXA DGDAF FGGXG XADFX FGFFX XADAF FGDGG XAFFF ADAFF GADDD FFDAG XAGDD DFFGD XFGFD DXAGD FFGGX ADFXA GFXAF FXXDA XFGFX GXAGD DDXXG G',
      'MUNITIONIERUNGBESCHLEUNIGENPUNKTSOWEITNICHTEINGESEHENAUCHBEITAG',
    ),
    (
      {
        'labels': 'adfgx',
        'order': 'za90',
        'transposition': 'Beobachtungsliste',
      },
      'decode',
      'FGFAG DXXFD XAADX DADFF AGFXF DXDDF XGGXF FGXAD GFXDD FGGGF AGAGG AXADF DGDXD DFXGF GGDXF XDGAG FXFDA GFXAF DDXFD DDFFA GFGAX DFAFD GAFDG FFGAD FDFFG X',
      'MUNITIONIERUNGBESCHLEUNIGENPUNKTSOWEITNICHTEINGESEHENAUCHBEITAG',
    ),
    (
      {'labels': 'adfgx', 'key': 'Wikipedia', 'order': 'za90'},
      'decode',
      'GGFDG FADFF ADGDG FADAX FXFDG FXDXX AXFGX GXAGX AXFDG FADXD AXGFA GFDGF AFFFF GGDAA AXADF FGFAD XGXAF FAXAD GFXDA XFGAX XAAXG FDDFD XGXAX XAXAD FFDDX D',
      'MUNITIONIERUNGBESCHLEUNIGENPUNKTSOWEITNICHTEINGESEHENAUCHBEITAG',
    ),
    (
      {
        'labels': 'adfgx',
        'key': 'Wikipedia',
        'order': 'za90',
        'transposition': 'Beobachtungsliste',
      },
      'decode',
      'GXGGA DDDGD XXAFA DDFAA XAFDF FXFDG DXGAG GAAXF AGADF AAADG FAXXA DADFF FDDAD FGAXG XAFXG XFXDA FAGFX XFAXG FDXFF DFAGX XGXXA DGXGF XDFFD GAXXF FFFGD X',
      'MUNITIONIERUNGBESCHLEUNIGENPUNKTSOWEITNICHTEINGESEHENAUCHBEITAG',
    ),
    (
      {
        'labels': 'adfgx',
        'key': 'geocaching',
        'order': 'za90',
        'transposition': 'travelbug',
      },
      'decode',
      'AGAAG DGDDA FDAAG GDFGX FXXAF DAXGA FDGAD GADDX FX',
      'SECHSUNDZWANZIGXKOMMA',
    ),
    (
      {
        'labels': 'adfgvx',
        'key': 'nachtbommenwerper',
        'order': 'za90',
        'transposition': 'PRIVACY',
      },
      'decode',
      'AFXDV AGDAF XXADA XDAVX VGVAA DXD',
      'ATTACKAT1200AM',
    ),
    (
      {
        'labels': 'adfgvx',
        'key': 'C08XF4MK3AZ9NW1OJD5SIYHUPLVB6REQ7T2G',
        'order': 'az09',
        'transposition': 'FPGEQBNJOIMAULDHSCKTR',
      },
      'decode',
      'FGAXA XAXFF FAFVA AVDFA GAXFX FAFAG DXGGX AGXFD XGAGX GAXGX AGXVF VXXAG XDDAX GGAAF DGGAF FXGGX XDFAX GXAXV AGXGG DFAGG GXVAX VFXGV FFGGA XDGAX FDVGG A',
      'MUNITIONIERUNGBESCHLEUNIGENPUNKTSOWEITNICHTEINGESEHENAUCHBEITAG',
    ),
  ],
  'bifid': [
    (
      {'size': '5', 'order': 'az09', 'merge': 'j_i'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'RDRBDPMPINSVQLZCIABSVYPGRLSUKOEFAYTHFP',
    ),
    (
      {'size': '6', 'order': 'az09', 'merge': 'j_i'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'TCTBCPMPJOUSMG2CJABH2OQLQLRUDCW44GUAGQ',
    ),
    ({'size': '5', 'order': 'az09', 'merge': 'c_k'}, 'encode', 'THE', 'REJ'),
    (
      {'size': '5', 'order': 'az09', 'merge': 'c_k'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'RERHEPLPJNSVQLZDJAHRQXZHRPSUKOEGAYODGZ',
    ),
    (
      {'size': '5', 'order': 'az09', 'merge': 'w_vv'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'QDVCDOXHVXSODCEULPAOOFRBOGPXUKTJKFYTIFK',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'j_i'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'RDRBDPMPINSVQLZCIABSVYPGRLSUKOEFAYTHFP',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'c_k'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'RERHEPLPJNSVQLZDJAHRQXZHRPSUKOEGAYODGZ',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'w_vv'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'QDVCDOXHVXSODCEULPAOOFRBOGPXUKTJKFYTIFK',
    ),
    (
      {
        'size': '5',
        'key': 'BGWKZQPNDSIOAXEFCLUMTHYVR',
        'order': 'az09',
        'merge': 'j_i',
      },
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'ROLFZIDAXCNYYLZNGWFGTFDZNIDKHHMYAYCSWD',
    ),
    (
      {
        'size': '5',
        'key': 'BGWKZQPNDSIOAXEFLUMTHYVRJ',
        'order': 'az09',
        'merge': 'c_k',
      },
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'TOUBZIDARLNVVUZNGWBHHIMKNIDVLYEUNYLSWM',
    ),
    (
      {
        'size': '5',
        'key': 'BGVKZQPNDSIOAXEFCLUMTHYRJ',
        'order': 'az09',
        'merge': 'w_vv',
      },
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'JOLFZIGLEUPIEXIHIQXBSKGFCAIDRHHELAYCSVD',
    ),
    (
      {
        'size': '5',
        'key': 'BGWKZQPNDSIOAXEFCLUMTHYVR',
        'order': 'az09',
        'merge': 'j_i',
      },
      'encode',
      'FLEEATONCE',
      'UAEOLWRINS',
    ),
    (
      {'size': '6', 'order': 'za90', 'merge': 'j_i'},
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'QGXFATKTNMSWPJZGG7FZE02X2X36PO8MMY6SY2',
    ),
    (
      {
        'size': '6',
        'key': 'BGWKZ0QPNDS2IOAXE4FCLUM6THYVR813579J',
        'order': 'az09',
        'merge': 'j_i',
      },
      'encode',
      'THE QUICK BROWN FOX JUMPS OVER A LAZY DOGS BACK',
      'ROLFZIDA7CNYYLZNGWFGTFDZNID7HHMYAYCSWD',
    ),
    (
      {'size': '5', 'order': 'az09', 'merge': 'j_i'},
      'decode',
      'RDRBDPMPINSVQLZCIABSVYPGRLSUKOEFAYTHFP',
      'THEQUICKBROWNFOXIUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '6', 'order': 'az09', 'merge': 'j_i'},
      'decode',
      'TCTBCPMPJOUSMG2CJABH2OQLQLRUDCW44GUAGQ',
      'THEQUICKBROWNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '5', 'order': 'az09', 'merge': 'c_k'},
      'decode',
      'RERHEPLPJNSVQLZDJAHRQXZHRPSUKOEGAYODGZ',
      'THEQUIKKBROWNFOXJUMPSOVERALAZYDOGSBAKK',
    ),
    (
      {'size': '5', 'order': 'az09', 'merge': 'w_vv'},
      'decode',
      'QDVCDOXHVXSODCEULPAOOFRBOGPXUKTJKFYTIFK',
      'THEQUICKBROVVNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'j_i'},
      'decode',
      'RDRBDPMPINSVQLZCIABSVYPGRLSUKOEFAYTHFP',
      'THEQUICKBROWNFOXIUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'c_k'},
      'decode',
      'RERHEPLPJNSVQLZDJAHRQXZHRPSUKOEGAYODGZ',
      'THEQUIKKBROWNFOXJUMPSOVERALAZYDOGSBAKK',
    ),
    (
      {'size': '5', 'order': 'za90', 'merge': 'w_vv'},
      'decode',
      'QDVCDOXHVXSODCEULPAOOFRBOGPXUKTJKFYTIFK',
      'THEQUICKBROVVNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {
        'size': '5',
        'key': 'BGWKZQPNDSIOAXEFCLUMTHYVR',
        'order': 'az09',
        'merge': 'j_i',
      },
      'decode',
      'ROLFZIDAXCNYYLZNGWFGTFDZNIDKHHMYAYCSWD',
      'THEQUICKBROWNFOXIUMPSOVERALAZYDOGSBACK',
    ),
    (
      {
        'size': '5',
        'key': 'BGWKZQPNDSIOAXEFLUMTHYVRJ',
        'order': 'az09',
        'merge': 'c_k',
      },
      'decode',
      'TOUBZIDARLNVVUZNGWBHHIMKNIDVLYEUNYLSWM',
      'THEQUIKKBROWNFOXJUMPSOVERALAZYDOGSBAKK',
    ),
    (
      {
        'size': '5',
        'key': 'BGVKZQPNDSIOAXEFCLUMTHYRJ',
        'order': 'az09',
        'merge': 'w_vv',
      },
      'decode',
      'JOLFZIGLEUPIEXIHIQXBSKGFCAIDRHHELAYCSVD',
      'THEQUICKBROVVNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '6', 'order': 'za90', 'merge': 'j_i'},
      'decode',
      'QGXFATKTNMSWPJZGG7FZE02X2X36PO8MMY6SY2',
      'THEQUICKBROWNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {
        'size': '6',
        'key': 'BGWKZ0QPNDS2IOAXE4FCLUM6THYVR813579J',
        'order': 'az09',
        'merge': 'j_i',
      },
      'decode',
      'ROLFZIDA7CNYYLZNGWFGTFDZNID7HHMYAYCSWD',
      'THEQUICKBROWNFOXJUMPSOVERALAZYDOGSBACK',
    ),
    (
      {'size': '5', 'order': 'az09', 'merge': 'j_i'},
      'decode',
      'DBCDRREXKG',
      'DRAKENBURG',
    ),
  ],
  'trifid': [
    ({'block': 4}, 'encode', 'Hallo', 'BPBIO'),
    ({'block': 4}, 'encode', 'Hello', 'BQBRO'),
    ({'block': 13}, 'encode', 'ALLEMEINEENTCHEN', 'EDDFAEQNAZFNOBWN'),
    (
      {'key': 'FELIXMARDSTBCGHJKNOPQUVWYZ+', 'block': 5},
      'encode',
      'aidetoilecieltaidera',
      'FMJFVOISSUFTFPUFEQQC',
    ),
    ({'block': 4}, 'decode', 'BPBIO', 'HALLO'),
    ({'block': 4}, 'decode', 'BQBRO', 'HELLO'),
    ({'block': 13}, 'decode', 'EDDFAEQNAZFNOBWN', 'ALLEMEINEENTCHEN'),
    (
      {'key': 'FELIXMARDSTBCGHJKNOPQUVWYZ+', 'block': 5},
      'decode',
      'FMJFVOISSUFTFPUFEQQC',
      'AIDETOILECIELTAIDERA',
    ),
  ],
  'tapcode': [
    ({'merge': 'j_i'}, 'encode', 'ABCIJK', '11 12 13 24 24 25'),
    ({'merge': 'c_k'}, 'encode', 'ABCIJK', '11 12 13 24 25 13'),
    ({'merge': 'c_k'}, 'encode', 'ABC123%&ijk', '11 12 13 24 25 13'),
    ({'merge': 'j_i'}, 'decode', '11 12 13 24 25', 'ABCIK'),
    ({'merge': 'c_k'}, 'decode', '11 12 13 24 25', 'ABKIJ'),
    ({'merge': 'c_k'}, 'decode', '111 213', 'ABK'),
    ({'merge': 'c_k'}, 'decode', '111', 'A'),
    ({'merge': 'c_k'}, 'decode', '45 67', 'U'),
  ],
  'straddlingcheckerboard': [
    (
      {'key': 'gc wizard ', 'digits': 'escape', 'columns': '0246813579'},
      'encode',
      'cache bei n 52 345 678 o 13 09 451',
      '2324642974042897479799599297993994995979969979989749979919939799099997994995991',
    ),
    (
      {'key': 'g c wizad ', 'digits': 'row', 'columns': '0246813579'},
      'encode',
      'cache bei n 52 345 678 o 13 09 451',
      '4542622992022199279998929994969899919395992999909499699799969890',
    ),
    (
      {
        'key': 'SIOERATN  ',
        'digits': 'escape',
        'alphabet': 'CXUDJPZBKQ',
        'columns': '0123456789',
      },
      'encode',
      'no attack',
      '729856658088',
    ),
    (
      {'key': 'MDELVAYO  ', 'digits': 'escape', 'columns': '0987654321'},
      'encode',
      'Beispielklartext',
      '20825182125872375191781417',
    ),
    (
      {
        'key': 'RTWXYZ ./ ',
        'digits': 'escape',
        'alphabet': 'pausomvejk',
        'columns': '6087549123',
      },
      'encode',
      'Beispielklartext',
      '3691399796399131933190609170',
    ),
    (
      {'key': 'D  EINSTAR', 'digits': 'escape', 'columns': '0123456789'},
      'encode',
      'Treffen morgen Zwanzig Uhr an Treffpunkt drei',
      '7931212352818199133528272485274132822149288528793121220225167280934',
    ),
    (
      {'key': 'DEI NS TAR', 'digits': 'escape', 'columns': '8529406137'},
      'encode',
      'Treffen morgen Zwanzig Uhr an Treffpunkt drei',
      '1759292546393977995463616434612996362947633463175929268624961638752',
    ),
    (
      {
        'key': 'D   EINSTA',
        'digits': 'row',
        'alphabet': 'R',
        'columns': '0123456789',
      },
      'encode',
      'Treffen morgen 2000 Uhr an Treffpunkt 3',
      '810413134639192010144639312929293923151039963981041313212361783932',
    ),
    (
      {
        'key': 'ET AON RIS',
        'digits': 'escape',
        'alphabet': 'BCDFGHJKLMPQUVWXYZ./',
        'columns': '0123456789',
      },
      'encode',
      'ATTACK AT DAWN',
      '31132127683168223645',
    ),
    (
      {'key': 'roastbcd', 'digits': 'escape', 'columns': '0123456789'},
      'encode',
      'test',
      '48034',
    ),
    (
      {'key': 'roastbc', 'digits': 'row', 'columns': '0123456789'},
      'encode',
      'test',
      '47134',
    ),
    (
      {'key': 'gc wizard ', 'digits': 'escape', 'columns': '0246813579'},
      'decode',
      '2324642974042897479799599297993994995979969979989749979919939799099997994995991',
      'CACHE BEI N 52 345 678 O 13 09 451',
    ),
    (
      {'key': 'g c wizad ', 'digits': 'row', 'columns': '0246813579'},
      'decode',
      '4542622992022199279998929994969899919395992999909499699799969890',
      'CACHE BEI N 52 345 678 O 13 09 451',
    ),
    (
      {
        'key': 'SIOERATN  ',
        'digits': 'escape',
        'alphabet': 'CXUDJPZBKQ',
        'columns': '0123456789',
      },
      'decode',
      '729856658088',
      'NO ATTACK',
    ),
    (
      {'key': 'MDELVAYO  ', 'digits': 'escape', 'columns': '0987654321'},
      'decode',
      '20825182125872375191781417',
      'BEISPIELKLARTEXT',
    ),
    (
      {
        'key': 'RTWXYZ ./ ',
        'digits': 'escape',
        'alphabet': 'pausomvejk',
        'columns': '6087549123',
      },
      'decode',
      '3691399796399131933190609170',
      'BEISPIELKLARTEXT',
    ),
    (
      {'key': 'D  EINSTAR', 'digits': 'escape', 'columns': '0123456789'},
      'decode',
      '7931212352818199133528272485274132822149288528793121220225167280934',
      'TREFFEN MORGEN ZWANZIG UHR AN TREFFPUNKT DREI',
    ),
    (
      {'key': 'DEI NS TAR', 'digits': 'escape', 'columns': '8529406137'},
      'decode',
      '1759292546393977995463616434612996362947633463175929268624961638752',
      'TREFFEN MORGEN ZWANZIG UHR AN TREFFPUNKT DREI',
    ),
    (
      {
        'key': 'D   EINSTA',
        'digits': 'row',
        'alphabet': 'R',
        'columns': '0123456789',
      },
      'decode',
      '810413134639192010144639312929293923151039963981041313212361783932',
      'TREFFEN MORGEN 2000 UHR AN TREFFPUNKT 3',
    ),
    (
      {
        'key': 'ET AON RIS',
        'digits': 'escape',
        'alphabet': 'BCDFGHJKLMPQ/UVWXYZ.',
        'columns': '0123456789',
      },
      'decode',
      '31132127693169223655',
      'ATTACK AT DAWN',
    ),
    (
      {'key': 'roastbcd', 'digits': 'escape', 'columns': '0123456789'},
      'decode',
      '48034',
      'TEST',
    ),
    (
      {'key': 'roastbc', 'digits': 'row', 'columns': '0123456789'},
      'decode',
      '47134',
      'TEST',
    ),
  ],
};

Future<List<String>> _run(
  String tool,
  Map<String, Object?> values, [
  String mode = 'encode',
]) async => switch (await runOk(tool, {...values, 'mode': mode})) {
  SectionsOutput(:final sections) => [
    for (final section in sections) (section.output as TextOutput).value,
  ],
  final output => [(output as TextOutput).value],
};

void main() {
  for (final MapEntry(key: tool, value: cases) in _cases.entries) {
    for (final (settings, mode, input, expected) in cases) {
      test('$tool $mode $input $settings', () async {
        final output = await _run(tool, {...settings, 'input': input}, mode);
        expect(output.first, expected);
      });
    }
  }

  test('Polybios zeigt das Quadrat', () async {
    final [text, grid] = await _run('polybios', {
      'input': 'Joker?',
      'key': 'Geo jux',
      'rows': 'abcde',
      'columns': '12345',
    });
    // J wird I und fehlt auch im Schlüssel.
    expect(text, 'C2 A3 C3 A2 D4');
    expect(grid, '''
  | 1 2 3 4 5
--+----------
A | G E O U X
B | A B C D F
C | H I K L M
D | N P Q R S
E | T V W Y Z''');
  });

  test('Polybios: Beschriftung', () async {
    for (final (rows, columns) in [
      ('1234', ''),
      ('Secret', ''),
      ('12345', '123456'),
      ('12345', '11111'),
    ]) {
      final error = await runErr('polybios', {
        'input': 'A',
        'rows': rows,
        'columns': columns,
      });
      expect(error.code, 'error_polybios_labels');
    }
  });

  test('Polybios verträgt Sonderzeichen als Beschriftung', () async {
    final output = await _run('polybios', {
      'input': r'^] \\ ]-',
      'rows': r']^\-[',
    }, 'decode');
    expect(output.first, isNotEmpty);
  });

  test('ADFGX überliest fremde Zeichen', () async {
    final values = {'key': 'geo', 'transposition': 'cache'};
    final [cipher, _] = await _run('adfgvx', {...values, 'input': 'Schatz'});
    final [plain, _] = await _run('adfgvx', {
      ...values,
      'input': cipher.replaceAll(' ', ' - '),
    }, 'decode');
    expect(plain, 'SCHATZ');
  });

  test('Trifid: eigenes 27. Zeichen', () async {
    final values = {'key': 'Geocaching.', 'block': 5};
    final [cipher, grid] = await _run('trifid', {
      ...values,
      'input': 'Finale am See.',
    });
    expect(grid, contains('11 | G E O\n12 | C A H\n'));
    expect(
      (await _run('trifid', {...values, 'input': cipher}, 'decode')).first,
      'FINALEAMSEE.',
    );
    final error = await runErr('trifid', {'input': 'A', 'key': '.+'});
    expect(error.code, 'error_trifid_key');
  });

  group('Gespreiztes Schachbrett', () {
    const tool = 'straddlingcheckerboard';

    test('behält Leerzeichen und Ziffern in jeder Anordnung', () async {
      for (final (key, order) in [
        ('GEO CASHT', 'za'),
        ('A/B CDEFG', 'az'),
        ('A.B CDEFG', 'za'),
      ]) {
        final values = {'key': key, 'order': order};
        final [cipher, _] = await _run(tool, {
          ...values,
          'input': 'Final am See 42',
        });
        final [plain, _] = await _run(tool, {
          ...values,
          'input': cipher,
        }, 'decode');
        expect(plain, 'FINAL AM SEE 42');
      }
    });

    test('unvollständiges Ende entfällt', () async {
      final [plain, _] = await _run(tool, {
        'key': 'roastbcd',
        'input': '480348',
      }, 'decode');
      expect(plain, 'TEST');
    });

    test('Fehler', () async {
      const good = {'key': 'roastbcd', 'input': 'test'};
      for (final (values, code) in [
        ({'key': ''}, 'error_straddling_key'),
        ({'key': 'toastier'}, 'error_straddling_key'),
        ({'key': 'roastbcdefg'}, 'error_straddling_key'),
        ({'digits': 'row'}, 'error_straddling_key'),
        ({'columns': '0012345678'}, 'error_straddling_columns'),
        ({'input': '1/2'}, 'error_straddling_character'),
      ]) {
        final error = await runErr(tool, {...good, ...values});
        expect(error.code, code, reason: '$values');
      }
    });
  });
}
