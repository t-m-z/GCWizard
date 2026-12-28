// Varianten-Konfiguration ohne Build prüfen (P1, BUILD-001..005, BUILD-020).
//
// Liest die native Konfiguration (Gradle, Manifest) als Text und prüft je
// Variante App-ID, App-Name, Logo-Ressource und das Web-Speicherpräfix.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/flavor.dart';

const _expected = {
  'normal': (id: 'de.sman42.gc_wizard', name: 'GC Wizard', prefix: ''),
  'gold': (
    id: 'de.sman42.gc_wizard_gold',
    name: 'GC Wizard Gold',
    prefix: 'gold/',
  ),
  'nightly': (
    id: 'de.sman42.gc_wizard_nightly',
    name: 'GC Wizard Nightly',
    prefix: 'nightly/',
  ),
};

/// Inhalt des `create("<flavor>") { ... }`-Blocks (ohne verschachtelte Blöcke).
String _flavorBlock(String gradle, String flavor) {
  final match = RegExp('create\\("$flavor"\\)\\s*\\{([^}]*)\\}')
      .firstMatch(gradle);
  expect(match, isNotNull, reason: 'Flavor $flavor fehlt in build.gradle.kts');
  return match!.group(1)!;
}

void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('genau drei Flavors in der Dimension channel (BUILD-001)', () {
    final names = RegExp(r'create\("(\w+)"\)')
        .allMatches(gradle)
        .map((m) => m.group(1))
        .toList();
    expect(names, ['normal', 'gold', 'nightly']);
    expect(gradle, contains('flavorDimensions += "channel"'));
  });

  for (final MapEntry(key: flavor, value: want) in _expected.entries) {
    group('Variante $flavor', () {
      test('App-ID und App-Name aus Gradle (BUILD-002/003)', () {
        final block = _flavorBlock(gradle, flavor);
        expect(block, contains('dimension = "channel"'));
        expect(block, contains('applicationId = "${want.id}"'));
        expect(
          block,
          contains('resValue("string", "app_name", "${want.name}")'),
        );
      });

      test('Logo-Ressource vorhanden (Prototyp: gemeinsames Icon)', () {
        // Zielbild ADR-0022: src/<flavor>/res/mipmap-*; sonst greift main.
        final flavorIcon = File(
          'android/app/src/$flavor/res/mipmap-mdpi/ic_launcher.png',
        );
        final mainIcon = File(
          'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
        );
        expect(flavorIcon.existsSync() || mainIcon.existsSync(), isTrue);
      });

      test('Web-Speicherpräfix (BUILD-020)', () {
        expect(storagePrefixFor(flavor), want.prefix);
      });
    });
  }

  test('Manifest bindet Name und Logo nur über Ressourcen (BUILD-004)', () {
    expect(manifest, contains('android:label="@string/app_name"'));
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
  });

  test('ohne Angabe gilt normal ohne Präfix', () {
    expect(appChannel, 'normal');
    expect(storagePrefix, '');
  });
}
