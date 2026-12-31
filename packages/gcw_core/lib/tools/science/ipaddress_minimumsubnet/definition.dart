/// Gemeinsames Netzwerk zweier IP-Adressen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ipAddressMinimumSubnetDefinition = ToolDefinition(
  id: 'ipaddress_minimumsubnet',
  aliases: [ToolAlias('IPAddressMinimumSubnet_ipaddress_minimumsubnet')],
  titleKey: 'tool.ipaddress_minimumsubnet',
  descriptionKey: 'ipaddress_minimumsubnet.description',
  category: 'science',
  groups: ['group.ip_addresses'],
  body: FormBody([
    FieldSpec(
      'first',
      'ipaddress_minimumsubnet.first',
      TextFieldKind(),
      defaultValue: '192.168.1.10',
    ),
    FieldSpec(
      'second',
      'ipaddress_minimumsubnet.second',
      TextFieldKind(),
      defaultValue: '192.168.2.20',
    ),
  ]),
  keywords: ['ipaddress_minimumsubnet.keywords'],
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
