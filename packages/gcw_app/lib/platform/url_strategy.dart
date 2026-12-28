/// Adressen ohne `#` im Web (NAV-013, UI-Spec WEB-24).
///
/// `usePathUrlStrategy` tut außerhalb des Webs nichts. Der Server muss für jede
/// Adresse ohne Datei `index.html` liefern, sonst scheitert das Neuladen.
library;

import 'package:flutter_web_plugins/url_strategy.dart' show usePathUrlStrategy;

void configureUrlStrategy() => usePathUrlStrategy();
