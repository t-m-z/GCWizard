/// Sucht fehlende Stellen einer Nummer mit Prüfziffer: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const checkDigitsCalculateNumberDefinition = ToolDefinition(
  id: 'checkdigits_calculate_number',
  aliases: [
    ToolAlias('checkdigits_creditcard_calculate_number', {
      'member': 'creditcard',
    }),
    ToolAlias(
      'CheckDigitsCreditCardCalculateMissingDigit_checkdigits_creditcard_calculate_number',
      {'member': 'creditcard'},
    ),
    ToolAlias('checkdigits_de_taxid_calculate_number', {'member': 'de_taxid'}),
    ToolAlias(
      'CheckDigitsDETaxIDCalculateMissingDigit_checkdigits_de_taxid_calculate_number',
      {'member': 'de_taxid'},
    ),
    ToolAlias('checkdigits_ean_calculate_number', {'member': 'ean'}),
    ToolAlias(
      'CheckDigitsEANCalculateMissingDigit_checkdigits_ean_calculate_number',
      {'member': 'ean'},
    ),
    ToolAlias('checkdigits_euro_calculate_number', {'member': 'euro'}),
    ToolAlias(
      'CheckDigitsEUROCalculateMissingDigit_checkdigits_euro_calculate_number',
      {'member': 'euro'},
    ),
    ToolAlias('checkdigits_iban_calculate_number', {'member': 'iban'}),
    ToolAlias(
      'CheckDigitsIBANCalculateMissingDigit_checkdigits_iban_calculate_number',
      {'member': 'iban'},
    ),
    ToolAlias('checkdigits_imei_calculate_number', {'member': 'imei'}),
    ToolAlias(
      'CheckDigitsIMEICalculateMissingDigit_checkdigits_imei_calculate_number',
      {'member': 'imei'},
    ),
    ToolAlias('checkdigits_isbn_calculate_number', {'member': 'isbn'}),
    ToolAlias(
      'CheckDigitsISBNCalculateMissingDigit_checkdigits_isbn_calculate_number',
      {'member': 'isbn'},
    ),
    ToolAlias('checkdigits_uic_calculate_number', {'member': 'uic'}),
    ToolAlias(
      'CheckDigitsUICCalculateMissingDigit_checkdigits_uic_calculate_number',
      {'member': 'uic'},
    ),
  ],
  titleKey: 'tool.checkdigits_calculate_number',
  descriptionKey: 'checkdigits_calculate_number.description',
  category: 'science',
  body: FamilyBody(checkDigitMembers, [
    FieldSpec(
      'number',
      'checkdigits_calculate_number.number',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['checkdigits.keywords'],
  licenses: checkDigitLicenses,
);
