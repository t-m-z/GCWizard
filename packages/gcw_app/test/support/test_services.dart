// Testaufbau der Dienste: bewusst außerhalb von `lib/`, damit die
// Produktions-App die sofort geladene Registry nicht referenziert (P4).
import 'package:gcw_app/platform/map/map_surface.dart';
import 'package:gcw_app/src/file_picker_port.dart';
import 'package:gcw_app/src/history.dart';
import 'package:gcw_app/src/location_port.dart';
import 'package:gcw_app/src/services.dart';
import 'package:gcw_app/src/usage.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/all_tools.dart';

import 'fake_map_surface.dart';

AppServices inMemoryServices({
  Clock? now,
  IdGenerator? newId,
  AssetSource? assets,
  KeyValueStore? storage,
  FilePickerPort? filePicker,
  LocationPort location = const UnwiredLocation(),
  SoundDecoder? decodeSound,
  int Function()? newSeed,
  UrlOpener? openUrl,
  FileSaver? saveFile,
  MapSurface mapSurface = const FakeMapSurface(),

  /// `true` = Erststart: Die Willkommensseite steht noch aus.
  bool welcome = false,
}) {
  final store = storage ?? InMemoryKeyValueStore();
  var counter = 0;
  final services = AppServices(
    history: HistoryStore(store),
    usage: UsageStore(store),
    storage: store,
    assets: assets ?? const InMemoryAssetSource(),
    now: now ?? () => DateTime(2026, 1, 1),
    newId: newId ?? () => 'id-${++counter}',
    filePicker: filePicker ?? const UnwiredFilePicker(),
    location: location,
    decodeSound: decodeSound ?? (_, _) async => null,
    newSeed: newSeed ?? () => 42,
    openUrl: openUrl ?? (_) async => false,
    saveFile: saveFile ?? (_) async => false,
    mapSurface: mapSurface,
    tools: toolDefinitions,
    // Gleiches Verhalten wie der generierte Lader: unbekannte ID → eigener Typ.
    loadTool: (id) async => toolEntries.firstWhere(
      (entry) => entry.id == id,
      // Symboltabellen haben kein `run.dart` und stehen nicht in `toolEntries`.
      orElse: () => ToolEntry(
        SymbolTableTool(
          symbolTableDefinitions.firstWhere(
            (d) => d.id == id,
            orElse: () => throw UnknownToolException(id),
          ),
        ),
      ),
    ),
  );
  if (!welcome) services.profile.dismissWelcome(forever: false);
  return services;
}
