/// Einstellungen „Beim Start“, „Tabs wiederherstellen“ und „Verlauf speichern“
/// (STATE-036, ui:APP-167/168, ui:ST-69).
library;

import 'package:gcw_core/gcw_core.dart';

/// Womit die App beginnt.
enum StartAt { home, last, tools, favorites }

/// Ziele, die [StartAt.last] sich merkt. Die Startseite ist der Rückfall und
/// wird nicht gespeichert.
const _lastPages = {'tools', 'favorites'};

final class StartSettings {
  final StartAt page;
  final bool restoreTabs;
  final bool saveHistory;

  const StartSettings({
    this.page = StartAt.home,
    this.restoreTabs = true,
    this.saveHistory = true,
  });

  static const _pageKey = 'v1/settings/start.page';
  static const _tabsKey = 'v1/settings/tabs.restore';
  static const _historyKey = 'v1/settings/history.enabled';

  /// Unter `v1/meta/`: Das letzte Ziel gehört nicht in eine Sicherung.
  static const _lastKey = 'v1/meta/last_page';

  StartSettings copyWith({
    StartAt? page,
    bool? restoreTabs,
    bool? saveHistory,
  }) => StartSettings(
    page: page ?? this.page,
    restoreTabs: restoreTabs ?? this.restoreTabs,
    saveHistory: saveHistory ?? this.saveHistory,
  );

  /// Fehlt ein Wert oder ist er unbekannt, gilt der Standard.
  static Future<StartSettings> load(KeyValueStore store) async => StartSettings(
    page:
        StartAt.values.asNameMap()[await store.readString(_pageKey)] ??
        StartAt.home,
    restoreTabs: await store.readString(_tabsKey) != 'false',
    saveHistory: await store.readString(_historyKey) != 'false',
  );

  Future<void> save(KeyValueStore store) async {
    await store.writeString(_pageKey, page.name);
    await store.writeString(_tabsKey, '$restoreTabs');
    await store.writeString(_historyKey, '$saveHistory');
  }

  /// Adresse, mit der die App beginnt; `null` = Startseite.
  Future<String?> location(KeyValueStore store) async {
    final name = page == StartAt.last
        ? await store.readString(_lastKey)
        : page.name;
    return _lastPages.contains(name) ? '/$name' : null;
  }

  /// Merkt sich das besuchte Ziel [name].
  static Future<void> visited(KeyValueStore store, String name) =>
      _lastPages.contains(name)
      ? store.writeString(_lastKey, name)
      : store.remove(_lastKey);
}
