/// Buchstaben der Reisezugwagen (ARC-027): Gattung und Bauart.
library;

const _categories = <String, String>{
  'A': 'uic.passenger_letters_category_a',
  'B': 'uic.passenger_letters_category_b',
  'AB': 'uic.passenger_letters_category_ab',
  'AR': 'uic.passenger_letters_category_ar',
  'BR': 'uic.passenger_letters_category_br',
  'AD': 'uic.passenger_letters_category_ad',
  'BD': 'uic.passenger_letters_category_bd',
  'D': 'uic.passenger_letters_category_d',
  'DD': 'uic.passenger_letters_category_dd',
  'S': 'uic.passenger_letters_category_s',
  'Salon': 'uic.passenger_letters_category_salon',
  'SR': 'uic.passenger_letters_category_sr',
  'WLA': 'uic.passenger_letters_category_wla',
  'WLB': 'uic.passenger_letters_category_wlb',
  'WLAB': 'uic.passenger_letters_category_wlab',
  'WR': 'uic.passenger_letters_category_wr',
  'KA': 'uic.passenger_letters_category_ka',
  'KB': 'uic.passenger_letters_category_kb',
  'KD': 'uic.passenger_letters_category_kd',
  'Z': 'uic.passenger_letters_category_z',
};

const _nationalCategories = <String, Map<String, String>>{
  '50': {'DD': 'uic.passenger_letters_category_50_dd'},
  '74': {
    'F': 'uic.passenger_letters_category_74_f',
    'R': 'uic.passenger_letters_category_74_r',
  },
  '76': {'FR': 'uic.passenger_letters_category_76_fr'},
  '80': {
    'DA': 'uic.passenger_letters_category_80_da',
    'DB': 'uic.passenger_letters_category_80_db',
    'DAB': 'uic.passenger_letters_category_80_dab',
    'Post': 'uic.passenger_letters_category_80_post',
    'BPost': 'uic.passenger_letters_category_80_bpost',
    'DPost': 'uic.passenger_letters_category_80_dpost',
    'WG': 'uic.passenger_letters_category_80_wg',
    'WGS': 'uic.passenger_letters_category_80_wgs',
  },
  '81': {
    'F': 'uic.passenger_letters_category_81_f',
    'Post': 'uic.passenger_letters_category_81_post',
  },
  '85': {
    'S': 'uic.passenger_letters_category_85_s',
    'Z': 'uic.passenger_letters_category_85_z',
  },
};

const _classifications = <String, Map<String, String>>{
  '50': {
    'b': 'uic.passenger_letters_classification_dr_b',
    'f': 'uic.passenger_letters_classification_dr_f',
    'tr': 'uic.passenger_letters_classification_dr_tr',
    'v': 'uic.passenger_letters_classification_dr_v',
    'w': 'uic.passenger_letters_classification_dr_w',
    'z': 'uic.passenger_letters_classification_dr_z',
  },
  '80': {
    'a': 'uic.passenger_letters_classification_db_a',
    'aa': 'uic.passenger_letters_classification_db_aa',
    'b': 'uic.passenger_letters_classification_db_b',
    'c': 'uic.passenger_letters_classification_db_c',
    'd': 'uic.passenger_letters_classification_db_d',
    'e': 'uic.passenger_letters_classification_db_e',
    'ee': 'uic.passenger_letters_classification_db_ee',
    'f': 'uic.passenger_letters_classification_db_f',
    'g': 'uic.passenger_letters_classification_db_g',
    'h': 'uic.passenger_letters_classification_db_h',
    'i': 'uic.passenger_letters_classification_db_i',
    'k': 'uic.passenger_letters_classification_db_k',
    'l': 'uic.passenger_letters_classification_db_l',
    'm': 'uic.passenger_letters_classification_db_m',
    'mm': 'uic.passenger_letters_classification_db_mm',
    'n': 'uic.passenger_letters_classification_db_n',
    'o': 'uic.passenger_letters_classification_db_o',
    'p': 'uic.passenger_letters_classification_db_p',
    'q': 'uic.passenger_letters_classification_db_q',
    'r': 'uic.passenger_letters_classification_db_r',
    's': 'uic.passenger_letters_classification_db_s',
    'u': 'uic.passenger_letters_classification_db_u',
    'uu': 'uic.passenger_letters_classification_db_uu',
    'v': 'uic.passenger_letters_classification_db_v',
    'w': 'uic.passenger_letters_classification_db_w',
    'x': 'uic.passenger_letters_classification_db_x',
    'y': 'uic.passenger_letters_classification_db_y',
    'z': 'uic.passenger_letters_classification_db_z',
  },
  '81': {
    'b': 'uic.passenger_letters_classification_oebb_b',
    'c': 'uic.passenger_letters_classification_oebb_c',
    'e': 'uic.passenger_letters_classification_oebb_e',
    'f': 'uic.passenger_letters_classification_oebb_f',
    'h': 'uic.passenger_letters_classification_oebb_h',
    'i': 'uic.passenger_letters_classification_oebb_i',
    'ip': 'uic.passenger_letters_classification_oebb_ip',
    'l': 'uic.passenger_letters_classification_oebb_l',
    'm': 'uic.passenger_letters_classification_oebb_m',
    'o': 'uic.passenger_letters_classification_oebb_o',
    'p': 'uic.passenger_letters_classification_oebb_p',
    's': 'uic.passenger_letters_classification_oebb_s',
    'ü': 'uic.passenger_letters_classification_oebb_ue',
    'v': 'uic.passenger_letters_classification_oebb_v',
    'w': 'uic.passenger_letters_classification_oebb_w',
    'x': 'uic.passenger_letters_classification_oebb_x',
    'y': 'uic.passenger_letters_classification_oebb_y',
    'z': 'uic.passenger_letters_classification_oebb_z',
    '-dl': 'uic.passenger_letters_classification_oebb_hyphen_dl',
    '-ds': 'uic.passenger_letters_classification_oebb_hyphen_ds',
    '-k': 'uic.passenger_letters_classification_oebb_hyphen_k',
    '-l': 'uic.passenger_letters_classification_oebb_hyphen_l',
    '-s': 'uic.passenger_letters_classification_oebb_hyphen_s',
    '/s': 'uic.passenger_letters_classification_oebb_slash_s',
    '/sz': 'uic.passenger_letters_classification_oebb_slash_sz',
    'T': 'uic.passenger_letters_classification_oebb_t',
    'ET': 'uic.passenger_letters_classification_oebb_et',
    'ES': 'uic.passenger_letters_classification_oebb_es',
    'VT': 'uic.passenger_letters_classification_oebb_vt',
    'VS': 'uic.passenger_letters_classification_oebb_vs',
  },
  '85': {
    'b': 'uic.passenger_letters_classification_85_b',
    'c': 'uic.passenger_letters_classification_85_c',
    'i': 'uic.passenger_letters_classification_85_i',
    'm': 'uic.passenger_letters_classification_85_m',
    'p': 'uic.passenger_letters_classification_85_p',
    'r': 'uic.passenger_letters_classification_85_r',
    's': 'uic.passenger_letters_classification_85_s',
    't': 'uic.passenger_letters_classification_85_t',
    'ü': 'uic.passenger_letters_classification_85_ue',
  },
};

/// Bedeutung der Buchstaben [letters] eines Wagens aus dem Land [country]. Was
/// unbekannt ist, wird übersprungen.
///
/// Die Deutsche Reichsbahn (50) nutzte auch die Buchstaben der Bundesbahn.
Map<String, String> passengerLetterMeanings(String country, String letters) {
  Map<String, String> merged(Map<String, Map<String, String>> national) => {
    if (country == '50') ...?national['80'],
    ...?national[country],
  };
  final categories = {..._categories, ...merged(_nationalCategories)};
  final category = _longestFirst(categories.keys)
      .where(letters.startsWith)
      .firstOrNull;
  final result = {if (category != null) category: categories[category]!};
  final rest = letters.substring(category?.length ?? 0);

  final classifications = merged(_classifications);
  // Bei der ÖBB haben Buchstaben nach `-` und `/` eine eigene Bedeutung.
  final parts = country == '81'
      ? RegExp('[-/]?[^-/]*').allMatches(rest).map((m) => m[0]!)
      : [rest];
  for (final part in parts) {
    final prefix = part.startsWith(RegExp('[-/]')) && country == '81'
        ? part[0]
        : '';
    final keys = _longestFirst([
      for (final key in classifications.keys)
        if (prefix.isEmpty
            ? !key.startsWith(RegExp('[-/]'))
            : key.startsWith(prefix))
          key.substring(prefix.length),
    ]);
    var open = part.substring(prefix.length);
    while (open.isNotEmpty) {
      final key = keys.where(open.startsWith).firstOrNull;
      if (key != null) result['$prefix$key'] = classifications['$prefix$key']!;
      open = open.substring(key?.length ?? 1);
    }
  }
  return result;
}

List<String> _longestFirst(Iterable<String> keys) =>
    keys.toList()..sort((a, b) => b.length.compareTo(a.length));
