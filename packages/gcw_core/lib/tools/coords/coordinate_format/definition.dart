/// Koordinatenformat: Metadaten. Das Feld ist ein **Koordinatenfeld**: Der
/// Kern erlaubt dafür zusätzlich die Schlüssel `format` und `subtype`, und die
/// App zeichnet das Koordinaten-Widget mit Formatwahl (UI-023, EXT-022).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordinateFormatDefinition = ToolDefinition(
  id: 'coordinate_format',
  titleKey: 'tool.coordinate_format',
  descriptionKey: 'coordinate_format.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec('input', 'coordinate_format.input', CoordinateFieldKind()),
    FieldSpec(
      'all',
      'coordinate_format.all',
      FlagFieldKind(),
      defaultValue: false,
    ),
    ellipsoidField,
  ]),
  keywords: [
    'coordinate_format.keywords',
  ], // Suchbegriffe als ARB-Text (L10N-012)
  groups: ['group.coordinates'],
  order: 10,
  aliases: [
    ToolAlias('coords_formatconverter'),
    ToolAlias('FormatConverter_coords_formatconverter'),
  ],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Hartwig Koch, Frank Naberfeld\n(Robert Bosch GmbH)',
      title: 'Verfahren zur Festlegung einer Ortsposition und Vorrichtung zur elektronischen Verarbeitung von Ortspositionen\nPatent DE 102 39 432.6',
      year: 2002,
      month: 8,
      day: 28,
      licenseType: ToolLicenseType.freeToUse,
      sourceUrl: 'https://web.archive.org/web/20240720180713/https://patentimages.storage.googleapis.com/8c/d1/46/c983120d1aea7b/DE10239432A1.pdf',
    ),
    ToolLicensePortedCode(
      author: 'Jan van der Laan',
      title: 'rijksdriehoek',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250630124332/https://github.com/djvanderlaan/rijksdriehoek/blob/master/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20250630124702/https://github.com/djvanderlaan/rijksdriehoek',
    ),
    ToolLicenseOnlineArticle(
      author: 'F.H. Schreutelkamp, Strang van Hees\n(De Koepel)',
      title: 'Benaderingsformules voor de transformatie tussen RD- en WGS84-kaartcoördinaten',
      sourceUrl: 'https://web.archive.org/web/20041206052853/http://www.dekoepel.nl/pdf/Transformatieformules.pdf',
    ),
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Global Area Reference System',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://en.wikipedia.org/w/index.php?title=Wikipedia:Text_of_the_Creative_Commons_Attribution-ShareAlike_4.0_International_License&oldid=1162946924',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Global_Area_Reference_System&oldid=1127203453',
    ),
    ToolLicenseOnlineArticle(
      author: 'National Geospatial-Intelligence Agency',
      title: 'Article: Global Area Reference System (GARS)',
      year: 2006,
      month: 10,
      day: 6,
      sourceUrl: 'https://web.archive.org/web/20061020155156/http://earth-info.nga.mil/GandG/coordsys/grids/gars.html',
    ),
    ToolLicensePortedCode(
      author: 'Taisuke Fukuno',
      title: 'Geo3x3',
      licenseType: ToolLicenseType.cc0,
      licenseUrl: 'https://web.archive.org/web/20250630130101/https://github.com/taisukef/Geo3x3?tab=CC0-1.0-1-ov-file#readme',
      sourceUrl: 'https://web.archive.org/web/20250507134944/https://github.com/taisukef/Geo3x3/',
    ),
    ToolLicenseOnlineArticle(
      author: '@sa2da',
      title: 'GeoHex',
      licenseType: ToolLicenseType.mit,
      licenseUrl:
          'https://web.archive.org/web/20240301005527/http://www.geohex.org/',
      sourceUrl:
          'https://web.archive.org/web/20240301005527/http://www.geohex.org/',
    ),
    ToolLicensePortedCode(
      author: 'Chikura Shinsaku',
      title: 'geohex4j',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250630131013/https://github.com/chsh/geohex4j?tab=readme-ov-file#license',
      sourceUrl: 'https://web.archive.org/web/20230226071438/https://github.com/chsh/geohex4j',
    ),
    ToolLicenseOnlineArticle(
      author: 'Ziyad S. Al-Salloum (makaney.net)',
      title: 'Makaney Code FAQ',
      year: 2011,
      licenseType: ToolLicenseType.freeToUse,
      licenseUrl: 'https://web.archive.org/web/20230719211854/http://www.makaney.net/mkc_standard.html',
      sourceUrl: 'https://web.archive.org/web/20230719211854/http://www.makaney.net/mkc_standard.html',
    ),
    ToolLicensePortedCode(
      author: '@Google',
      title: 'Open Location Code',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20250116091702/https://github.com/google/open-location-code/blob/main/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20250524075014/https://github.com/google/open-location-code',
    ),
    ToolLicenseOnlineArticle(
      author: 'OpenStreetMap.org and contributors',
      title: 'Slippy map tilenames',
      licenseType: ToolLicenseType.ccBySa2,
      licenseUrl: 'https://wiki.openstreetmap.org/w/index.php?title=Wiki_content_license&oldid=2661763',
      sourceUrl: 'https://wiki.openstreetmap.org/w/index.php?title=Slippy_map_tilenames&oldid=2689774',
    ),
    ToolLicenseOnlineArticle(
      author: 'Bundesamt für Landestopografie Schweiz swisstopo',
      title: 'Formeln und Konstanten für die Berechnung der Schweizerischen schiefachsigen Zylinderprojektion und der Transformation zwischen Koordinatensystemen',
      year: 2016,
      month: 12,
      sourceUrl: 'https://web.archive.org/web/20210511074533/https://www.swisstopo.admin.ch/content/swisstopo-internet/de/topics/survey/reference-systems/switzerland/_jcr_content/contentPar/tabs/items/dokumente_publikatio/tabPar/downloadlist/downloadItems/517_1459343190376.download/refsys_d.pdf',
    ),
    ToolLicensePortedCode(
      author: 'Thomas \'moenk\' Mönkemeier\n(moenk.de)',
      title: 'GK nach GPS/GPS nach GK',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'PN in geoclub.de forum',
        year: 2013,
      ),
      sourceUrl: 'https://web.archive.org/web/20121102023141/http://www.moenk.de/index.php?serendipity[subpage]=downloadmanager&level=1&thiscat=4',
    ),
    ToolLicensePortedCode(
      author: 'Patrick \'PattuX\' Wienhöft (GitHub)',
      title: 'Auto Reverse Wherigo Solver',
      sourceUrl: 'https://web.archive.org/web/20201111160230/https://github.com/PattuX/auto_reverse_wig_solver',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250630134152/https://github.com/PattuX/auto_reverse_wig_solver/blob/master/LICENSE.txt',
    ),
    ToolLicensePortedCode(
      author: 'MZCacheHunter',
      title: 'The Reverse Cache (10Y)',
      sourceUrl: 'https://web.archive.org/web/20251105192200/https://www.wherigo.com/cartridge/details.aspx?CGUID=62e80ba9-8ce2-4c1b-90d3-64740526966b',
      licenseType: ToolLicenseType.reproductionNeeded,
    ),
    ToolLicensePortedCode(
      author: 'Google Inc.',
      title: 's2-geometry-library-java',
      sourceUrl: 'https://web.archive.org/web/20240903110359/https://github.com/google/s2-geometry-library-java/tree/master',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20240903110701/https://github.com/google/s2-geometry-library-java/tree/master?tab=Apache-2.0-1-ov-file',
    ),
    ToolLicensePortedCode(
      author: 'Stichting Mapcode Foundation (mapcode.com)',
      title: 'mapcode-js',
      licenseType: ToolLicenseType.apache2,
      licenseUrl: 'https://web.archive.org/web/20250630133145/https://github.com/mapcode-foundation/mapcode-js/blob/master/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20240303102849/https://github.com/mapcode-foundation/mapcode-js',
    ),
    ToolLicenseOnlineArticle(
      author: 'IOGP',
      title: 'EPSG Geodetic Parameter Dataset',
      sourceUrl: 'https://epsg.org/',
    ),
  ],
);
