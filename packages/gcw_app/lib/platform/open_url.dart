/// Öffnet eine Adresse außerhalb der App. Einzige Datei, die `url_launcher`
/// kennt (Wrapper-Pflicht, Q4); alle anderen nutzen `AppServices.openUrl`.
library;

import 'package:flutter/services.dart' show PlatformException;
import 'package:url_launcher/url_launcher.dart';

/// `false`: Das Gerät hat keine App dafür oder lehnt die Adresse ab.
Future<bool> openUrl(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
