/// Gattung und Bauart der Güterwagen (ARC-027).
library;

import 'freight_index_letters.dart';

/// Ziffer 5 je Gattung.
const freightCategories = {
  'E': '5',
  'F': '6',
  'G': '1',
  'H': '2',
  'I': '8',
  'K': '3',
  'L': '4',
  'O': '3',
  'R': '3',
  'S': '4',
  'T': '0',
  'U': '9',
  'Z': '7',
};

/// Gattungsbuchstabe zum Ziffernblock [digits] (Ziffern 5 bis 8).
String freightCategory(String digits) => switch ((digits[0], digits[1])) {
  ('3', '7') => 'O',
  ('3', '5' || '6' || '8' || '9') => 'R',
  ('3', _) => 'K',
  ('4', '5' || '6' || '7' || '8' || '9') => 'S',
  ('4', _) => 'L',
  (final first, _) =>
    freightCategories.entries.firstWhere((c) => c.value == first).key,
};

/// Zerlegt Kennbuchstaben in Gruppen: `bbins` in `bb`, `i`, `n`, `s`.
List<String> letterGroups(String letters) => [
  for (final match in RegExp(r'(.)\1*').allMatches(letters)) match[0]!,
];

/// Ziffernblöcke zu einer Bauart wie `Hbills` oder, für alle Gattungen, `bills`.
/// Auf die Reihenfolge der Kennbuchstaben kommt es nicht an.
List<String> freightNumbers(String letters) {
  final category = letters.startsWith(RegExp('[A-Z]')) ? letters[0] : null;
  String sorted(String text) => (letterGroups(text)..sort()).join(' ');
  final wanted = sorted(category == null ? letters : letters.substring(1));
  return [
    for (final MapEntry(:key, :value) in freightIndexLetters.entries)
      if ((category == null || freightCategory(key) == category) &&
          sorted(value) == wanted)
        key,
  ];
}

/// Bedeutung der Kennbuchstaben [letters] eines Wagens der Gattung [category]:
/// Gruppe und Textschlüssel. [country] ist der Ländercode; t bis z legt jedes
/// Land selbst fest.
List<(String, String)> freightLetterMeanings(
  String category,
  String letters, [
  String? country,
]) {
  final groups = letterGroups(letters);
  final wagon = {category, ...groups};
  return [
    for (final group in groups)
      (
        group,
        _meaning({
              ...?_national[country]?[group],
              ...?_international[group],
            }, wagon) ??
            (group.compareTo('t') >= 0
                ? 'uic.national_letter'
                : 'uic.unknown_letter'),
      ),
  ];
}

/// Die genaueste passende Bedeutung: `Ga` geht vor `G`.
String? _meaning(Map<String, List<String>> meanings, Set<String> wagon) {
  String? best;
  var length = 0;
  for (final MapEntry(:key, :value) in meanings.entries) {
    for (final wagons in value) {
      if (wagons.length > length && wagon.containsAll(letterGroups(wagons))) {
        best = key;
        length = wagons.length;
      }
    }
  }
  return best;
}

/// Je Kennbuchstabe: Bedeutung und die Wagen, für die sie gilt.
const _international = <String, Map<String, List<String>>>{
  'a': {
    'uic.freight_codes_a_1': ['E', 'F', 'G', 'H', 'I', 'T', 'U', 'Z'],
    'uic.freight_codes_a_2': ['L', 'O'],
    'uic.freight_codes_a_3': ['S'],
  },
  'aa': {
    'uic.freight_codes_aa_1': ['E', 'F', 'G', 'H', 'T', 'U', 'Z'],
    'uic.freight_codes_aa_2': ['L'],
    'uic.freight_codes_aa_3': ['S'],
  },
  'aaa': {
    'uic.freight_codes_aaa_1': ['S'],
  },
  'b': {
    'uic.freight_codes_b_1': ['F'],
    'uic.freight_codes_b_2': ['G'],
    'uic.freight_codes_b_3': ['H'],
    'uic.freight_codes_b_4': ['T'],
    'uic.freight_codes_b_5': ['Ga', 'Ta'],
    'uic.freight_codes_b_6': ['Ha'],
    'uic.freight_codes_b_7': ['I'],
    'uic.freight_codes_b_8': ['K'],
    'uic.freight_codes_b_9': ['L', 'S'],
  },
  'bb': {
    'uic.freight_codes_bb_1': ['H'],
    'uic.freight_codes_bb_2': ['Ha'],
    'uic.freight_codes_bb_3': ['I'],
  },
  'c': {
    'uic.freight_codes_c_1': ['E'],
    'uic.freight_codes_c_2': ['F'],
    'uic.freight_codes_c_3': ['H', 'T'],
    'uic.freight_codes_c_4': ['I'],
    'uic.freight_codes_c_5': ['L', 'S'],
    'uic.freight_codes_c_6': ['U', 'Z'],
  },
  'cc': {
    'uic.freight_codes_cc_1': ['F'],
    'uic.freight_codes_cc_2': ['H'],
  },
  'd': {
    'uic.freight_codes_d_1': ['H'],
    'uic.freight_codes_d_2': ['I'],
    'uic.freight_codes_d_3': ['L', 'S'],
    'uic.freight_codes_d_4': ['T', 'U'],
  },
  'dd': {
    'uic.freight_codes_dd_1': ['T', 'U'],
  },
  'e': {
    'uic.freight_codes_e_1': ['H'],
    'uic.freight_codes_e_2': ['I'],
    'uic.freight_codes_e_3': ['L', 'S'],
    'uic.freight_codes_e_4': ['R'],
    'uic.freight_codes_e_5': ['T'],
    'uic.freight_codes_e_6': ['Z'],
  },
  'ee': {
    'uic.freight_codes_ee_1': ['H'],
  },
  'f': {
    'uic.freight_codes_f_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'ff': {
    'uic.freight_codes_ff_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'fff': {
    'uic.freight_codes_fff_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'g': {
    'uic.freight_codes_g_1': ['G', 'H', 'T', 'U'],
    'uic.freight_codes_g_2': ['I'],
    'uic.freight_codes_g_3': ['K', 'L', 'R'],
    'uic.freight_codes_g_4': ['S'],
    'uic.freight_codes_g_5': ['Z'],
  },
  'gg': {
    'uic.freight_codes_gg_1': ['I'],
    'uic.freight_codes_gg_2': ['S'],
  },
  'h': {
    'uic.freight_codes_h_1': ['G', 'H'],
    'uic.freight_codes_h_2': ['I'],
    'uic.freight_codes_h_3': ['L', 'R', 'S', 'T'],
  },
  'hh': {
    'uic.freight_codes_hh_1': ['L', 'R', 'S', 'T'],
  },
  'i': {
    'uic.freight_codes_i_1': ['H', 'T'],
    'uic.freight_codes_i_2': ['I'],
    'uic.freight_codes_i_3': ['K', 'L', 'R', 'S'],
    'uic.freight_codes_i_4': ['U'],
    'uic.freight_codes_i_5': ['Z'],
  },
  'ii': {
    'uic.freight_codes_ii_1': ['H'],
    'uic.freight_codes_ii_2': ['I'],
  },
  'j': {
    'uic.freight_codes_j_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'k': {
    'uic.freight_codes_k_1': [
      'E',
      'F',
      'G',
      'H',
      'K',
      'L',
      'La',
      'O',
      'T',
      'U',
      'Z',
    ],
    'uic.freight_codes_k_2': [
      'Ea',
      'Fa',
      'Ga',
      'Ha',
      'Laa',
      'R',
      'S',
      'Ta',
      'Ua',
      'Za',
    ],
    'uic.freight_codes_k_3': [
      'Eaa',
      'Faa',
      'Gaa',
      'Haa',
      'Sa',
      'Saa',
      'Taa',
      'Uaa',
      'Zaa',
    ],
    'uic.freight_codes_k_4': ['I'],
    'uic.freight_codes_k_5': ['Ia'],
  },
  'kk': {
    'uic.freight_codes_kk_1': [
      'E',
      'F',
      'G',
      'H',
      'K',
      'L',
      'La',
      'O',
      'T',
      'U',
      'Z',
    ],
    'uic.freight_codes_kk_2': [
      'Ea',
      'Fa',
      'Ga',
      'Ha',
      'Laa',
      'R',
      'S',
      'Ta',
      'Ua',
      'Za',
    ],
    'uic.freight_codes_kk_3': [
      'Eaa',
      'Faa',
      'Gaa',
      'Haa',
      'Sa',
      'Saa',
      'Taa',
      'Uaa',
      'Zaa',
    ],
  },
  'l': {
    'uic.freight_codes_l_1': ['E'],
    'uic.freight_codes_l_2': ['F', 'T', 'U'],
    'uic.freight_codes_l_3': ['G'],
    'uic.freight_codes_l_4': ['H'],
    'uic.freight_codes_l_5': ['I'],
    'uic.freight_codes_l_6': ['K', 'L', 'O', 'R', 'S'],
  },
  'll': {
    'uic.freight_codes_ll_1': ['F', 'T', 'U'],
    'uic.freight_codes_ll_2': ['H'],
  },
  'm': {
    'uic.freight_codes_m_1': ['E'],
    'uic.freight_codes_m_2': ['Ea', 'Eaa'],
    'uic.freight_codes_m_3': ['G', 'H', 'T'],
    'uic.freight_codes_m_4': ['Ga', 'Gaa', 'Ha', 'Haa', 'Ta', 'Taa'],
    'uic.freight_codes_m_5': ['I'],
    'uic.freight_codes_m_6': ['Ia'],
    'uic.freight_codes_m_7': ['K', 'O', 'L'],
    'uic.freight_codes_m_8': ['R', 'S'],
    'uic.freight_codes_m_9': ['La', 'Laa', 'Sa', 'Saa'],
    'uic.freight_codes_m_10': ['Sr'],
  },
  'mm': {
    'uic.freight_codes_mm_1': ['K', 'O', 'L'],
    'uic.freight_codes_mm_2': ['R', 'S'],
    'uic.freight_codes_mm_3': ['La', 'Laa', 'Sa', 'Saa'],
  },
  'n': {
    'uic.freight_codes_n_1': ['I'],
    'uic.freight_codes_n_2': ['H'],
    'uic.freight_codes_n_3': ['E', 'G', 'K', 'L', 'O', 'T'],
    'uic.freight_codes_n_4': ['F', 'U', 'Z'],
    'uic.freight_codes_n_5': ['Ia', 'La', 'Oa'],
    'uic.freight_codes_n_6': [
      'Ea',
      'Fa',
      'Ga',
      'Ha',
      'Laa',
      'R',
      'S',
      'Ta',
      'Ua',
      'Za',
    ],
    'uic.freight_codes_n_7': [
      'Eaa',
      'Faa',
      'Gaa',
      'Haa',
      'Sa',
      'Saa',
      'Taa',
      'Uaa',
      'Zaa',
    ],
  },
  'o': {
    'uic.freight_codes_o_1': ['E'],
    'uic.freight_codes_o_2': ['F', 'T', 'U'],
    'uic.freight_codes_o_3': ['G', 'H'],
    'uic.freight_codes_o_4': ['I'],
    'uic.freight_codes_o_5': ['K'],
    'uic.freight_codes_o_6': ['R'],
    'uic.freight_codes_o_7': ['S'],
  },
  'oo': {
    'uic.freight_codes_oo_1': ['F', 'T', 'U'],
    'uic.freight_codes_oo_2': ['R'],
  },
  'p': {
    'uic.freight_codes_p_1': ['F', 'T', 'U'],
    'uic.freight_codes_p_2': ['I'],
    'uic.freight_codes_p_3': ['K', 'L', 'S'],
    'uic.freight_codes_p_4': ['R'],
  },
  'pp': {
    'uic.freight_codes_pp_1': ['F', 'T', 'U'],
    'uic.freight_codes_pp_2': ['K', 'R'],
  },
  'q': {
    'uic.freight_codes_q_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'qq': {
    'uic.freight_codes_qq_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'r': {
    'uic.freight_codes_r_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'T',
      'U',
      'Z',
    ],
    'uic.freight_codes_r_2': ['S'],
  },
  'rr': {
    'uic.freight_codes_rr_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  's': {
    'uic.freight_codes_s_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
  'ss': {
    'uic.freight_codes_ss_1': [
      'E',
      'F',
      'G',
      'H',
      'I',
      'K',
      'L',
      'O',
      'S',
      'T',
      'U',
      'Z',
    ],
  },
};

/// Dasselbe je Ländercode.
const _national = <String, Map<String, Map<String, List<String>>>>{
  '50': {
    't': {
      'uic.freight_codes_50_t_1': ['Gbkl', 'Hkr'],
    },
    'u': {
      'uic.freight_codes_50_u_1': ['E', 'G', 'K', 'R'],
    },
    'v': {
      'uic.freight_codes_50_v_1': ['E', 'T'],
      'uic.freight_codes_50_v_2': ['G', 'H'],
      'uic.freight_codes_50_v_3': ['U'],
    },
    'w': {
      'uic.freight_codes_50_w_1': ['U'],
      'uic.freight_codes_50_w_2': ['Z'],
    },
    'x': {
      'uic.freight_codes_50_x_1': ['E'],
      'uic.freight_codes_50_x_2': ['Uc'],
    },
    'y': {
      'uic.freight_codes_50_y_1': ['Uc'],
      'uic.freight_codes_50_y_2': ['T', 'U', 'Z'],
    },
    'z': {
      'uic.freight_codes_50_z_1': ['K', 'L', 'R', 'S'],
      'uic.freight_codes_50_z_2': ['G', 'I'],
    },
    'zz': {
      'uic.freight_codes_50_zz_1': ['F'],
    },
  },
  '80': {
    't': {
      'uic.freight_codes_80_t_1': ['H'],
      'uic.freight_codes_80_t_2': ['L'],
    },
    'tt': {
      'uic.freight_codes_80_tt_1': ['H'],
    },
    'u': {
      'uic.freight_codes_80_u_1': ['E', 'F', 'S'],
      'uic.freight_codes_80_u_2': ['G', 'H', 'I', 'K', 'L', 'T'],
    },
    'v': {
      'uic.freight_codes_80_v_1': [
        'E',
        'F',
        'G',
        'H',
        'I',
        'K',
        'L',
        'O',
        'S',
        'T',
        'U',
        'Z',
      ],
    },
    'vv': {
      'uic.freight_codes_80_vv_1': [
        'E',
        'F',
        'G',
        'H',
        'I',
        'K',
        'L',
        'O',
        'S',
        'T',
        'U',
        'Z',
      ],
    },
    'w': {
      'uic.freight_codes_80_w_1': ['G', 'H', 'S'],
    },
    'ww': {
      'uic.freight_codes_80_ww_1': [
        'E',
        'F',
        'G',
        'H',
        'I',
        'K',
        'L',
        'O',
        'S',
        'T',
        'U',
        'Z',
      ],
    },
    'x': {
      'uic.freight_codes_80_x_1': ['U'],
    },
    'z': {
      'uic.freight_codes_80_z_1': ['F'],
      'uic.freight_codes_80_z_2': ['H'],
      'uic.freight_codes_80_z_3': ['T'],
    },
  },
  '85': {
    't': {
      'uic.freight_codes_85_t_1': [
        'E',
        'F',
        'G',
        'H',
        'I',
        'K',
        'L',
        'O',
        'S',
        'T',
        'U',
        'Z',
      ],
    },
    'u': {
      'uic.freight_codes_85_u_1': ['F'],
      'uic.freight_codes_85_u_2': ['H'],
    },
    'v': {
      'uic.freight_codes_85_v_1': [
        'E',
        'F',
        'G',
        'H',
        'I',
        'K',
        'L',
        'O',
        'S',
        'T',
        'U',
        'Z',
      ],
    },
    'w': {
      'uic.freight_codes_85_w_1': ['R', 'S', 'U'],
    },
    'ww': {
      'uic.freight_codes_85_ww_1': ['H'],
    },
    'x': {
      'uic.freight_codes_85_x_1': ['H'],
      'uic.freight_codes_85_x_2': ['S', 'L'],
    },
    'y': {
      'uic.freight_codes_85_y_1': ['H'],
      'uic.freight_codes_85_y_2': ['F'],
      'uic.freight_codes_85_y_3': ['R', 'S'],
    },
    'z': {
      'uic.freight_codes_85_z_1': ['G', 'H'],
    },
    'zz': {
      'uic.freight_codes_80_zz_1': ['Fb'],
    },
  },
};
