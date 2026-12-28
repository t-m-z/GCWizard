/// Was sich aus einer richtigen Nummer ablesen lässt.
library;

import '../../src/assets.dart';
import '../../src/output.dart';
import 'credit_cards.dart';
import 'euro_notes.dart';
import 'iban_data.dart';

typedef Detail = ({String labelKey, ToolOutput output});

Detail _detail(String key, String value) =>
    (labelKey: key, output: TextOutput(value));

/// Einzelheiten zu einer geprüften Nummer von [member].
Future<List<Detail>> numberDetails(
  String member,
  String number,
  AssetSource? assets,
) async => switch (member) {
  'creditcard' => _creditCard(number),
  'euro' => _euro(number),
  'iban' => await _iban(number, assets),
  'imei' => [
    _detail('checkdigits.imei_body', number.substring(0, 2)),
    _detail('checkdigits.imei_type', number.substring(2, 8)),
    _detail('checkdigits.running_number', number.substring(8, 14)),
    _detail('checkdigits.check_digit', number.substring(14)),
  ],
  'isbn' => _isbn(number),
  _ => const [],
};

List<Detail> _creditCard(String number) => [
  _detail('checkdigits.card_industry_${number[0]}', number[0]),
  _detail('checkdigits.card_issuer_number', number.substring(0, 6)),
  if (cardScheme(number) case final scheme?)
    _detail('checkdigits.card_issuer', scheme),
  _detail('checkdigits.card_type_1', number[4]),
  _detail('checkdigits.card_type_2', number[5]),
  _detail('checkdigits.account_number', number.substring(6, number.length - 1)),
  _detail('checkdigits.check_digit', number.substring(number.length - 1)),
];

/// Der Name des Landes ist die Überschrift, denn Werte übersetzt die App nicht.
List<Detail> _euro(String number) {
  if (euroPrinters[number[0]] case final printer? when _isLetter(number[1])) {
    return [
      _detail(printer.country, number.substring(0, 2)),
      _detail('checkdigits.euro_printer', printer.name),
    ];
  }
  return [_detail(euroCountries[number[0]]!, number[0])];
}

bool _isLetter(String character) => int.tryParse(character) == null;

/// ISBN: Gruppe (Sprache oder Land), dann Verlag und Titel in einem Stück; wo
/// der Verlag endet, steht nur im Verzeichnis der ISBN-Agentur.
List<Detail> _isbn(String number) {
  final prefix = number.length == 13 ? number.substring(0, 3) : '';
  final rest = number.substring(prefix.length);
  final group = rest.substring(0, _groupLength(prefix, rest));
  return [
    if (prefix.isNotEmpty) _detail('checkdigits.isbn_prefix', prefix),
    if (group.isNotEmpty) _detail('checkdigits.isbn_group', group),
    _detail('checkdigits.isbn_publisher', rest.substring(group.length, 9)),
    _detail('checkdigits.check_digit', rest.substring(9)),
  ];
}

/// Länge der Gruppennummer; 0, wenn der Bereich nicht vergeben ist.
int _groupLength(String prefix, String rest) {
  if (prefix == '979') {
    return switch (rest[0]) {
      '1' => 2,
      '8' => 1,
      _ => 0,
    };
  }
  final five = int.parse(rest.substring(0, 5));
  return switch (five) {
    < 60000 => 1,
    < 65000 => 3,
    >= 70000 && < 80000 => 1,
    >= 80000 && < 95000 => 2,
    >= 95000 && < 99000 => 3,
    >= 99000 && < 99900 => 4,
    >= 99900 => 5,
    _ => 0,
  };
}

const _blockLabels = {
  'b': 'checkdigits.iban_bank',
  's': 'checkdigits.iban_branch',
  'k': 'checkdigits.account_number',
  'K': 'checkdigits.iban_control',
  't': 'checkdigits.iban_account_type',
  'p': 'checkdigits.iban_account_prefix',
  'r': 'checkdigits.iban_region',
  'n': 'checkdigits.iban_owner',
  'X': 'checkdigits.iban_other',
};

Future<List<Detail>> _iban(String number, AssetSource? assets) async {
  final code = number.substring(0, 2);
  final country = ibanCountries[code];
  final result = [
    _detail(country?.nameKey ?? 'checkdigits.iban_unknown_country', code),
    _detail('checkdigits.check_digit', number.substring(2, 4)),
  ];
  var start = 4;
  for (final block in country?.blocks ?? const <IbanBlock>[]) {
    final end = start + block.length;
    result.add(
      _detail(_blockLabels[block.kind]!, number.substring(start, end)),
    );
    start = end;
  }
  if (code == 'DE') {
    final banks = await loadGermanBanks(assets);
    if (banks == null) return result;
    final bank = banks[number.substring(4, 12)];
    result.addAll(
      bank == null
          ? [_detail('checkdigits.iban_bank_unknown', number.substring(4, 12))]
          : [
              _detail('checkdigits.iban_bank_name', bank.name),
              _detail('checkdigits.iban_bank_city', bank.city),
              if (bank.bic.isNotEmpty)
                _detail('checkdigits.iban_bank_bic', bank.bic),
            ],
    );
  }
  return result;
}

typedef GermanBank = ({String name, String city, String bic});

/// Bankleitzahlen der Bundesbank, Stand der alten App (Oktober 2024). `null`,
/// wenn die Datei fehlt; dann entfallen nur die Angaben zur Bank.
Future<Map<String, GermanBank>?> loadGermanBanks(AssetSource? assets) async {
  if (assets == null) return null;
  try {
    final text = await assets.loadString(
      'lib/domain/check_digits/assets/bank_codes_de.tsv',
    );
    return {
      for (final line in text.split(RegExp(r'\r?\n')))
        if (line.split('\t') case [
          final code,
          final name,
          final zip,
          final city,
          final bic,
        ])
          code: (name: name, city: '$zip $city', bic: bic),
    };
  } on Object {
    // Breit wie bei den Zahlenfolgen: App und Dateisystem melden eine fehlende
    // Datei mit verschiedenen Typen.
    return null;
  }
}
