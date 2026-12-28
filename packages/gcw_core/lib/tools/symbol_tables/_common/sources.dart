/// Quellen, die mehrere Symboltabellen in ihrer `licenses.dart` nennen.
library;

import '../../../src/licenses.dart';

const cullyLongSource = ToolLicenseOfflineBook(
  author: 'Cully Long',
  title: 'How to puzzle caches. Lessons, tips, tricks and hints for solving geocache puzzles',
  year: 2019,
  isbn: '978-0-9973488-9-7',
  publisher: 'single atom books',
);

const dniSource = ToolLicenseFont(
  author: 'Colin Arenz, Sebastian Ochs',
  title: "D'ni Script",
  sourceUrl: 'http://web.archive.org/web/20240729092553/http://linguists.riedl.org/old/sebastian/index.htm',
  year: 2000,
  licenseType: ToolLicenseType.freeToUse,
  licenseUrl: 'http://web.archive.org/web/20230604223058/http://linguists.riedl.org/old/sebastian/readme.htm',
);

const gcMuseumSource = ToolLicenseOfflineArticle(
  author: 'Museum of Geocaching',
  title: 'Museum of Geocaching (GC75CX3)',
);

const geocachingToolboxSource = ToolLicenseOnlineArticle(
  author: 'Japiejoo',
  title: 'Geocaching Toolbox Codetabellen',
  sourceUrl: 'https://web.archive.org/web/20240724071603/https://www.geocachingtoolbox.com',
  licenseType: ToolLicenseType.ccByNcNd3,
  licenseUrl: 'http://web.archive.org/web/20240728042550/https://creativecommons.org/licenses/by-nc-nd/3.0/deed.en',
);

const mayaGlyphsWikisourceSource = ToolLicenseOnlineArticle(
  author: 'Sylvanus Griswold Morley',
  title: 'An Introduction to the Study of the Maya Hieroglyphs, Chapter 3',
  sourceUrl: 'https://en.wikisource.org/w/index.php?title=An_Introduction_to_the_Study_of_the_Maya_Hieroglyphs/Chapter_3&oldid=12772621',
  publisher: 'Wikisource',
);

const myGeoToolsCodeTabellenSource = ToolLicenseOnlineArticle(
  author: 'Benny',
  title: 'myGEOTools Codetabellen',
  sourceUrl: 'https://web.archive.org/web/20240724071757/https://www.docdroid.net/fnNHMWs/alle-codetabellen-von-mygeotools-pdf',
  privatePermission: ToolLicensePrivatePermission(),
);

const oakIslandMysterySource = ToolLicenseOnlineArticle(
  author: 'www.OakIslandMystery.com',
  title: 'Oak Island cipher',
  sourceUrl: 'https://web.archive.org/web/20230322224111/https://www.oakislandmystery.com/community/coded-email',
  privatePermission: ToolLicensePrivatePermission(
    medium: 'e-mail',
    year: 2023,
    month: 6,
    day: 1,
  ),
);

const alphabetumAlphabetaCharacteresSource = ToolLicenseOnlineBook(
  author: 'Johannes Theodor de Bry, Johannes Israel de Bry',
  title: 'Alphabeta Et Characteres',
  sourceUrl: 'https://archive.org/details/librodimgiovanba00pala',
  year: 1596,
  licenseType: ToolLicenseType.publicDomain,
);

const polygraphieTrithemiusSource = ToolLicenseOnlineBook(
  author: 'Johannes Trithemius, published by Boston Public Library',
  title: 'Polygraphie et vniuerselle escriture cabalistique',
  sourceUrl:
      'https://archive.org/details/polygraphieetvni00trit/page/n7/mode/2up',
  year: 1561,
  licenseType: ToolLicenseType.publicDomain,
  licenseUrl: 'https://web.archive.org/web/20240205061241/https://www.bpl.org/digitization/locations/',
);

const wrixonGeheimsprachenSource = ToolLicenseOfflineBook(
  author: 'Fred B. Wrixon',
  title: 'Geheimsprachen',
  year: 2006,
  isbn: '978-3-8331-2562-1',
  publisher: 'Könemann Tandem Verlag GmbH',
);
