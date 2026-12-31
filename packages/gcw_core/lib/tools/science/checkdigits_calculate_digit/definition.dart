/// Berechnet die Prüfziffer: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const checkDigitsCalculateDigitDefinition = ToolDefinition(
  id: 'checkdigits_calculate_digit',
  aliases: [
    ToolAlias('checkdigits_creditcard_calculate_digit', {
      'member': 'creditcard',
    }),
    ToolAlias(
      'CheckDigitsCreditCardCalculateCheckDigit_checkdigits_creditcard_calculate_digit',
      {'member': 'creditcard'},
    ),
    ToolAlias('checkdigits_de_taxid_calculate_digit', {'member': 'de_taxid'}),
    ToolAlias(
      'CheckDigitsDETaxIDCalculateCheckDigit_checkdigits_de_taxid_calculate_digit',
      {'member': 'de_taxid'},
    ),
    ToolAlias('checkdigits_ean_calculate_digit', {'member': 'ean'}),
    ToolAlias(
      'CheckDigitsEANCalculateCheckDigit_checkdigits_ean_calculate_digit',
      {'member': 'ean'},
    ),
    ToolAlias('checkdigits_euro_calculate_digit', {'member': 'euro'}),
    ToolAlias(
      'CheckDigitsEUROCalculateCheckDigit_checkdigits_euro_calculate_digit',
      {'member': 'euro'},
    ),
    ToolAlias('checkdigits_iban_calculate_digit', {'member': 'iban'}),
    ToolAlias(
      'CheckDigitsIBANCalculateCheckDigit_checkdigits_iban_calculate_digit',
      {'member': 'iban'},
    ),
    ToolAlias('checkdigits_imei_calculate_digit', {'member': 'imei'}),
    ToolAlias(
      'CheckDigitsIMEICalculateCheckDigit_checkdigits_imei_calculate_digit',
      {'member': 'imei'},
    ),
    ToolAlias('checkdigits_isbn_calculate_digit', {'member': 'isbn'}),
    ToolAlias(
      'CheckDigitsISBNCalculateCheckDigit_checkdigits_isbn_calculate_digit',
      {'member': 'isbn'},
    ),
    ToolAlias('checkdigits_uic_calculate_digit', {'member': 'uic'}),
    ToolAlias(
      'CheckDigitsUICCalculateCheckDigit_checkdigits_uic_calculate_digit',
      {'member': 'uic'},
    ),
  ],
  titleKey: 'tool.checkdigits_calculate_digit',
  descriptionKey: 'checkdigits_calculate_digit.description',
  category: 'science',
  opensTools: ['uic_wagoncode'],
  body: FamilyBody(checkDigitMembers, [
    FieldSpec(
      'number',
      'checkdigits_calculate_digit.number',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['checkdigits.keywords'],
  licenses: checkDigitLicenses,
);
