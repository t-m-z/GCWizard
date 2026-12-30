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

final class AppServices {
  final HistoryStore history;
  final UsageStore usage;
  final FavoritesStore favorites;

  /// Profil und ausstehende Willkommensseite.
  final ProfileStore profile;

  /// App-Zwischenablage (Kern-Dienst, STATE-039).
  final ClipboardService clipboard;
  final KeyValueStore storage;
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

  final UrlOpener openUrl;
  final FileSaver saveFile;

  /// Zeichnet Karten (ADR-0013).
  final MapSurface mapSurface;

  /// Metadaten für Liste, Suche und Gruppen; lädt keine Tool-Module.
  final List<ToolDefinition> tools;

  /// Lädt ein Tool-Modul bei Bedarf (Web: eigener Chunk).
  final ToolLoader loadTool;

  AppServices({
    required this.history,
    required this.usage,
    required this.storage,
    required this.assets,
    required this.now,
    required this.newId,
    required this.tools,
    required this.loadTool,
    required this.openUrl,
    required this.saveFile,
    required this.mapSurface,
    FavoritesStore? favorites,
    ClipboardService? clipboard,
    this.filePicker = const UnwiredFilePicker(),
    this.location = const UnwiredLocation(),
    this.decodeSound = _noSound,
    this.newSeed = randomSeed,
  }) : favorites = favorites ?? FavoritesStore(storage),
       profile = ProfileStore(storage),
       clipboard =
           clipboard ?? ClipboardService(storage, now: now, newId: newId);

  /// Produktionsaufbau. `factory`: ein Konstruktor, der erst Teile baut und
  /// dann das fertige Objekt zurückgibt (hier: ein Store für alle Dienste).
  factory AppServices.standard() {
    final storage = PrefsKeyValueStore(prefix: storagePrefix);
    return AppServices(
      history: HistoryStore(storage),
      usage: UsageStore(storage),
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
