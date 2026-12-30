/// Decoder-Auswahl der alten App in die Form von `multi_tool` übersetzen
/// (EXT-031). Links stehen die Schlüssel der alten App; sie ändern sich nicht
/// mehr.
library;

import 'package:gcw_core/gcw_core.dart';

import 'legacy_records.dart';
import 'tool_data.dart';

/// Übersetzt die Einstellung eines Decoders; `null` = gibt es nicht mehr.
typedef _Convert = Object? Function(Object? value);
typedef _Option = ({String old, String id, _Convert convert});
typedef _Decoder = ({String member, List<_Option> options});

_Convert _table(Map<Object, Object> values) =>
    (value) => values[value];

/// Alter Schlüssel mit Vorsatz, zum Beispiel `keyboard_mode_neo`.
_Convert _without(String prefix) =>
    (value) => value is String && value.startsWith(prefix)
    ? value.substring(prefix.length).toLowerCase()
    : null;

Object? _same(Object? value) => value;

_Decoder _plain(String member) => (member: member, options: const []);

_Decoder _with(String member, String old, String id, _Convert convert) =>
    (member: member, options: [(old: old, id: id, convert: convert)]);

final _merge = _table(const {
  'J → I': 'j_i',
  'C → K': 'c_k',
  'W → VV': 'w_vv',
  'Ignore Q': 'no_q',
});

final _numbers = _table(const {
  'common_numeralbase_denary': 'decimal',
  'common_numeralbase_binary': 'binary',
});

const _scrabble = {
  'EN': 'en',
  'EN SuperScrabble': 'en_super',
  'D': 'de',
  'D (Gender)': 'de_gender',
  'D 1955': 'de_1955',
  'D 1955-1987': 'de_1955_1987',
  'D North America': 'de_north_america',
  'NL': 'nl',
  'F': 'fr',
  'E': 'es',
  'E North America': 'es_north_america',
  'I': 'it',
  'CZ': 'cs',
  'SK': 'sk',
  'SK until 2013': 'sk_until_2013',
  'IRL': 'ga',
  'PL': 'pl',
  'PL until 2000': 'pl_until_2000',
  'P': 'pt',
  'FIN': 'fi',
  'SWE': 'sv',
  'Klingon': 'klingon',
};

const _bcd = {
  'bcd_1of10': 'one_of_ten',
  'bcd_2of5': 'two_of_five',
  'bcd_2of5planet': 'two_of_five_planet',
  'bcd_2of5postnet': 'two_of_five_postnet',
};

const _phones = {
  'vanity_phonemodel_simple_space0': 'simple_space_0',
  'vanity_phonemodel_simple_space1': 'simple_space_1',
  'vanity_phonemodel_simple_spacehash': 'simple_space_hash',
  'vanity_phonemodel_simple_spaceasterisk': 'simple_space_asterisk',
  // Bis Version 1.5 hießen sie nach Herstellern.
  'Nokia': 'simple_space_0',
  'Samsung': 'simple_space_0',
  'Siemens': 'simple_space_1',
};

/// Aus `Alph**k` wird `alphk`, aus `Revolution 9` `revolution_9`.
Object? _brainfk(Object? value) => switch (value) {
  'brainfk_title' => 'original',
  '!!F**k' => 'exclamation_fk',
  'BinaryFuck' => 'binaryfk',
  final String name =>
    name.toLowerCase().replaceAll('*', '').replaceAll(RegExp('[^a-z0-9]'), '_'),
  _ => null,
};

const _title = 'multidecoder_tool_';

final Map<String, _Decoder> _decoders = {
  '${_title}rotation_title': _with(
    'rotation',
    '${_title}rotation_option_key',
    'shift',
    (value) => value is int ? value % 26 : null,
  ),
  '${_title}rot5_title': _plain('rot5'),
  '${_title}rot18_title': _plain('rot18'),
  '${_title}rot47_title': _plain('rot47'),
  '${_title}reverse_title': _plain('reverse'),
  '${_title}atbash_title': _plain('atbash'),
  '${_title}alphabetvalues_title': _with(
    'alphabet_values',
    '${_title}alphabetvalues_option_alphabet',
    'alphabet',
    _table(const {
      'alphabet_name_az': 'az',
      'alphabet_name_german1': 'de',
      'alphabet_name_german2': 'de_ae',
      'alphabet_name_german3': 'de_sum',
      'alphabet_name_danish': 'da',
      'alphabet_name_english': 'en',
      'alphabet_name_french1': 'fr',
      'alphabet_name_french2': 'fr_sum',
      'common_language_polish': 'pl',
      'alphabet_name_spanish1': 'es_ch',
      'alphabet_name_spanish2': 'es',
      'alphabet_name_greek1': 'el',
      'alphabet_name_greek2': 'el_accents',
      'common_language_russian': 'ru',
    }),
  ),
  '${_title}ascii_title': _plain('asciivalues'),
  '${_title}romannumbers_title': _with(
    'romannumbers',
    '${_title}romannumbers_option_mode',
    'rule',
    _table(const {
      '${_title}romannumbers_option_mode_usesubtraction': 'subtraction',
      '${_title}romannumbers_option_mode_onlyaddition': 'addition',
    }),
  ),
  '${_title}chronogram_title': _plain('chronogram'),
  for (final name in ['vanity_multitap', 'vanitymultitap'])
    '$_title${name}_title': _with(
      'vanity_multitap',
      '${_title}vanity_multitap_option_phonemodel',
      'model',
      _table(_phones),
    ),
  '${_title}vanity_numbersearch_title': _with(
    'vanity_words_search',
    '${_title}vanity_numbersearch_option_language',
    'language',
    (value) => value == 'common_language_volapuek'
        ? 'volapuk'
        : _without('common_language_')(value),
  ),
  '${_title}numeralbases_title': _with(
    'numeralbases',
    '${_title}numeralbases_option_from',
    'from',
    _same,
  ),
  '${_title}base_title': _with(
    'base',
    '${_title}base_option_basefunction',
    'base',
    _without('base_'),
  ),
  '${_title}bcd_title': _with(
    'bcd',
    '${_title}bcd_option_bcdfunction',
    'code',
    (value) => _bcd[value] ?? _without('bcd_')(value),
  ),
  '${_title}coordinateformats_title': _with(
    'coordinate',
    '${_title}coordinateformats_option_format',
    'format',
    _same,
  ),
  '${_title}vigenere_title': _with(
    'vigenere',
    'onetimepad_keyoffset',
    'first_value',
    // A = 1 hieß in der alten App, was heute A = 0 heißt.
    (value) => value is int ? value - 1 : null,
  ),
  '${_title}onetimepad_title': _with(
    'onetimepad',
    'onetimepad_keyoffset',
    'first_value',
    _same,
  ),
  '${_title}playfair_title': _with(
    'playfair',
    '${_title}playfair_option_mode',
    'merge',
    _merge,
  ),
  '${_title}polybios_title': _with(
    'polybios',
    '${_title}polybios_option_mode',
    'merge',
    _merge,
  ),
  '${_title}ragbaby_title': _with(
    'ragbaby',
    '${_title}ragbaby_option_mode',
    'alphabet',
    _without('ragbaby_option_'),
  ),
  '${_title}tapir_title': _plain('tapir'),
  '${_title}echo_title': _plain('echo'),
  'pokemon_code_title': _plain('pokemon_code'),
  '${_title}keyboardnumbers_title': _with(
    'keyboard_numbers',
    '${_title}keyboardnumbers_type',
    'keyboard',
    _without('keyboard_mode_'),
  ),
  '${_title}keyboardlayout_title': (
    member: 'keyboard_layout',
    options: [
      (old: 'keyboard_from', id: 'from', convert: _without('keyboard_mode_')),
      (old: 'keyboard_to', id: 'to', convert: _without('keyboard_mode_')),
    ],
  ),
  '${_title}enclosedareas_title': _with(
    'enclosedareas',
    '${_title}bacon_option_mode',
    'four',
    _table(const {
      'enclosedareas_with4': 'closed',
      'enclosedareas_without4': 'open',
    }),
  ),
  '${_title}gccode_title': _with(
    'gccode',
    '${_title}gccode_option_mode',
    'direction',
    _table(const {
      '${_title}gccode_option_mode_id.to.gccode': 'to_code',
      '${_title}gccode_option_mode_gccode.to.id': 'to_id',
    }),
  ),
  '${_title}segmentdisplay_title': _with(
    'segmentdisplay',
    '${_title}segmentdisplay_option_numbersegments',
    'segments',
    (value) => '$value',
  ),
  '${_title}wasd_title': _with(
    'wasd',
    'wasd_control_set',
    'keys',
    _table(const {
      '↑←↓→↖↗↙↘': 'cursors',
      'NWSE': 'nwse',
      'NWSO': 'nwso',
      '^<v>': 'arrows',
      'WASDQEYX': 'wasd',
      'ULDR': 'uldr',
      'OLUR': 'olur',
      'ESDFWRXC': 'esdf',
      'WQSE': 'wqse',
      'IJMK': 'ijmk',
      'VLZR': 'vlzr',
      '84267913': 'numeric',
    }),
  ),
  // Der alte Decoder machte aus Ziffern Buchstaben, ohne Wahl.
  '${_title}beghilos_title': _with(
    'beghilos',
    '',
    'direction',
    (_) => 'to_letters',
  ),
  '${_title}kenny_title': _plain('kenny'),
  '${_title}binary2image_title': _plain('binary2image'),
  '${_title}braille_dot_numbers_title': _plain('braille'),
  '${_title}bacon_title': _with(
    'bacon',
    '${_title}bacon_option_mode',
    'signs',
    _table(const {'AB': 'ab', '01': '01'}),
  ),
  '${_title}ccitt1_title': _with('baudot', 'common_mode', 'base', _numbers),
  '${_title}ccitt2_title': _with('ita2', 'common_mode', 'base', _numbers),
  '${_title}atomicnumbers_title': _with(
    'atomicnumberstotext',
    '${_title}atomicnumbers_option_mode',
    'direction',
    _table(const {
      '${_title}atomicnumbers_option_mode_symbolstonumbers': 'to_numbers',
      '${_title}atomicnumbers_option_mode_numberstosymbols': 'to_symbols',
    }),
  ),
  'beatnik_title': _with(
    'beatnik',
    'beatnik_hint_scrabble',
    'version',
    _table(_scrabble),
  ),
  '${_title}esotericlanguage_brainfk_derivate_title': _with(
    'brainfk',
    'common_language',
    'variant',
    _brainfk,
  ),
  'chef_title': _plain('chef'),
  'cow_title': _plain('cow'),
  'deadfish_title': _with(
    'deadfish',
    'common_mode',
    'variant',
    _table(const {'deadfish_mode_left': 'idso', 'deadfish_mode_right': 'xkcd'}),
  ),
  'hohoho_title': _plain('hohoho'),
  'karol_robot_title': _plain('karol_robot'),
  'malbolge_title': _plain('malbolge'),
  'whitespace_language_title': _plain('whitespace_language'),
};

/// Ein alter Eintrag `{decoderFunctionName, options: [{name, value}]}`; `null`,
/// wenn es den Decoder oder seine Einstellung nicht mehr gibt.
MultiToolInstance? legacyDecoder(Map<String, Object?> entry) {
  final decoder = _decoders[entry['decoderFunctionName']];
  if (decoder == null) return null;
  final stored = <Object?, Object?>{
    if (entry['options'] case final List<Object?> options)
      for (final option in options)
        if (option case {'name': final String name, 'value': final value})
          name: value,
  };
  final parts = [decoder.member];
  for (final (:old, :id, :convert) in decoder.options) {
    // Ohne gespeicherten Wert galt der Startwert, der heute derselbe ist.
    if (old.isNotEmpty && !stored.containsKey(old)) continue;
    final value = convert(stored[old]);
    if (value == null) return null;
    parts.add('$id=$value');
  }
  return MultiToolInstance.read(parts.join(' '), multiToolMembers);
}

const _newDecoder = 'beghilos direction=to_digits';

/// Die Auswahl des Multi-Decoders. War sie unverändert, bleibt der Speicher
/// leer und es gilt die heutige Standardauswahl.
Future<void> importLegacyDecoders(
  KeyValueStore storage,
  Object? value,
  bool replace,
) async {
  final instances = [
    for (final record in legacyRecords(value)) ?legacyDecoder(record),
  ];
  if (instances.isEmpty) return;
  // Beghilos konnte früher nur die eine Richtung.
  final standard = standardInstances(multiToolMembers)
      .map((instance) => '$instance')
      .where((line) => line != _newDecoder);
  if (instances.join('\n') == standard.join('\n')) return;
  final data = ToolDataStore(storage, 'multi_tool');
  if (!replace && await data.read() != null) return;
  await data.write([
    for (final (i, instance) in instances.indexed)
      {'id': i + 1, 'member': instance.member.id, 'options': instance.values},
  ]);
}
