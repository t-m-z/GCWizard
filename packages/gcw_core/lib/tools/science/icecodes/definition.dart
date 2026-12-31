/// Codes für den Zustand von Eisflächen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const icecodesDefinition = ToolDefinition(
  id: 'icecodes',
  aliases: [ToolAlias('IceCodes_icecodes')],
  titleKey: 'tool.icecodes',
  descriptionKey: 'icecodes.description',
  exampleKey: 'icecodes.example',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'code',
      'icecodes.code',
      ChoiceFieldKind([
        Choice('baltic_a', 'icecodes.code_baltic_a'),
        Choice('baltic_s', 'icecodes.code_baltic_s'),
        Choice('baltic_t', 'icecodes.code_baltic_t'),
        Choice('baltic_k', 'icecodes.code_baltic_k'),
        Choice('eu_condition', 'icecodes.code_eu_condition'),
        Choice('eu_accessibility', 'icecodes.code_eu_accessibility'),
        Choice('eu_classification', 'icecodes.code_eu_classification'),
        Choice('wmo_concentration', 'icecodes.code_wmo_concentration'),
        Choice('wmo_development', 'icecodes.code_wmo_development'),
        Choice('wmo_form', 'icecodes.code_wmo_form'),
        Choice('wmo_melting', 'icecodes.code_wmo_melting'),
        Choice('wmo_snow', 'icecodes.code_wmo_snow'),
        Choice('sigrid', 'icecodes.code_sigrid'),
      ]),
      defaultValue: 'baltic_a',
    ),
  ]),
  keywords: ['icecodes.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'code-knacker.de',
      title: 'Eiscode',
      sourceUrl: 'https://www.code-knacker.de/eiscode.htm',
    ),
    ToolLicenseOnlineArticle(
      author: 'Europäische Kommission',
      title: 'Verordnung (EG) Nr. 416/2007',
      sourceUrl: 'https://eur-lex.europa.eu/legal-content/DE/TXT/PDF/?uri=CELEX:32007R0416',
    ),
    ToolLicenseOnlineArticle(
      author: 'Bundesamt für Seeschifffahrt und Hydrographie',
      title: 'Eisbeobachtungen',
      sourceUrl: 'https://www.bsh.de/DE/THEMEN/Meeresumwelt/Eis/Eisbeobachtungen/eisbeobachtungen_node.html',
    ),
    ToolLicenseOnlineArticle(
      author: 'World Meteorological Organization',
      title: 'Sea Ice Nomenclature',
      sourceUrl: 'https://library.wmo.int/doc_num.php?explnum_id=4651',
    ),
    ToolLicenseOnlineArticle(
      author: 'World Meteorological Organization',
      title: 'SIGRID format for gridded sea ice data',
      sourceUrl: 'http://www.aari.ru/gdsidb/format/sigrid-1.pdf',
    ),
  ],
);
