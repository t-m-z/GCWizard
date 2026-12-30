/// Decoder des Multitools als **reine Daten** (EXT-016, EXT-037).
///
/// Warum eine eigene Datei? `definition.dart` landet im Startbundle und darf
/// keine Logik importieren (TOOL-002, ADR-0026). Die Rechenfunktionen stehen
/// in `members.dart` und werden erst mit dem Tool-Modul geladen. Ein Test hält
/// beide Seiten deckungsgleich.
library;

import '../../../src/fields.dart';
import '../../../src/multitool.dart';

const _bases = ChoiceFieldKind([
  Choice('base16', 'member.base_base16'),
  Choice('base32', 'member.base_base32'),
  Choice('base58', 'member.base_base58'),
  Choice('base64', 'tool.base64'),
  Choice('base85', 'member.base_base85'),
  Choice('base91', 'member.base_base91'),
  Choice('base122', 'member.base_base122'),
]);

const _bcdCodes = ChoiceFieldKind([
  Choice('original', 'member.bcd_original'),
  Choice('aiken', 'member.bcd_aiken'),
  Choice('glixon', 'member.bcd_glixon'),
  Choice('gray', 'member.bcd_gray'),
  Choice('grayexcess', 'member.bcd_grayexcess'),
  Choice('libawcraig', 'member.bcd_libawcraig'),
  Choice('obrien', 'member.bcd_obrien'),
  Choice('petherick', 'member.bcd_petherick'),
  Choice('stibitz', 'member.bcd_stibitz'),
  Choice('tompkins', 'member.bcd_tompkins'),
  Choice('hamming', 'member.bcd_hamming'),
  Choice('biquinary', 'member.bcd_biquinary'),
  Choice('one_of_ten', 'member.bcd_one_of_ten'),
  Choice('two_of_five', 'member.bcd_two_of_five'),
  Choice('two_of_five_planet', 'member.bcd_two_of_five_planet'),
  Choice('two_of_five_postnet', 'member.bcd_two_of_five_postnet'),
]);

const _formats = ChoiceFieldKind([
  Choice('coords_utm', 'coord.utm'),
  Choice('coords_mgrs', 'coord.mgrs'),
  Choice(
    'coords_reversewhereigo_waldmeister',
    'coord.reversewherigo_waldmeister',
  ),
  Choice('coords_reversewhereigo_day1976', 'coord.reversewherigo_day1976'),
  Choice(
    'coords_reversewherigo_10y_waldmeister',
    'coord.reversewherigo_10y_waldmeister',
  ),
  Choice('coords_xyz', 'coord.xyz'),
  Choice('coords_reversewherigo_hebi63', 'coord.reversewherigo_hebi63'),
  Choice('coords_swissgrid', 'coord.swissgrid'),
  Choice('coords_swissgridplus', 'coord.swissgridplus'),
  Choice('coords_gausskrueger', 'coord.gausskrueger'),
  Choice('coords_lambert', 'coord.lambert'),
  Choice('coords_dutchgrid', 'coord.dutchgrid'),
  Choice('coords_maidenhead', 'coord.maidenhead'),
  Choice('coords_mercator', 'coord.mercator'),
  Choice('coords_naturalareacode', 'coord.naturalareacode'),
  Choice('coords_geohex', 'coord.geohex'),
  Choice('coords_geo3x3', 'coord.geo3x3'),
  Choice('coords_openlocationcode', 'coord.openlocationcode'),
  Choice('coords_makaney', 'coord.makaney'),
  Choice('coords_quadtree', 'coord.quadtree'),
  Choice('coords_slippymap', 'coord.slippymap'),
  Choice('coords_bosch', 'coord.bosch'),
  Choice('coords_gars', 'coord.gars'),
  Choice('coords_s2cellshilbert', 'coord.s2cellshilbert'),
  Choice('coords_dfcigrid', 'coord.dfcigrid'),
  Choice('coords_mapcode', 'coord.mapcode'),
  Choice('coords_geohash', 'coord.geohash'),
]);

const _phones = ChoiceFieldKind([
  Choice('simple_space_0', 'vanity_multitap.simple_space_0'),
  Choice('simple_space_1', 'vanity_multitap.simple_space_1'),
  Choice('simple_space_hash', 'vanity_multitap.simple_space_hash'),
  Choice('simple_space_asterisk', 'vanity_multitap.simple_space_asterisk'),
  Choice('motorola_cd930', 'vanity_multitap.motorola_cd930'),
  Choice('motorola_razr_v3_de', 'vanity_multitap.motorola_razr_v3_de'),
  Choice('motorola_razr_v3_bg', 'vanity_multitap.motorola_razr_v3_bg'),
  Choice('motorola_razr_v3_sr', 'vanity_multitap.motorola_razr_v3_sr'),
  Choice('motorola_razr_v3_en', 'vanity_multitap.motorola_razr_v3_en'),
  Choice('motorola_razr_v3_hr', 'vanity_multitap.motorola_razr_v3_hr'),
  Choice('motorola_razr_v3_ro', 'vanity_multitap.motorola_razr_v3_ro'),
  Choice('motorola_razr_v3_sl', 'vanity_multitap.motorola_razr_v3_sl'),
  Choice('motorola_v600_de', 'vanity_multitap.motorola_v600_de'),
  Choice('motorola_v600_extended', 'vanity_multitap.motorola_v600_extended'),
  Choice('nokia_1650_en', 'vanity_multitap.nokia_1650_en'),
  Choice('nokia_1650_de_tr', 'vanity_multitap.nokia_1650_de_tr'),
  Choice('nokia_1650_fr', 'vanity_multitap.nokia_1650_fr'),
  Choice('nokia_3210', 'vanity_multitap.nokia_3210'),
  Choice('nokia_3330', 'vanity_multitap.nokia_3330'),
  Choice('nokia_6230_en', 'vanity_multitap.nokia_6230_en'),
  Choice('nokia_6230_de', 'vanity_multitap.nokia_6230_de'),
  Choice('nokia_6230_fr', 'vanity_multitap.nokia_6230_fr'),
  Choice('nokia_6230_it', 'vanity_multitap.nokia_6230_it'),
  Choice('nokia_6230_nl', 'vanity_multitap.nokia_6230_nl'),
  Choice('nokia_6230_es', 'vanity_multitap.nokia_6230_es'),
  Choice('nokia_6230_tr', 'vanity_multitap.nokia_6230_tr'),
  Choice('nokia_6230_pt', 'vanity_multitap.nokia_6230_pt'),
  Choice('sagem_my_x_3', 'vanity_multitap.sagem_my_x_3'),
  Choice('samsung_e1120_en', 'vanity_multitap.samsung_e1120_en'),
  Choice('samsung_e1120_de', 'vanity_multitap.samsung_e1120_de'),
  Choice('samsung_e1120_nl', 'vanity_multitap.samsung_e1120_nl'),
  Choice('samsung_gt_e1170_en', 'vanity_multitap.samsung_gt_e1170_en'),
  Choice('samsung_gt_e1170_de', 'vanity_multitap.samsung_gt_e1170_de'),
  Choice('samsung_gt_e1170_it', 'vanity_multitap.samsung_gt_e1170_it'),
  Choice('samsung_gt_e1170_fr', 'vanity_multitap.samsung_gt_e1170_fr'),
  Choice('siemens_a65', 'vanity_multitap.siemens_a65'),
  Choice('siemens_a65_el', 'vanity_multitap.siemens_a65_el'),
  Choice('siemens_c75', 'vanity_multitap.siemens_c75'),
  Choice('siemens_c75_tr', 'vanity_multitap.siemens_c75_tr'),
  Choice('siemens_c75_el', 'vanity_multitap.siemens_c75_el'),
  Choice('siemens_me45', 'vanity_multitap.siemens_me45'),
  Choice('siemens_me45_el', 'vanity_multitap.siemens_me45_el'),
  Choice('siemens_s35', 'vanity_multitap.siemens_s35'),
  Choice('siemens_s55', 'vanity_multitap.siemens_s55'),
  Choice('siemens_s55_el', 'vanity_multitap.siemens_s55_el'),
  Choice('sony_ericsson_k700i', 'vanity_multitap.sony_ericsson_k700i'),
  Choice('sony_ericsson_k700i_en', 'vanity_multitap.sony_ericsson_k700i_en'),
  Choice('sony_ericsson_t300', 'vanity_multitap.sony_ericsson_t300'),
  Choice('sony_ericsson_t300_en', 'vanity_multitap.sony_ericsson_t300_en'),
]);

const _layouts = ChoiceFieldKind([
  Choice('qwerty_us_int', 'keyboard_layout.layout_qwerty_us_int'),
  Choice('qwertz_t1', 'keyboard_layout.layout_qwertz_t1'),
  Choice('fra_azerty', 'keyboard_layout.layout_fra_azerty'),
  Choice('dvorak', 'keyboard_layout.layout_dvorak'),
  Choice('dvorak_i1', 'keyboard_layout.layout_dvorak_i1'),
  Choice('dvorak_i2', 'keyboard_layout.layout_dvorak_i2'),
  Choice('dvorak_i3', 'keyboard_layout.layout_dvorak_i3'),
  Choice('dvorak_ii', 'keyboard_layout.layout_dvorak_ii'),
  Choice('ristome', 'keyboard_layout.layout_ristome'),
  Choice('neo', 'keyboard_layout.layout_neo'),
  Choice('bone', 'keyboard_layout.layout_bone'),
  Choice('colemak', 'keyboard_layout.layout_colemak'),
  Choice('fra_bepo', 'keyboard_layout.layout_fra_bepo'),
]);

const _numberRows = ChoiceFieldKind([
  Choice(
    'qwertz_ristome_dvorak',
    'keyboard_numbers.name_qwertz_ristome_dvorak',
  ),
  Choice('neo', 'keyboard_numbers.name_neo'),
  Choice('neo_3', 'keyboard_numbers.name_neo_3'),
  Choice('neo_5', 'keyboard_numbers.name_neo_5'),
  Choice('neo_6', 'keyboard_numbers.name_neo_6'),
  Choice('fra_azerty', 'keyboard_numbers.name_fra_azerty'),
  Choice('fra_bepo', 'keyboard_numbers.name_fra_bepo'),
  Choice(
    'qwerty_us_int_colemak_dvorak',
    'keyboard_numbers.name_qwerty_us_int_colemak_dvorak',
  ),
  Choice('iphone_de', 'keyboard_numbers.name_iphone_de'),
  Choice('iphone_en', 'keyboard_numbers.name_iphone_en'),
  Choice('iphone_1', 'keyboard_numbers.name_iphone_1'),
  Choice('iphone_2', 'keyboard_numbers.name_iphone_2'),
  Choice('iphone_3', 'keyboard_numbers.name_iphone_3'),
  Choice('android_de', 'keyboard_numbers.name_android_de'),
  Choice('android_en', 'keyboard_numbers.name_android_en'),
  Choice('android_samsung_1', 'keyboard_numbers.name_android_samsung_1'),
  Choice('android_samsung_2', 'keyboard_numbers.name_android_samsung_2'),
  Choice('android_samsung_3', 'keyboard_numbers.name_android_samsung_3'),
  Choice('android_samsung_4', 'keyboard_numbers.name_android_samsung_4'),
]);

const _keySets = ChoiceFieldKind([
  Choice('cursors', 'wasd.keys_cursors'),
  Choice('nwse', 'wasd.keys_nwse'),
  Choice('nwso', 'wasd.keys_nwso'),
  Choice('arrows', 'wasd.keys_arrows'),
  Choice('wasd', 'wasd.keys_wasd'),
  Choice('uldr', 'wasd.keys_uldr'),
  Choice('olur', 'wasd.keys_olur'),
  Choice('esdf', 'wasd.keys_esdf'),
  Choice('wqse', 'wasd.keys_wqse'),
  Choice('ijmk', 'wasd.keys_ijmk'),
  Choice('vlzr', 'wasd.keys_vlzr'),
  Choice('numeric', 'wasd.keys_numeric'),
]);

const _scrabble = ChoiceFieldKind([
  Choice('en', 'scrabble.version_en'),
  Choice('en_super', 'scrabble.version_en_super'),
  Choice('de', 'scrabble.version_de'),
  Choice('de_gender', 'scrabble.version_de_gender'),
  Choice('de_1955', 'scrabble.version_de_1955'),
  Choice('de_1955_1987', 'scrabble.version_de_1955_1987'),
  Choice('de_north_america', 'scrabble.version_de_north_america'),
  Choice('nl', 'scrabble.version_nl'),
  Choice('fr', 'scrabble.version_fr'),
  Choice('es', 'scrabble.version_es'),
  Choice('es_north_america', 'scrabble.version_es_north_america'),
  Choice('it', 'scrabble.version_it'),
  Choice('cs', 'scrabble.version_cs'),
  Choice('sk', 'scrabble.version_sk'),
  Choice('sk_until_2013', 'scrabble.version_sk_until_2013'),
  Choice('ga', 'scrabble.version_ga'),
  Choice('pl', 'scrabble.version_pl'),
  Choice('pl_until_2000', 'scrabble.version_pl_until_2000'),
  Choice('pt', 'scrabble.version_pt'),
  Choice('fi', 'scrabble.version_fi'),
  Choice('sv', 'scrabble.version_sv'),
  Choice('klingon', 'scrabble.version_klingon'),
]);

const _brainfk = ChoiceFieldKind([
  Choice('original', 'brainfk.variant_original'),
  Choice('aaa', 'brainfk.variant_aaa'),
  Choice('alphk', 'brainfk.variant_alphk'),
  Choice('binaryfk', 'brainfk.variant_binaryfk'),
  Choice('blub', 'brainfk.variant_blub'),
  Choice('btjzxgquartfrqifjlv', 'brainfk.variant_btjzxgquartfrqifjlv'),
  Choice('colonoscopy', 'brainfk.variant_colonoscopy'),
  Choice('detailedfk', 'brainfk.variant_detailedfk'),
  Choice('exclamation_fk', 'brainfk.variant_exclamation_fk'),
  Choice('fkbees', 'brainfk.variant_fkbees'),
  Choice('fluffle_puff', 'brainfk.variant_fluffle_puff'),
  Choice('german', 'brainfk.variant_german'),
  Choice('gibmerol', 'brainfk.variant_gibmerol'),
  Choice('htpf', 'brainfk.variant_htpf'),
  Choice('k_on_fk', 'brainfk.variant_k_on_fk'),
  Choice('kenny_speak', 'brainfk.variant_kenny_speak'),
  Choice('mierda', 'brainfk.variant_mierda'),
  Choice('morsefk', 'brainfk.variant_morsefk'),
  Choice('nagawooski', 'brainfk.variant_nagawooski'),
  Choice('nak', 'brainfk.variant_nak'),
  Choice('omam', 'brainfk.variant_omam'),
  Choice('ook', 'brainfk.variant_ook'),
  Choice('psscript', 'brainfk.variant_psscript'),
  Choice('pewlang', 'brainfk.variant_pewlang'),
  Choice('pikalang', 'brainfk.variant_pikalang'),
  Choice('reversefk', 'brainfk.variant_reversefk'),
  Choice('revolution_9', 'brainfk.variant_revolution_9'),
  Choice('roadrunner', 'brainfk.variant_roadrunner'),
  Choice('screamcode', 'brainfk.variant_screamcode'),
  Choice('short_ook', 'brainfk.variant_short_ook'),
  Choice('ternary', 'brainfk.variant_ternary'),
  Choice('triplet', 'brainfk.variant_triplet'),
  Choice('uwu', 'brainfk.variant_uwu'),
  Choice('wepmlrio', 'brainfk.variant_wepmlrio'),
  Choice('zzz', 'brainfk.variant_zzz'),
]);

const _numbers = ChoiceFieldKind([
  Choice('decimal', 'teletypewriter.decimal'),
  Choice('binary', 'teletypewriter.binary'),
]);

/// Wert des ersten Buchstabens im Schlüssel.
const _firstValueRange = IntegerFieldKind(min: -999, max: 999);

/// Ein neuer Decoder beginnt **hier** und bekommt dann seine Funktion in
/// `members.dart`. Reihenfolge und Einstellungen der Standardauswahl stammen aus
/// der alten App.
const List<MultiToolMember> multiToolMembers = [
  MultiToolMember(
    Choice('rotation', 'tool.rotation_general'),
    options: [
      FieldSpec(
        'shift',
        'rotation_general.key',
        IntegerFieldKind(min: 1, max: 25),
        defaultValue: 13,
      ),
    ],
    presets: [
      {'shift': 1},
      {'shift': 2},
      {'shift': 3},
      {'shift': 4},
      {'shift': 5},
      {'shift': 6},
      {'shift': 7},
      {'shift': 8},
      {'shift': 9},
      {'shift': 10},
      {'shift': 11},
      {'shift': 12},
      {'shift': 13},
      {'shift': 14},
      {'shift': 15},
      {'shift': 16},
      {'shift': 17},
      {'shift': 18},
      {'shift': 19},
      {'shift': 20},
      {'shift': 21},
      {'shift': 22},
      {'shift': 23},
      {'shift': 24},
      {'shift': 25},
    ],
  ),
  MultiToolMember(Choice('rot5', 'member.rotation_rot5')),
  MultiToolMember(Choice('rot18', 'member.rotation_rot18')),
  MultiToolMember(Choice('rot47', 'member.rotation_rot47')),
  MultiToolMember(Choice('reverse', 'tool.reverse')),
  MultiToolMember(Choice('atbash', 'tool.atbash')),
  MultiToolMember(
    Choice('alphabet_values', 'tool.alphabet_values'),
    options: [
      FieldSpec(
        'alphabet',
        'alphabet_values.alphabet',
        ChoiceFieldKind([
          Choice('az', 'alphabet.az'),
          Choice('de', 'alphabet.de'),
          Choice('de_ae', 'alphabet.de_ae'),
          Choice('de_sum', 'alphabet.de_sum'),
          Choice('da', 'alphabet.da'),
          Choice('en', 'alphabet.en'),
          Choice('fr', 'alphabet.fr'),
          Choice('fr_sum', 'alphabet.fr_sum'),
          Choice('pl', 'alphabet.pl'),
          Choice('es_ch', 'alphabet.es_ch'),
          Choice('es', 'alphabet.es'),
          Choice('el', 'alphabet.el'),
          Choice('el_accents', 'alphabet.el_accents'),
          Choice('ru', 'alphabet.ru'),
        ]),
        defaultValue: 'az',
      ),
    ],
  ),
  MultiToolMember(Choice('asciivalues', 'tool.asciivalues')),
  MultiToolMember(
    Choice('romannumbers', 'tool.romannumbers'),
    options: [
      FieldSpec(
        'rule',
        'multi_tool.rule',
        ChoiceFieldKind([
          Choice('subtraction', 'romannumbers.subtraction'),
          Choice('addition', 'romannumbers.addition'),
        ]),
        defaultValue: 'subtraction',
      ),
    ],
    presets: [
      {},
      {'rule': 'addition'},
    ],
  ),
  MultiToolMember(Choice('chronogram', 'tool.chronogram')),
  MultiToolMember(
    Choice('vanity_multitap', 'tool.vanity_multitap'),
    options: [
      FieldSpec(
        'model',
        'vanity_multitap.model',
        _phones,
        defaultValue: 'simple_space_0',
      ),
    ],
  ),
  MultiToolMember(
    Choice('vanity_words_search', 'tool.vanity_words_search'),
    options: [phoneWordLanguageField],
  ),
  MultiToolMember(
    Choice('numeralbases', 'tool.numeralbases'),
    options: [
      FieldSpec(
        'from',
        'multi_tool.from',
        IntegerFieldKind(min: 2, max: 62),
        defaultValue: 16,
      ),
    ],
    presets: [
      {'from': 2},
      {'from': 3},
      {'from': 8},
      {'from': 16},
    ],
  ),
  MultiToolMember(
    Choice('base', 'tool.base'),
    options: [
      FieldSpec('base', 'multi_tool.code', _bases, defaultValue: 'base64'),
    ],
    presets: [
      {'base': 'base16'},
      {'base': 'base32'},
      {'base': 'base64'},
      {'base': 'base85'},
    ],
  ),
  MultiToolMember(
    Choice('coordinate', 'multi_tool.coordinate'),
    options: [
      FieldSpec(
        'format',
        'multi_tool.format',
        _formats,
        defaultValue: 'coords_utm',
      ),
    ],
    presets: [
      {'format': 'coords_utm'},
      {'format': 'coords_mgrs'},
      {'format': 'coords_xyz'},
      {'format': 'coords_maidenhead'},
      {'format': 'coords_naturalareacode'},
      {'format': 'coords_lambert'},
      {'format': 'coords_geohex'},
      {'format': 'coords_geo3x3'},
      {'format': 'coords_makaney'},
      {'format': 'coords_openlocationcode'},
      {'format': 'coords_quadtree'},
      {'format': 'coords_reversewhereigo_waldmeister'},
      {'format': 'coords_reversewhereigo_day1976'},
      {'format': 'coords_reversewherigo_10y_waldmeister'},
      {'format': 'coords_bosch'},
      {'format': 'coords_gars'},
      {'format': 'coords_s2cellshilbert'},
    ],
  ),
  MultiToolMember(
    Choice('vigenere', 'tool.vigenere'),
    key: DecoderKey.required,
    options: [
      FieldSpec(
        'first_value',
        'vigenere.first_value',
        _firstValueRange,
        defaultValue: 0,
      ),
    ],
  ),
  MultiToolMember(
    Choice('playfair', 'tool.playfair'),
    key: DecoderKey.required,
    options: [squareMergeField],
  ),
  MultiToolMember(
    Choice('polybios', 'tool.polybios'),
    key: DecoderKey.optional,
    options: [squareMergeField],
  ),
  MultiToolMember(Choice('tapir', 'tool.tapir')),
  MultiToolMember(Choice('echo', 'tool.echo'), key: DecoderKey.optional),
  MultiToolMember(Choice('pokemon_code', 'tool.pokemon_code')),
  MultiToolMember(
    Choice('keyboard_numbers', 'tool.keyboard_numbers'),
    options: [
      FieldSpec(
        'keyboard',
        'keyboard_numbers.keyboard',
        _numberRows,
        defaultValue: 'qwertz_ristome_dvorak',
      ),
    ],
  ),
  MultiToolMember(
    Choice('enclosedareas', 'tool.enclosedareas'),
    options: [
      FieldSpec(
        'four',
        'multi_tool.four',
        ChoiceFieldKind([
          Choice('closed', 'multi_tool.four_closed'),
          Choice('open', 'multi_tool.four_open'),
        ]),
        defaultValue: 'closed',
      ),
    ],
  ),
  MultiToolMember(
    Choice('gccode', 'tool.gccode'),
    options: [
      FieldSpec(
        'direction',
        'multi_tool.direction',
        ChoiceFieldKind([
          Choice('to_code', 'multi_tool.gccode_to_code'),
          Choice('to_id', 'multi_tool.gccode_to_id'),
        ]),
        defaultValue: 'to_code',
      ),
    ],
    presets: [
      {},
      {'direction': 'to_id'},
    ],
  ),
  MultiToolMember(
    Choice('segmentdisplay', 'multi_tool.segmentdisplay'),
    options: [
      FieldSpec(
        'segments',
        'multi_tool.segments',
        ChoiceFieldKind([
          Choice('7', 'multi_tool.segments_7'),
          Choice('14', 'multi_tool.segments_14'),
          Choice('16', 'multi_tool.segments_16'),
        ]),
        defaultValue: '7',
      ),
    ],
    presets: [
      {},
      {'segments': '14'},
      {'segments': '16'},
    ],
  ),
  MultiToolMember(
    Choice('wasd', 'tool.wasd'),
    options: [FieldSpec('keys', 'wasd.keys', _keySets, defaultValue: 'nwse')],
  ),
  MultiToolMember(
    Choice('beghilos', 'tool.beghilos'),
    options: [
      FieldSpec(
        'direction',
        'multi_tool.direction',
        ChoiceFieldKind([
          Choice('to_digits', 'multi_tool.beghilos_to_digits'),
          Choice('to_letters', 'multi_tool.beghilos_to_letters'),
        ]),
        defaultValue: 'to_digits',
      ),
    ],
    presets: [
      {},
      {'direction': 'to_letters'},
    ],
  ),
  MultiToolMember(
    Choice('onetimepad', 'tool.onetimepad'),
    key: DecoderKey.required,
    options: [
      FieldSpec(
        'first_value',
        'onetimepad.first_value',
        _firstValueRange,
        defaultValue: 1,
      ),
    ],
  ),
  MultiToolMember(Choice('kenny', 'tool.kenny')),
  MultiToolMember(
    Choice('ragbaby', 'tool.ragbaby'),
    key: DecoderKey.required,
    options: [
      FieldSpec(
        'alphabet',
        'ragbaby.alphabet',
        ChoiceFieldKind([
          Choice('24', 'ragbaby.alphabet_24'),
          Choice('26', 'ragbaby.alphabet_26'),
          Choice('36', 'ragbaby.alphabet_36'),
        ]),
        defaultValue: '24',
      ),
    ],
  ),
  MultiToolMember(Choice('binary2image', 'tool.binary2image')),
  MultiToolMember(Choice('braille', 'multi_tool.braille')),
  MultiToolMember(
    Choice('bacon', 'tool.bacon'),
    options: [
      FieldSpec(
        'signs',
        'bacon.signs',
        ChoiceFieldKind([
          Choice('ab', 'bacon.signs_ab'),
          Choice('01', 'bacon.signs_01'),
        ]),
        defaultValue: 'ab',
      ),
    ],
    presets: [
      {},
      {'signs': '01'},
    ],
  ),
  MultiToolMember(
    Choice('bcd', 'tool.bcd'),
    options: [
      FieldSpec('code', 'multi_tool.code', _bcdCodes, defaultValue: 'original'),
    ],
  ),
  MultiToolMember(
    Choice('baudot', 'member.teletypewriter_baudot'),
    options: [
      FieldSpec(
        'base',
        'teletypewriter.base',
        _numbers,
        defaultValue: 'binary',
      ),
    ],
  ),
  MultiToolMember(
    Choice('ita2', 'member.teletypewriter_ita2'),
    options: [
      FieldSpec(
        'base',
        'teletypewriter.base',
        _numbers,
        defaultValue: 'binary',
      ),
    ],
  ),
  MultiToolMember(
    Choice('keyboard_layout', 'tool.keyboard_layout'),
    options: [
      FieldSpec(
        'from',
        'keyboard_layout.from',
        _layouts,
        defaultValue: 'qwerty_us_int',
      ),
      FieldSpec(
        'to',
        'keyboard_layout.to',
        _layouts,
        defaultValue: 'qwertz_t1',
      ),
    ],
  ),
  MultiToolMember(
    Choice('beatnik', 'tool.beatnik'),
    key: DecoderKey.optional,
    options: [
      FieldSpec('version', 'beatnik.version', _scrabble, defaultValue: 'en'),
    ],
  ),
  MultiToolMember(
    Choice('brainfk', 'tool.brainfk'),
    key: DecoderKey.optional,
    options: [
      FieldSpec(
        'variant',
        'brainfk.variant',
        _brainfk,
        defaultValue: 'original',
      ),
    ],
  ),
  MultiToolMember(Choice('chef', 'tool.chef'), key: DecoderKey.optional),
  MultiToolMember(Choice('cow', 'tool.cow'), key: DecoderKey.optional),
  MultiToolMember(
    Choice('deadfish', 'tool.deadfish'),
    key: DecoderKey.optional,
    options: [
      FieldSpec(
        'variant',
        'deadfish.variant',
        ChoiceFieldKind([
          Choice('idso', 'deadfish.variant_idso'),
          Choice('xkcd', 'deadfish.variant_xkcd'),
        ]),
        defaultValue: 'idso',
      ),
    ],
  ),
  MultiToolMember(Choice('hohoho', 'tool.hohoho'), key: DecoderKey.optional),
  MultiToolMember(
    Choice('karol_robot', 'tool.karol_robot'),
    key: DecoderKey.optional,
  ),
  MultiToolMember(
    Choice('malbolge', 'tool.malbolge'),
    key: DecoderKey.optional,
  ),
  MultiToolMember(
    Choice('whitespace_language', 'tool.whitespace_language'),
    key: DecoderKey.optional,
  ),
  MultiToolMember(
    Choice('atomicnumberstotext', 'tool.atomicnumberstotext'),
    options: [
      FieldSpec(
        'direction',
        'multi_tool.direction',
        ChoiceFieldKind([
          Choice('to_numbers', 'multi_tool.atomic_to_numbers'),
          Choice('to_symbols', 'multi_tool.atomic_to_symbols'),
        ]),
        defaultValue: 'to_numbers',
      ),
    ],
    presets: [
      {},
      {'direction': 'to_symbols'},
    ],
  ),
];
