/// IP-Adressen und Netzmasken: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ipAddressDefinition = ToolDefinition(
  id: 'ipaddress',
  aliases: [ToolAlias('IPAddress_ipaddress')],
  titleKey: 'tool.ipaddress',
  descriptionKey: 'ipaddress.description',
  exampleKey: 'ipaddress.example',
  category: 'science',
  groups: ['group.ip_addresses'],
  body: FormBody([
    FieldSpec(
      'address',
      'ipaddress.address',
      TextFieldKind(),
      defaultValue: '192.168.1.10',
    ),
    FieldSpec('mask', 'ipaddress.mask', TextFieldKind(), defaultValue: '24'),
  ]),
  keywords: ['ipaddress.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Krischan Jodies',
      title: 'IP Calculator',
      sourceUrl:
          'https://web.archive.org/web/20250701101320/https://jodies.de/ipcalc',
      licenseType: ToolLicenseType.gpl2,
    ),
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Netzmaske',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Netzmaske&oldid=256171407',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
