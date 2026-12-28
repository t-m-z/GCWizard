/// Buchstaben der Euro-Banknoten, aus der alten App, dort nach
/// https://www.geldschein.at/euro-banknoten/euro_seriennummer.html.
library;

/// Erste Serie: Der Buchstabe steht für das ausgebende Land (Textschlüssel).
const Map<String, String> euroCountries = {
  'B': 'common_country_Lithuania',
  'C': 'common_country_Latvia',
  'D': 'common_country_Estonia',
  'E': 'common_country_Slovakia',
  'F': 'common_country_Malta',
  'G': 'common_country_Cyprus',
  'H': 'common_country_Slovenia',
  'J': 'common_country_UnitedKingdom',
  'K': 'common_country_Sweden',
  'L': 'common_country_Finland',
  'M': 'common_country_Portugal',
  'N': 'common_country_Austria',
  'P': 'common_country_Netherlands',
  'R': 'common_country_Luxembourg',
  'S': 'common_country_Italy',
  'T': 'common_country_Ireland',
  'U': 'common_country_France',
  'V': 'common_country_Spain',
  'W': 'common_country_Denmark',
  'X': 'common_country_Germany',
  'Y': 'common_country_Greece',
  'Z': 'common_country_Belgium',
};

/// Zweite Serie (zwei Buchstaben): Der erste steht für die Druckerei.
const Map<String, ({String name, String country})> euroPrinters = {
  'D': (
    name: 'Polska Wytwórnia Papierów Wartosciowych',
    country: 'common_country_Poland',
  ),
  'E': (
    name: 'Francois Charles Oberthur Fiduciaire',
    country: 'common_country_France',
  ),
  'F': (name: 'Oberthur Bulgarien', country: 'common_country_Bulgaria'),
  'H': (
    name: 'De La Rue Currency (Loughton)',
    country: 'common_country_UnitedKingdom',
  ),
  'J': (
    name: 'De La Rue Currency (Gateshead)',
    country: 'common_country_UnitedKingdom',
  ),
  'M': (name: 'Valora', country: 'common_country_Portugal'),
  'N': (
    name: 'Österreichische Banknoten- und Sicherheitsdruck GmbH',
    country: 'common_country_Austria',
  ),
  'P': (
    name: 'Johan Enschede Security Printing BV',
    country: 'common_country_Netherlands',
  ),
  'R': (name: 'Bundesdruckerei GmbH', country: 'common_country_Germany'),
  'S': (name: 'Banca d’Italia', country: 'common_country_Italy'),
  'T': (name: 'Central Bank of Ireland', country: 'common_country_Ireland'),
  'U': (name: 'Banque de France', country: 'common_country_France'),
  'V': (
    name: 'Fàbrica National de Mondea y Timbre',
    country: 'common_country_Spain',
  ),
  'W': (
    name: 'Giesecke & Devrient (Leipzig)',
    country: 'common_country_Germany',
  ),
  'X': (
    name: 'Giesecke & Devrient (München)',
    country: 'common_country_Germany',
  ),
  'Y': (name: 'Bank of Greece', country: 'common_country_Greece'),
  'Z': (
    name: 'Banque Nationale de Belgique',
    country: 'common_country_Belgium',
  ),
};
