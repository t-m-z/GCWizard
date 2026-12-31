/// Tierkreiszeichen und ihre Eigenschaften: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const zodiacDefinition = ToolDefinition(
  id: 'zodiac',
  aliases: [ToolAlias('Zodiac_zodiac')],
  titleKey: 'tool.zodiac',
  descriptionKey: 'zodiac.description',
  category: 'misc',
  body: FormBody([
    FieldSpec(
      'view',
      'zodiac.view',
      ChoiceFieldKind([
        Choice('aries', 'zodiac.aries'),
        Choice('taurus', 'zodiac.taurus'),
        Choice('gemini', 'zodiac.gemini'),
        Choice('cancer', 'zodiac.cancer'),
        Choice('leo', 'zodiac.leo'),
        Choice('virgo', 'zodiac.virgo'),
        Choice('libra', 'zodiac.libra'),
        Choice('scorpio', 'zodiac.scorpio'),
        Choice('sagittarius', 'zodiac.sagittarius'),
        Choice('capricorn', 'zodiac.capricorn'),
        Choice('aquarius', 'zodiac.aquarius'),
        Choice('pisces', 'zodiac.pisces'),
        Choice('all_date', 'zodiac.all_date'),
        Choice('all_astronomical', 'zodiac.all_astronomical'),
        Choice('all_house', 'zodiac.all_house'),
        Choice('all_element', 'zodiac.all_element'),
        Choice('all_quality', 'zodiac.all_quality'),
        Choice('all_polarity', 'zodiac.all_polarity'),
        Choice('all_planet', 'zodiac.all_planet'),
      ]),
      defaultValue: 'aries',
    ),
  ]),
  keywords: ['zodiac.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Astrological sign',
      licenseType: ToolLicenseType.ccBySa4,
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Astrological_sign&oldid=1340252037',
    ),
    ToolLicenseOnlineArticle(
      author: 'Jeremy B. Tatum',
      title: 'The Signs and Constellations of the Zodiac',
      publisher: 'NASA Astrophysics Data System',
      year: 2010,
      month: 6,
      sourceUrl: 'https://web.archive.org/web/20240604232721/https://articles.adsabs.harvard.edu/cgi-bin/nph-iarticle_query?bibcode=2010JRASC.104..103T&db_key=AST&page_ind=0&data_type=GIF&type=SCREEN_VIEW&classic=YES',
    ),
    ToolLicenseOnlineArticle(
      author: 'Manon Bischoff',
      title: 'Ihr Sternzeichen ist falsch - hier finden Sie das richtige',
      publisher: 'Spektrum.de',
      sourceUrl: 'https://web.archive.org/web/20260228143540/https://www.spektrum.de/kolumne/horoskop-und-astrologie-ihr-sternzeichen-ist-falsch/2309632',
    ),
  ],
);
