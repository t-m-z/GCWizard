/// Quellen der irrationalen Zahlen (TOOL-017), übernommen aus der alten App.
library;

import '../../src/tool.dart';

const List<ToolLicense> irrationalNumberLicenses = [
  ToolLicenseOnlineArticle(
    author: 'Randall Munroe (xkcd.com)',
    title: 'xkcd 1292: Pi vs. Tau',
    licenseType: ToolLicenseType.ccNc25,
    licenseUrl: 'https://web.archive.org/web/20240715221350/https://creativecommons.org/licenses/by-nc/2.5/',
    sourceUrl:
        'https://web.archive.org/web/20260822230006/https://xkcd.com/1292/',
  ),
  ToolLicenseOnlineArticle(
    author: 'Manon Bischoff',
    title: 'Streit um die Kreiskonstante',
    publisher: 'Spektrum.de',
    sourceUrl: 'https://web.archive.org/web/20260423001307/https://www.spektrum.de/news/pi-versus-tau-streit-um-die-kreiszahl/2314219',
  ),
  ToolLicenseOnlineArticle(
    author: 'The On-Line Encyclopedia of Integer Sequences (OEIS)',
    title: 'A019692',
    sourceUrl: 'https://web.archive.org/web/20230407105028/https://oeis.org/A019692/b019692.txt',
  ),
];
