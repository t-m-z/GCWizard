/// Kanal des Builds (BUILD-020/021, ADR-0022).
///
/// Quelle ist Flutters `appFlavor` (gesetzt durch `--flavor` auf Android/iOS).
/// Ausnahme Web: `flutter build web` kennt kein `--flavor`; dort kommt der
/// Kanal aus `--dart-define=APP_FLAVOR=gold` (BUILD-021, Web-Ausnahme).
library;

import 'package:flutter/services.dart' as services show appFlavor;

/// Kanal: `normal`, `gold` oder `nightly`.
String get appChannel =>
    services.appFlavor ??
    const String.fromEnvironment('APP_FLAVOR', defaultValue: 'normal');

/// Präfix für den Schlüsselraum; `normal` bleibt ohne Präfix.
String get storagePrefix => storagePrefixFor(appChannel);

/// Reine Zuordnung Kanal → Präfix (testbar ohne Build, `flavor_config_test.dart`).
String storagePrefixFor(String channel) =>
    channel == 'normal' ? '' : '$channel/';
