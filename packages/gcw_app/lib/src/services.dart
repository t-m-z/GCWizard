/// Composition Root: Die App baut ihre Dienste an **einer** Stelle (SOLID „D“).
///
/// Widgets erzeugen keine Stores und keine Plattform-Objekte (ARC-007/012).
/// Im Test werden ein `InMemoryKeyValueStore`, eine feste Uhr und fortlaufende
/// IDs eingesetzt (`test/support/test_services.dart`).
///
/// Beim Start lädt die App nur `toolDefinitions` (Daten für Liste und Suche).
/// Ein Tool-Modul kommt erst mit `loadTool` beim Öffnen – im Web als eigener
/// JavaScript-Teil (deferred import, P4).
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart' as core;
import 'package:gcw_core/gcw_core.dart';

import '../platform/files.dart' as platform;
import '../platform/location.dart' as platform;
import '../platform/map/flutter_map_surface.dart';
import '../platform/map/map_surface.dart';
import '../platform/open_url.dart' as platform;
import '../platform/sound.dart' as platform;
import '../platform/sound_player.dart' as platform;
import 'favorites.dart';
import 'fields/seed_field.dart';
import 'file_picker_port.dart';
import 'flavor.dart';
import 'history.dart';
import 'location_port.dart';
import 'prefs_key_value_store.dart';
import 'profile.dart';
import 'retention_settings.dart';
import 'root_bundle_asset_source.dart';
import 'sealable_store.dart';
import 'sounds.dart';
import 'usage.dart';

/// `typedef` gibt Funktionstypen einen Namen: lesbarer als die volle Signatur.
typedef Clock = DateTime Function();
typedef IdGenerator = String Function();
typedef ToolLoader = Future<ToolEntry> Function(String id);

/// Öffnet eine Adresse außerhalb der App; `false` = ging nicht.
typedef UrlOpener = Future<bool> Function(Uri url);

/// Speichert eine Datei an einem Ort, den der Nutzer wählt; `false` =
/// abgebrochen. Ein Fehler beim Schreiben wird geworfen.
typedef FileSaver = Future<bool> Function(FileValue file);

/// Ohne Plattform lässt sich kein Ton entpacken.
Future<Uint8List?> _noSound(Uint8List bytes, String extension) async => null;

Future<void> _keepOldApp(Iterable<String> keys) async {}

final class AppServices {
  final HistoryStore history;
  final UsageStore usage;
  final FavoritesStore favorites;

  /// Profil und ausstehende Willkommensseite.
  final ProfileStore profile;

  /// App-Zwischenablage (Kern-Dienst, STATE-039).
  final ClipboardService clipboard;
  final SealableStore _storage;
  KeyValueStore get storage => _storage;
  final AssetSource assets;
  final Clock now;
  final IdGenerator newId;

  /// Neue Startzahl für Tools mit Zufall (ARCH-013).
  final SeedSource newSeed;

  /// Dateiauswahl der Plattform (UI-029).
  final FilePickerPort filePicker;

  /// Eigener Standort (ARCH-005).
  final LocationPort location;

  /// Entpackt MP3, OGG und Ähnliches für Tools, die Ton lesen.
  final SoundDecoder decodeSound;

  final SoundPort _sound;

  /// Spielt Töne ab.
  final Sounds sounds;

  final UrlOpener openUrl;
  final FileSaver saveFile;

  /// Zeichnet Karten (ADR-0013).
  final MapSurface mapSurface;

  /// Metadaten für Liste, Suche und Gruppen; lädt keine Tool-Module.
  final List<ToolDefinition> tools;

  /// Lädt ein Tool-Modul bei Bedarf (Web: eigener Chunk).
  final ToolLoader loadTool;

  /// Entfernt die Schlüssel der alten App auf diesem Gerät.
  final Future<void> Function(Iterable<String> keys) eraseOldApp;

  AppServices({
    required KeyValueStore storage,
    required Clock now,
    required IdGenerator newId,
    required AssetSource assets,
    required List<ToolDefinition> tools,
    required ToolLoader loadTool,
    required UrlOpener openUrl,
    required FileSaver saveFile,
    required MapSurface mapSurface,
    FilePickerPort filePicker = const UnwiredFilePicker(),
    LocationPort location = const UnwiredLocation(),
    SoundDecoder decodeSound = _noSound,
    SoundPort sound = const UnwiredSound(),
    SeedSource newSeed = randomSeed,
    Future<void> Function(Iterable<String> keys) eraseOldApp = _keepOldApp,
  }) : this._(
         SealableStore(storage),
         now: now,
         newId: newId,
         assets: assets,
         tools: tools,
         loadTool: loadTool,
         openUrl: openUrl,
         saveFile: saveFile,
         mapSurface: mapSurface,
         filePicker: filePicker,
         location: location,
         decodeSound: decodeSound,
         sound: sound,
         newSeed: newSeed,
         eraseOldApp: eraseOldApp,
       );

  /// Alle Stores entstehen hier aus einem Speicher.
  AppServices._(
    this._storage, {
    required this.assets,
    required this.now,
    required this.newId,
    required this.tools,
    required this.loadTool,
    required this.openUrl,
    required this.saveFile,
    required this.mapSurface,
    required this.filePicker,
    required this.location,
    required this.decodeSound,
    required SoundPort sound,
    required this.newSeed,
    required this.eraseOldApp,
  }) : _sound = sound,
       sounds = Sounds(sound),
       history = HistoryStore(_storage),
       usage = UsageStore(_storage),
       favorites = FavoritesStore(_storage),
       profile = ProfileStore(_storage),
       clipboard = ClipboardService(_storage, now: now, newId: newId);

  /// Dieselben Dienste mit frisch gelesenen Daten (ui:ST-224). Was die alten
  /// danach noch schreiben, geht ins Leere.
  AppServices renew() {
    _storage.seal();
    return AppServices(
      storage: _storage.inner,
      now: now,
      newId: newId,
      assets: assets,
      tools: tools,
      loadTool: loadTool,
      openUrl: openUrl,
      saveFile: saveFile,
      mapSurface: mapSurface,
      filePicker: filePicker,
      location: location,
      decodeSound: decodeSound,
      sound: _sound,
      newSeed: newSeed,
      eraseOldApp: eraseOldApp,
    );
  }

  /// Produktionsaufbau. `factory`: ein Konstruktor, der erst Teile baut und
  /// dann das fertige Objekt zurückgibt (hier: ein Store für alle Dienste).
  factory AppServices.standard() {
    final storage = PrefsKeyValueStore(prefix: storagePrefix);
    return AppServices(
      storage: storage,
      assets: const RootBundleAssetSource(),
      now: DateTime.now,
      newId: () => DateTime.now().microsecondsSinceEpoch.toString(),
      tools: core.toolDefinitions,
      loadTool: core.loadTool,
      openUrl: platform.openUrl,
      saveFile: platform.saveFile,
      mapSurface: const FlutterMapSurface(),
      filePicker: const platform.PlatformFilePicker(),
      location: const platform.PlatformLocation(),
      decodeSound: platform.decodeSound,
      sound: platform.PlatformSound(),
      // Im Web teilen sich alle Kanäle eine Ablage. Nur die Normal-Variante
      // löst die alte App ab und darf deren Daten löschen.
      eraseOldApp: storagePrefix.isEmpty ? removeLegacyPrefs : _keepOldApp,
    );
  }

  /// Räumt Verlauf und App-Zwischenablage nach den gespeicherten Einstellungen
  /// auf. Aufrufer: App-Start und [saveRetention] – nie bei jedem Speichern.
  Future<void> cleanUp() async {
    final s = await RetentionSettings.load(storage);
    await history.cleanUp(
      days: s.historyDays,
      entries: s.historyEntries,
      now: now(),
    );
    await clipboard.cleanUp(days: s.clipboardDays, entries: s.clipboardEntries);
  }

  /// Speichert geänderte Aufräum-Einstellungen und räumt sofort auf.
  Future<void> saveRetention(RetentionSettings settings) async {
    await settings.save(storage);
    await cleanUp();
  }

  /// Löst auch frühere IDs auf (NAV-005); `null` = unbekannt.
  ToolTarget? resolve(String id) => resolveTool(tools, id);

  /// Tool-Definition zu einer ID oder `null` (alter Link, entferntes Tool).
  ToolDefinition? toolById(String id) {
    for (final tool in tools) {
      if (tool.id == id) return tool;
    }
    return null;
  }
}
