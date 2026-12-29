/// Ländercodes: Name und Codes aller Länder, die den Code haben.
library;

import '../../../domain/countries/countries.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Spaltenköpfe und Codes je Mitglied. Der erste Code entscheidet, ob das Land
/// in der Liste steht.
final _columns = <String, (List<String>, List<String> Function(Country))>{
  'callingcode': (['countries.callingcode'], (c) => [c.callingCode]),
  'vehiclecode': (['countries.vehiclecode'], (c) => [c.vehicleCode]),
  'isocode': (
    ['countries.isocode_2', 'countries.isocode_3', 'countries.isocode_n'],
    (c) => [c.alpha2, c.alpha3, c.numeric],
  ),
  'ioccode': (['countries.ioccode'], (c) => [c.iocCode]),
  'embassycodes_ger': (['countries.embassycodes_ger'], (c) => [c.embassyCode]),
};

final class CountriesTool extends CalcTool<CountriesModel> {
  const CountriesTool();

  @override
  ToolDefinition get definition => countriesDefinition;

  @override
  CountriesModel create(FieldValues values) => CountriesModel(values.member);

  @override
  Result<ToolOutput> run(CountriesModel model, RunContext ctx) {
    final (keys, codes) = _columns[model.member]!;
    return Ok(
      TableOutput(
        ['countries.name', ...keys],
        [
          for (final country in countries)
            if (codes(country) case final cells when cells.first.isNotEmpty)
              [country.nameKey, ...cells],
        ],
        translatedColumns: const {0},
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(CountriesTool());
