/// Prüft eine Nummer mit Prüfziffer: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const checkDigitsCheckNumberDefinition = ToolDefinition(
  id: 'checkdigits_checknumber',
  aliases: [
    ToolAlias('checkdigits_creditcard_checknumber', {'member': 'creditcard'}),
    ToolAlias(
      'CheckDigitsCreditCardCheckNumber_checkdigits_creditcard_checknumber',
      {'member': 'creditcard'},
    ),
    ToolAlias('checkdigits_de_taxid_checknumber', {'member': 'de_taxid'}),
    ToolAlias(
      'CheckDigitsDETaxIDCheckNumber_checkdigits_de_taxid_checknumber',
      {'member': 'de_taxid'},
    ),
    ToolAlias('checkdigits_ean_checknumber', {'member': 'ean'}),
    ToolAlias('CheckDigitsEANCheckNumber_checkdigits_ean_checknumber', {
      'member': 'ean',
    }),
    ToolAlias('checkdigits_euro_checknumber', {'member': 'euro'}),
    ToolAlias('CheckDigitsEUROCheckNumber_checkdigits_euro_checknumber', {
      'member': 'euro',
    }),
    ToolAlias('checkdigits_iban_checknumber', {'member': 'iban'}),
    ToolAlias('CheckDigitsIBANCheckNumber_checkdigits_iban_checknumber', {
      'member': 'iban',
    }),
    ToolAlias('checkdigits_imei_checknumber', {'member': 'imei'}),
    ToolAlias('CheckDigitsIMEICheckNumber_checkdigits_imei_checknumber', {
      'member': 'imei',
    }),
    ToolAlias('checkdigits_isbn_checknumber', {'member': 'isbn'}),
    ToolAlias('CheckDigitsISBNCheckNumber_checkdigits_isbn_checknumber', {
      'member': 'isbn',
    }),
    ToolAlias('checkdigits_uic_checknumber', {'member': 'uic'}),
    ToolAlias('CheckDigitsUICCheckNumber_checkdigits_uic_checknumber', {
      'member': 'uic',
    }),
  ],
  titleKey: 'tool.checkdigits_checknumber',
  descriptionKey: 'checkdigits_checknumber.description',
  category: 'science',
  opensTools: ['uic_wagoncode'],
  body: FamilyBody(checkDigitMembers, [
    FieldSpec(
      'number',
      'checkdigits_checknumber.number',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['checkdigits.keywords'],
  licenses: checkDigitLicenses,
);
