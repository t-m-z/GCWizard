import '../../../src/licenses.dart';

const symbolTableLicenses = <ToolLicense>[
  ToolLicenseImage(
    author: 'Breitkopf & Härtel KG (addizio.de)',
    title: 'Solmisation',
    sourceUrl: 'https://web.archive.org/web/20240722095602/https://www.addizio.de/wp-content/uploads/2019/04/Solmisation.zip',
    privatePermission: ToolLicensePrivatePermission(
      medium: 'e-mail',
      year: 2020,
      month: 8,
      day: 9,
    ),
    useType: ToolLicenseUseType.copy,
  ),
  ToolLicenseOnlineArticle(
    author: 'de.wikipedia.org and contributors',
    title: 'Solmisation',
    sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Solmisation&oldid=246661837',
    licenseType: ToolLicenseType.ccBySa4,
  ),
];
