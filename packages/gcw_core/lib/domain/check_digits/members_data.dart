/// Die Nummern mit Prüfziffer als Daten: ID, Textschlüssel und Stichworte
/// (EXT-037). Die drei Tools `science/checkdigits_*` lesen dieselbe Liste; eine
/// neue Nummer ist ein Eintrag hier plus ihr Rechenweg in `members.dart`.
/// Die Reihenfolge ist die der alten Auswahlseite.
library;

import '../../src/fields.dart';
import '../../src/tool.dart';

const List<Choice> checkDigitMembers = [
  Choice(
    'creditcard',
    'member.checkdigits_creditcard',
    descriptionKey: 'member.checkdigits_creditcard.description',
    keywords: ['member.checkdigits_creditcard.keywords'],
  ),
  Choice(
    'de_taxid',
    'member.checkdigits_de_taxid',
    descriptionKey: 'member.checkdigits_de_taxid.description',
    keywords: ['member.checkdigits_de_taxid.keywords'],
  ),
  Choice(
    'ean',
    'member.checkdigits_ean',
    descriptionKey: 'member.checkdigits_ean.description',
    keywords: ['member.checkdigits_ean.keywords'],
  ),
  Choice(
    'euro',
    'member.checkdigits_euro',
    descriptionKey: 'member.checkdigits_euro.description',
    keywords: ['member.checkdigits_euro.keywords'],
  ),
  Choice(
    'iban',
    'member.checkdigits_iban',
    descriptionKey: 'member.checkdigits_iban.description',
    keywords: ['member.checkdigits_iban.keywords'],
  ),
  Choice(
    'imei',
    'member.checkdigits_imei',
    descriptionKey: 'member.checkdigits_imei.description',
    keywords: ['member.checkdigits_imei.keywords'],
  ),
  Choice(
    'isbn',
    'member.checkdigits_isbn',
    descriptionKey: 'member.checkdigits_isbn.description',
    keywords: ['member.checkdigits_isbn.keywords'],
  ),
  Choice(
    'uic',
    'member.checkdigits_uic',
    descriptionKey: 'member.checkdigits_uic.description',
    keywords: ['member.checkdigits_uic.keywords'],
  ),
];

/// Quellen (TOOL-017), wie sie im Quelltext der alten App stehen.
const List<ToolLicense> checkDigitLicenses = [
  ToolLicenseOnlineArticle(
    author: 'Deutsche Bundesbank',
    title: 'Bankleitzahlendatei',
    sourceUrl: 'https://www.bundesbank.de/de/aufgaben/unbarer-zahlungsverkehr/serviceangebot/bankleitzahlen/download-bankleitzahlen-602592',
  ),
  ToolLicenseOnlineArticle(
    author: 'en.wikipedia.org and contributors',
    title: 'International Bank Account Number',
    sourceUrl:
        'https://en.wikipedia.org/wiki/International_Bank_Account_Number',
  ),
  ToolLicenseOnlineArticle(
    author: 'bindb.com',
    title: 'Card Schemes',
    sourceUrl: 'https://www.bindb.com/card-schemes',
  ),
  ToolLicenseOnlineArticle(
    author: 'geldschein.at',
    title: 'Euro Seriennummer',
    sourceUrl:
        'https://www.geldschein.at/euro-banknoten/euro_seriennummer.html',
  ),
];
