/// Aufbau der IBAN je Land, aus der alten App (dort nach Wikipedia und SWIFT).
///
/// Ein Baustein ist `<Art><Länge><Zeichen>`, zum Beispiel `b8n`: acht Ziffern
/// Bankleitzahl. Arten: `b` Bankleitzahl, `s` Filiale, `k` Konto, `K` nationale
/// Prüfziffer, `t` Kontoart, `p` Präfix der Kontonummer, `r` Region,
/// `n` Kontoinhaber, `X` Sonstiges. Zeichen: `n` Ziffern, `a` Buchstaben,
/// `c` beides.
library;

typedef IbanBlock = ({String kind, int length, String characters});

const _characters = {
  'n': '0123456789',
  'a': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
  'c': '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ',
};

final class IbanCountry {
  /// Textschlüssel des Landes.
  final String nameKey;
  final String _structure;
  const IbanCountry(this.nameKey, this._structure);

  /// Die Bausteine hinter Land und Prüfziffer.
  List<IbanBlock> get blocks => [
    for (final block in _structure.split(' '))
      (
        kind: block[0],
        length: int.parse(block.substring(1, block.length - 1)),
        characters: _characters[block[block.length - 1]]!,
      ),
  ];

  /// Länge der ganzen IBAN.
  int get length => blocks.fold(4, (sum, block) => sum + block.length);
}

const Map<String, IbanCountry> ibanCountries = {
  'AD': IbanCountry('common_country_Andorra', 'b4n s4n k12n'),
  'AE': IbanCountry('common_country_UnitedArabEmirates', 'b3n k16n'),
  'AL': IbanCountry('common_country_Albania', 'b4n s4n k16n'),
  'AT': IbanCountry('common_country_Austria', 'b5n k11n'),
  'AO': IbanCountry('common_country_Angola', 'b4n s4n k11n k2n'),
  'AZ': IbanCountry('common_country_Azerbaijan', 'b4a k20n'),
  'BA': IbanCountry('common_country_BosniaandHerzegovina', 'b3n s3n k8n K2n'),
  'BE': IbanCountry('common_country_Belgium', 'b3n k7n K2n'),
  'BG': IbanCountry('common_country_Bulgaria', 'b4a s4n t2n k8n'),
  'BH': IbanCountry('common_country_Bahrain', 'b4a k14n'),
  'BY': IbanCountry('common_country_Belarus', 'b4c s4n k16c'),
  'BJ': IbanCountry('common_country_Benin', 'b5n s5n k12n K2n'),
  'BR': IbanCountry('common_country_Brazil', 'b8n s5n k10n t1a n1c'),
  'BF': IbanCountry('common_country_BurkinaFaso', 'b5n s5n k11n K2n'),
  'BI': IbanCountry('common_country_Burundi', 'b5n s5n k11n K2n'),
  'CI': IbanCountry('common_country_CotedIvoire', 'b5n s5n k12n K2n'),
  'CF': IbanCountry(
    'common_country_CentralAfricanRepublic',
    'b5n s5n k11n K2n',
  ),
  'CG': IbanCountry('common_country_RepublicoftheCongo', 'b5n s5n k11n K2n'),
  'CH': IbanCountry('common_country_Switzerland', 'b5n k12c'),
  'CM': IbanCountry('common_country_Cameroon', 'b5n s5n k11n K2n'),
  'CR': IbanCountry('common_country_CostaRica', 'b4n k14n'),
  'CV': IbanCountry('common_country_CapeVerde', 'b4n s4n k11n K2n'),
  'CY': IbanCountry('common_country_Cyprus', 'b3n s5n k16c'),
  'CZ': IbanCountry('common_country_CzechRepublic', 'b4n p6n k10n'),
  'DE': IbanCountry('common_country_Germany', 'b8n k10n'),
  'DJ': IbanCountry('common_country_Djibouti', 'b5n s5n k11n K2n'),
  'DK': IbanCountry('common_country_Denmark', 'b4n k9n K1n'),
  'DO': IbanCountry('common_country_DominicanRepublic', 'b4n k20c'),
  'DZ': IbanCountry('common_country_Algeria', 'b3n s5n k10n K2n'),
  'EE': IbanCountry('common_country_Estonia', 'b2n s2n k11n K1n'),
  'EG': IbanCountry('common_country_Egypt', 'b4n s4n k17n'),
  'ES': IbanCountry('common_country_Spain', 'b4n s4n K2n k10n'),
  'FI': IbanCountry('common_country_Finland', 'b6n k7n K1n'),
  'FK': IbanCountry('common_country_FalklandIslands', 'b2a k12n'),
  'FO': IbanCountry('common_country_FaroeIslands', 'b4n k9n K1n'),
  'FR': IbanCountry('common_country_France', 'b5n s5n k11c K2n'),
  'GA': IbanCountry('common_country_Gabon', 'b5n s5n k11n K2n'),
  'GB': IbanCountry('common_country_UnitedKingdom', 'b4a s6n k8n'),
  'GE': IbanCountry('common_country_Georgia', 'b2a k16n'),
  'GI': IbanCountry('common_country_Gibraltar', 'b4a k15n'),
  'GL': IbanCountry('common_country_Greenland', 'b4n k9n K1n'),
  'GR': IbanCountry('common_country_Greece', 'b3n s4n k16c'),
  'GT': IbanCountry('common_country_Guatemala', 'b4c k20c'),
  'HR': IbanCountry('common_country_Croatia', 'b7n k10n'),
  'HU': IbanCountry('common_country_Hungary', 'b3n s4n K1n k15n K1n'),
  'IE': IbanCountry('common_country_Ireland', 'b4a s6n k8n'),
  'IL': IbanCountry('common_country_Israel', 'b3n s3n k13n'),
  'IQ': IbanCountry('common_country_Iraq', 'b4a s3n k12n'),
  'IR': IbanCountry('common_country_Iran', 'k22n'),
  'IS': IbanCountry('common_country_Iceland', 'b4n s2n k6n X10n'),
  'IT': IbanCountry('common_country_Italy', 'K1a b5n s5n k12n'),
  'JO': IbanCountry('common_country_Jordan', 'b4a s4n k18n'),
  'KW': IbanCountry('common_country_Kuwait', 'b4a k22n'),
  'KZ': IbanCountry('common_country_Kazakhstan', 'b3n k13c'),
  'LB': IbanCountry('common_country_Lebanon', 'b4n k20c'),
  'LC': IbanCountry('common_country_SaintLucia', 'b4a k24c'),
  'LI': IbanCountry('common_country_Liechtenstein', 'b5n k12c'),
  'LT': IbanCountry('common_country_Lithuania', 'b5n k11n'),
  'LU': IbanCountry('common_country_Luxembourg', 'b3n k13c'),
  'LV': IbanCountry('common_country_Latvia', 'b4a k13c'),
  'LY': IbanCountry('common_country_Libya', 'b3n s3n k15n'),
  'MC': IbanCountry('common_country_Monaco', 'b5n s5n k11c K2n'),
  'MD': IbanCountry('common_country_Moldova', 'b2c k18c'),
  'ME': IbanCountry('common_country_Montenegro', 'b3n k13n K2n'),
  'MG': IbanCountry('common_country_Madagascar', 'b5n s5n k11n K2n'),
  'MK': IbanCountry('common_country_NorthMacedonia', 'b3n k10c K2n'),
  'ML': IbanCountry('common_country_Mali', 'b5n s5n k12n K2n'),
  'MN': IbanCountry('common_country_Mongolia', 'b4n k12n'),
  'MR': IbanCountry('common_country_Mauritania', 'b5n s5n k11n K2n'),
  'MT': IbanCountry('common_country_Malta', 'b4a s5n k18c'),
  'MU': IbanCountry('common_country_Mauritius', 'b4a s2n t2n k15n K3a'),
  'MZ': IbanCountry('common_country_Mozambique', 'b4n s4n k11n K2n'),
  'NI': IbanCountry('common_country_Nicaragua', 'b4a k20n'),
  'NL': IbanCountry('common_country_Netherlands', 'b4a k10n'),
  'NO': IbanCountry('common_country_Norway', 'b4n k6n K1n'),
  'PK': IbanCountry('common_country_Pakistan', 'b4a k16c'),
  'PL': IbanCountry('common_country_Poland', 'b3n s4n K1n k16n'),
  'PS': IbanCountry('common_country_Palestine', 'b4a r9n k12n'),
  'PT': IbanCountry('common_country_Portugal', 'b4n s4n k11n K2n'),
  'QA': IbanCountry('common_country_Qatar', 'b4a k21c'),
  'RO': IbanCountry('common_country_Romania', 'b4a k16c'),
  'RS': IbanCountry('common_country_Serbia', 'b3n k13n K2n'),
  'RU': IbanCountry('common_country_Russia', 'b9n s5n k15n'),
  'SA': IbanCountry('common_country_SaudiArabia', 'b2n k18c'),
  'SD': IbanCountry('common_country_Sudan', 'b2n k12n'),
  'SE': IbanCountry('common_country_Sweden', 'b3n k16n K1n'),
  'SI': IbanCountry('common_country_Slovenia', 'b2n s3n k8n K2n'),
  'SK': IbanCountry('common_country_Slovakia', 'b4n s6n k10n'),
  'SM': IbanCountry('common_country_SanMarino', 'K1a b5n s5n k12c'),
  'SN': IbanCountry('common_country_Senegal', 'b5n s5n k12n K2n'),
  'SO': IbanCountry('common_country_Somalia', 'b4n s3n k12n'),
  'ST': IbanCountry('common_country_SaoTomeandPrincipe', 'b4n s4n k11n K2n'),
  'SV': IbanCountry('common_country_ElSalvador', 'b4a k20n'),
  'TL': IbanCountry('common_country_EastTimor', 'b3n k14n K2n'),
  'TN': IbanCountry('common_country_Tunisia', 'b2n s3n k13n K2n'),
  'TR': IbanCountry('common_country_Turkey', 'b5n r1n k16c'),
  'UA': IbanCountry('common_country_Ukraine', 'b6n k19c'),
  'VA': IbanCountry('common_country_VaticanCity', 'b3n k15n'),
  'VG': IbanCountry('common_country_BritishVirginIslands', 'b4a k16n'),
  'XK': IbanCountry('common_country_Kosovo', 'b4n k10n K2n'),
};
