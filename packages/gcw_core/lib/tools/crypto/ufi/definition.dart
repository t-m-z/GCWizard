/// UFI, der eindeutige Rezepturidentifikator: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ufiDefinition = ToolDefinition(
  id: 'ufi',
  aliases: [ToolAlias('UFI_ufi')],
  titleKey: 'tool.ufi',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.read,
  body: FormBody([
    FieldSpec('ufi', 'ufi.ufi', TextFieldKind(), mode: 'decode'),
    FieldSpec(
      'country',
      'ufi.country',
      ChoiceFieldKind([
        Choice('company', 'ufi.company'),
        Choice('be', 'common_country_Belgium'),
        Choice('bg', 'common_country_Bulgaria'),
        Choice('de', 'common_country_Germany'),
        Choice('dk', 'common_country_Denmark'),
        Choice('ee', 'common_country_Estonia'),
        Choice('fi', 'common_country_Finland'),
        Choice('fr', 'common_country_France'),
        Choice('gr', 'common_country_Greece'),
        Choice('gb', 'common_country_UnitedKingdom'),
        Choice('ie', 'common_country_Ireland'),
        Choice('is', 'common_country_Iceland'),
        Choice('it', 'common_country_Italy'),
        Choice('hr', 'common_country_Croatia'),
        Choice('lv', 'common_country_Latvia'),
        Choice('li', 'common_country_Liechtenstein'),
        Choice('lt', 'common_country_Lithuania'),
        Choice('lu', 'common_country_Luxembourg'),
        Choice('mt', 'common_country_Malta'),
        Choice('nl', 'common_country_Netherlands'),
        Choice('xn', 'common_country_NorthernIreland'),
        Choice('no', 'common_country_Norway'),
        Choice('pl', 'common_country_Poland'),
        Choice('pt', 'common_country_Portugal'),
        Choice('ro', 'common_country_Romania'),
        Choice('se', 'common_country_Sweden'),
        Choice('sk', 'common_country_Slovakia'),
        Choice('si', 'common_country_Slovenia'),
        Choice('es', 'common_country_Spain'),
        Choice('cz', 'common_country_CzechRepublic'),
        Choice('hu', 'common_country_Hungary'),
        Choice('cy', 'common_country_Cyprus'),
        Choice('at', 'common_country_Austria'),
      ]),
      defaultValue: 'company',
      mode: 'encode',
    ),
    FieldSpec('number', 'ufi.number', TextFieldKind(), mode: 'encode'),
    FieldSpec(
      'formulation',
      'ufi.formulation',
      IntegerFieldKind(min: 0, max: 268435455),
      defaultValue: 0,
      mode: 'encode',
    ),
  ]),
  keywords: ['ufi.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'European Chemicals Agency (ECHA)',
      title: "UFI Developer's Manual",
      sourceUrl: 'https://poisoncentres.echa.europa.eu/documents/1789887/1803644/ufi_developers_manual_en.pdf/9d47a5c9-ba58-4b5c-8101-7d5610928035',
    ),
  ],
);
