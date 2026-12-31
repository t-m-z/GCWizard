// Varianten-Konfiguration ohne Build prüfen (P1, BUILD-001..005, BUILD-020).
//
// Liest die native Konfiguration (Gradle, Manifest) als Text und prüft je
// Variante App-ID, App-Name, Logo-Ressource und das Web-Speicherpräfix.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

const _densities = {
  'mdpi': 1,
  'hdpi': 1.5,
  'xhdpi': 2,
  'xxhdpi': 3,
  'xxxhdpi': 4,
};

/// Breite laut Kopf der PNG-Datei.
int _pngWidth(String path) =>
    ByteData.sublistView(File(path).readAsBytesSync()).getUint32(16);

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

      test('eigenes App-Symbol in allen Größen (ADR-0022)', () {
        final folder = flavor == 'normal' ? 'main' : flavor;
        for (final MapEntry(key: density, value: scale) in _densities.entries) {
          final res = 'android/app/src/$folder/res/mipmap-$density';
          expect(_pngWidth('$res/ic_launcher.png'), 48 * scale);
          expect(_pngWidth('$res/ic_launcher_foreground.png'), 108 * scale);
        }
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

  test('jede Variante hat ein anderes Symbol', () {
    final icons = {
      for (final folder in ['main', 'gold', 'nightly'])
        base64Encode(
          File('android/app/src/$folder/res/mipmap-xxxhdpi/ic_launcher.png')
              .readAsBytesSync(),
        ),
    };
    expect(icons, hasLength(3));
  });

  test('Build liegt über dem der alten App, sonst scheitert das Update', () {
    final build = RegExp(
      r'^version: \S+\+(\d+)$',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
    expect(int.parse(build), greaterThan(382));
  });

  test('Web-Manifest: Name und Symbole (ui:WEB-38)', () {
    final manifest = jsonDecode(
      File('web/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(manifest['name'], 'GC Wizard');
    expect(manifest['display'], 'standalone');
    final icons = (manifest['icons']! as List).cast<Map<String, Object?>>();
    for (final icon in icons) {
      final width = _pngWidth('web/${icon['src']}');
      expect(icon['sizes'], '${width}x$width');
    }
  });

  test('ohne Angabe gilt normal ohne Präfix', () {
    expect(appChannel, 'normal');
    expect(storagePrefix, '');
  });
}
