/// Ländercodes: Metadaten einer Familie (TOOL-013). Jedes Mitglied ist eine
/// Liste zum Nachschlagen, darum gibt es keine Eingabefelder.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const countriesDefinition = ToolDefinition(
  id: 'countries',
  aliases: [
    ToolAlias('CountriesCallingCodes_countries_callingcode', {
      'member': 'callingcode',
    }),
    ToolAlias('CountriesVehicleCodes_countries_vehiclecode', {
      'member': 'vehiclecode',
    }),
    ToolAlias('CountriesISOCodes_countries_isocode', {'member': 'isocode'}),
    ToolAlias('CountriesIOCCodes_countries_ioccode', {'member': 'ioccode'}),
    ToolAlias('CountriesEmbassyCodesGER_countries_embassycodes_ger', {
      'member': 'embassycodes_ger',
    }),
  ],
  titleKey: 'tool.countries',
  descriptionKey: 'countries.description',
  category: 'science',
  body: FamilyBody([
    Choice(
      'callingcode',
      'member.countries_callingcode',
      descriptionKey: 'member.countries_callingcode.description',
      keywords: ['countries.callingcode.keywords'],
    ),
    Choice(
      'vehiclecode',
      'member.countries_vehiclecode',
      descriptionKey: 'member.countries_vehiclecode.description',
      keywords: ['countries.vehiclecode.keywords'],
    ),
    Choice(
      'isocode',
      'member.countries_isocode',
      descriptionKey: 'member.countries_isocode.description',
      keywords: ['countries.isocode.keywords'],
    ),
    Choice(
      'ioccode',
      'member.countries_ioccode',
      descriptionKey: 'member.countries_ioccode.description',
      keywords: ['countries.ioccode.keywords'],
    ),
    Choice(
      'embassycodes_ger',
      'member.countries_embassycodes_ger',
      descriptionKey: 'member.countries_embassycodes_ger.description',
      keywords: ['countries.embassycodes_ger.keywords'],
    ),
  ], []),
  keywords: ['countries.keywords'],
);
