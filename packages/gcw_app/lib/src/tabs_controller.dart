/// Tab-Zustand und Persistenz (STATE-012/013/016, ADR-0038).
///
/// Der Host ist nur noch Oberfläche; Lade-/Speicherlogik, Vorschau und aktiver
/// Tab sind eigener, testbarer Zustand (UI-Spec „TabsController“, N9).
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import 'run_session.dart';
import 'services.dart';
import 'start_settings.dart';
import 'views/custom_views.dart';

/// Eine Ebene im Stapel eines Tabs (NAV-024).
final class TabFrame {
  final String frameId;
  final ToolEntry entry;
  final Map<String, Object?> values;

  /// Lauf-Sitzung dieses Frames; gehört dem Tab (RUN-011), entsteht lazy in
  /// [TabsController.sessionFor] und endet mit dem Frame (RUN-017).
  ToolSession? session;

  /// Adresse, mit der die Vorschau geöffnet wurde (Link, „Fortsetzen“); `null`
  /// = nur die Tool-ID. Steht nicht im Tab-Record.
  final Uri? link;
  TabFrame(this.frameId, this.entry, this.values, {this.link});
}

/// Ein Tab: Stapel von Frames, der oberste wird gezeigt (ADR-0048). Ein Tab
/// ohne Unter-Navigation ist ein Stapel mit einem Frame.
final class TabSnapshot {
  final String id;
  final List<TabFrame> frames;

  /// `display` des letzten Ergebnisses für die Vorschau (ADR-0049, A-35).
  String? resultPreview;

  /// Dateispeicher dieses Tabs (RAM, nie serialisiert; NAV-029, NAV-035).
  /// Alle Frames des Tabs teilen ihn; `closeTab` & Co. geben ihn frei.
  final AssetStore assets;

  TabSnapshot.frames(
    this.id,
    this.frames, {
    this.resultPreview,
    AssetStore? assets,
  }) : assets = assets ?? AssetStore(namespace: id);

  TabSnapshot(
    String id,
    ToolEntry entry,
    Map<String, Object?> values, {
    AssetStore? assets,
    Uri? link,
  }) : this.frames(id, [
         TabFrame('f0', entry, values, link: link),
       ], assets: assets);

  TabFrame get top => frames.last;
  ToolEntry get entry => top.entry;
  Map<String, Object?> get values => top.values;

  /// Anzahl Ebenen (1 = keine Unter-Navigation).
  int get depth => frames.length;
}

/// Baut die Lauf-Sitzung eines Frames (Tests setzen hier einen Fake ein).
typedef SessionFactory = ToolSession Function(ToolEntry entry);

class TabsController extends ChangeNotifier {
  TabsController(this.services, {SessionFactory? sessionFactory})
    : _sessionFactory =
          sessionFactory ?? ((entry) => createToolSession(services, entry));

  final AppServices services;
  final SessionFactory _sessionFactory;
  final List<TabSnapshot> tabs = [];
  TabSnapshot? preview;
  int index = 0;

  Future<void> load() async {
    final storage = services.storage;
    if (!(await StartSettings.load(storage)).restoreTabs) {
      for (final key in await storage.keys()) {
        if (key.startsWith('v1/tabs/')) await storage.remove(key);
      }
    }
    final ids = await storage.readStringList('v1/tabs/index') ?? const [];
    final loaded = <TabSnapshot>[];
    for (final id in ids) {
      final record = _readRecord(
        await services.storage.readString('v1/tabs/$id'),
      );
      if (record == null) continue;
      try {
        final frames = <TabFrame>[];
        for (final (toolId, values) in record.frames) {
          final target = services.resolve(toolId);
          if (target == null) throw UnknownToolException(toolId);
          frames.add(
            TabFrame(
              'f${frames.length}',
              await services.loadTool(target.tool.id),
              {...target.values, ...values},
            ),
          );
        }
        // Frisch geladen: leerer Speicher. Gespeicherte Verweise zeigen auf
        // nichts mehr („Datei nicht mehr da“, NAV-037).
        loaded.add(
          TabSnapshot.frames(
            id,
            frames,
            resultPreview: record.resultPreview,
            assets: _newStore(id),
          ),
        );
      } on UnknownToolException {
        continue;
      }
    }
    for (final old in tabs) {
      _disposeSessions(old);
    }
    tabs
      ..clear()
      ..addAll(loaded);
    // UI-Spec ST-113: Nach dem Start sind die Tabs da, aber keiner wird
    // angezeigt – die App beginnt auf der Startseite. Eine Vorschau (Tool
    // ohne Tab) überlebt den Neustart nicht.
    if (preview == null) index = 0;
    notifyListeners();
    unawaited(_warmViews());
  }

  bool _disposed = false;

  /// Lädt die Views der wiederhergestellten Tabs im Hintergrund, damit die
  /// Vorschau im Tabs-Sheet die View-Vorschau nutzt (NAV-031 a), auch bevor
  /// ein Tab nach dem Neustart geöffnet wurde. Ein Ladefehler bleibt still:
  /// Die Vorschau fällt auf den Standard zurück, und beim Öffnen des Tabs
  /// meldet die Tool-Seite den Fehler (NAV-034).
  Future<void> _warmViews() async {
    var changed = false;
    for (final tab in [...tabs, ?preview]) {
      final definition = tab.entry.definition;
      if (customViewFor(definition) != null || !hasCustomView(definition)) {
        continue;
      }
      try {
        await ensureCustomView(definition);
        changed = true;
      } on Object {
        continue;
      }
    }
    if (changed && !_disposed) notifyListeners();
  }

  /// Die Lauf-Sitzung des Frames; legt sie beim ersten Zugriff an. Eine
  /// Tool-Seite hört nur zu und besitzt sie nicht (RUN-016).
  ToolSession sessionFor(TabFrame frame) =>
      frame.session ??= _sessionFactory(frame.entry);

  /// Ein Speicher je Tab; der Namensraum ist je Prozesslauf eindeutig, damit
  /// ein gespeicherter Verweis nie auf eine neue, fremde Datei zeigt.
  AssetStore _newStore(String tabId) =>
      AssetStore(namespace: '$tabId.${services.now().microsecondsSinceEpoch}');

  /// Beendet alle Läufe des Tabs und gibt seinen Dateispeicher frei
  /// (RUN-017, NAV-036).
  void _disposeSessions(TabSnapshot? tab) {
    if (tab == null) return;
    for (final frame in tab.frames) {
      frame.session?.dispose();
      frame.session = null;
    }
    tab.assets.clear();
  }

  @override
  void dispose() {
    _disposed = true;
    _disposeSessions(preview);
    for (final tab in tabs) {
      _disposeSessions(tab);
    }
    super.dispose();
  }

  void open(
    ToolEntry entry, {
    Map<String, Object?> initial = const {},
    Uri? link,
  }) {
    _disposeSessions(preview);
    final id = services.newId();
    final store = _newStore(id);
    preview = TabSnapshot(
      id,
      entry,
      store.keep(Map.of(initial)),
      assets: store,
      link: link,
    );
    index = 0;
    _persistPreview();
    notifyListeners();
  }

  Future<void> openById(
    String id, {
    Map<String, Object?> initial = const {},
    Uri? link,
  }) async {
    final target = services.resolve(id);
    if (target == null) return; // unbekanntes Tool: Startseite bleibt
    try {
      final entry = await services.loadTool(target.tool.id);
      open(entry, initial: {...target.values, ...initial}, link: link);
    } on UnknownToolException {
      // Tool entfernt: Startseite bleibt
    }
  }

  /// Legt einen Tab mit diesen Werten an. Keine Höchstzahl (Maintainer-Entscheid).
  ///
  /// - [afterId] gesetzt („Tab kopieren“, APP-139): Die Kopie kommt direkt
  ///   hinter das Original, die angezeigte Seite bleibt stehen.
  /// - sonst (aus der Vorschau): Der neue Tab kommt ans Ende und wird gezeigt.
  void duplicate(
    ToolEntry entry,
    Map<String, Object?> values, {
    String? afterId,
  }) {
    // Dateien: Die Kopie bekommt eigene Exemplare im eigenen Speicher
    // (NAV-036); die Verweise der Quelle würden im neuen Tab nichts finden.
    final source = afterId == null ? preview : _find(afterId);
    final id = services.newId();
    final store = _newStore(id);
    final copy = TabSnapshot(
      id,
      entry,
      source == null
          ? store.keep(Map.of(values))
          : store.adopt(store.keep(Map.of(values)), source.assets),
      assets: store,
    );
    final original = afterId == null
        ? -1
        : tabs.indexWhere((tab) => tab.id == afterId);
    if (original >= 0) {
      tabs.insert(original + 1, copy);
      // Liegt der angezeigte Tab hinter der Einfügestelle, rückt er nach.
      if (index > original + 1) index++;
    } else {
      tabs.add(copy);
      index = tabs.length;
    }
    _persistTabs();
    notifyListeners();
  }

  /// Zeigt den Tab mit dieser ID (STATE-033: nie über die Listenposition).
  void selectId(String id) {
    final position = tabs.indexWhere((tab) => tab.id == id);
    if (position < 0) return;
    select(position + 1);
  }

  /// Intern und für Tests: 0 = kein Tab, 1… = Tab an Position n-1.
  void select(int value) {
    index = value;
    _persistTabs();
    notifyListeners();
  }

  void clearPreview() {
    if (preview == null) return;
    _disposeSessions(preview);
    preview = null;
    index = 0;
    _persistPreview();
    notifyListeners();
  }

  void closeCurrent() {
    if (preview != null) {
      _disposeSessions(preview);
      preview = null;
      _persistPreview();
      notifyListeners();
      return;
    }
    if (index == 0) return;
    final removed = tabs.removeAt(index - 1);
    _disposeSessions(removed);
    index = index > tabs.length ? tabs.length : index - 1;
    if (index < 0) index = 0;
    services.storage.remove('v1/tabs/${removed.id}');
    _persistTabs();
    notifyListeners();
  }

  /// Schließt einen Tab über seine ID (Tabs-Seite). Der angezeigte Tab bleibt
  /// angezeigt, auch wenn ein Tab davor verschwindet (Index rückt nach).
  void closeTab(String id) {
    final position = tabs.indexWhere((tab) => tab.id == id);
    if (position < 0) return;
    _disposeSessions(tabs.removeAt(position));
    if (index == position + 1) {
      index = 0;
    } else if (index > position + 1) {
      index--;
    }
    services.storage.remove('v1/tabs/$id');
    _persistTabs();
    notifyListeners();
  }

  /// Anzahl offener Tabs – eine Quelle für Leiste, Seitenleiste und Tabs-Seite (APP-5).
  int get count => tabs.length;

  /// Wird gerade ein Tool gezeigt (Vorschau oder Tab)?
  bool get showsTool => preview != null || index > 0;

  /// Zum Ziel zurück: Vorschau verwerfen, keinen Tab mehr anzeigen.
  void leaveTool() {
    _disposeSessions(preview);
    preview = null;
    index = 0;
    _persistPreview();
    _persistTabs();
    notifyListeners();
  }

  /// Speichert die Werte **des Tabs oder der Vorschau mit dieser ID**.
  ///
  /// Warum eine ID und kein Listenindex? Beim Schließen eines Tabs rutschen die
  /// folgenden Tabs nach vorn. Ein Rückruf mit altem Index würde sonst die Werte
  /// des Nachbarn überschreiben (STATE-033). Ebenso meldet sich eine Vorschau erst
  /// ab, wenn die nächste schon da ist. Eine unbekannte ID wird ignoriert.
  ///
  /// Mit [frameId] gilt der Schreibvorgang nur, solange dieser Frame noch im
  /// Stapel liegt (ein spätes Entprell-Signal eines entfernten Frames ändert
  /// nichts). [resultPreview] ist der `display` des letzten Ergebnisses.
  void snapshotTab(
    String id,
    Map<String, Object?> values, {
    String? frameId,
    String? resultPreview,
  }) {
    final tab = _find(id);
    if (tab == null) return;
    final frame = frameId == null
        ? tab.top
        : tab.frames.where((f) => f.frameId == frameId).firstOrNull;
    if (frame == null) return;
    frame.values
      ..clear()
      ..addAll(values);
    if (resultPreview != null) tab.resultPreview = _clip(resultPreview);
    _persistStack(tab);
  }

  /// Die Vorschau zeigt höchstens 80 Zeichen. Der Tab merkt sich darum nur den
  /// Anfang; ein Ergebnis mit vielen Megabyte passt im Web nicht in den Speicher.
  static String? _clip(String? display) =>
      display == null || display.length <= 500
      ? display
      : display.substring(0, 500);

  TabSnapshot? _find(String id) {
    if (preview?.id == id) return preview;
    return tabs.where((tab) => tab.id == id).firstOrNull;
  }

  /// Öffnet ein anderes Tool als neue Ebene im selben Tab (NAV-023/024).
  ///
  /// Liefert `false`, wenn der Tab fehlt, das Ziel nicht in `opensTools` des
  /// obersten Tools steht (TOOL-051) oder das Ziel unbekannt ist. Die Werte
  /// werden erst im Ziel nach TOOL-039 geprüft.
  Future<bool> push(String tabId, OpenToolAction action) async {
    final tab = _find(tabId);
    if (tab == null) return false;
    if (!tab.entry.definition.opensTools.contains(action.toolId)) return false;
    final ToolEntry target;
    try {
      target = await services.loadTool(action.toolId);
    } on UnknownToolException {
      return false;
    }
    if (_find(tabId) != tab) return false; // inzwischen geschlossen
    // Dateien wandern nur als Verweis ins Ziel (NAV-029): Ein `FileValue` der
    // Aktion landet im Speicher dieses Tabs, das Ziel bekommt den `AssetRef`.
    tab.frames.add(
      TabFrame(
        services.newId(),
        target,
        tab.assets.keep(Map.of(action.values)),
      ),
    );
    tab.resultPreview = null; // gehörte zum Eltern-Frame
    _persistStack(tab);
    notifyListeners();
    return true;
  }

  /// Entfernt den obersten Frame (NAV-025). Liefert `false` bei nur einem
  /// Frame: dann verlässt der Aufrufer das Tool wie bisher.
  bool pop(String tabId) {
    final tab = _find(tabId);
    if (tab == null || tab.depth <= 1) return false;
    tab.frames.removeLast().session?.dispose(); // Kind-Lauf endet (RUN-017)
    tab.resultPreview = null;
    _persistStack(tab);
    notifyListeners();
    return true;
  }

  /// „In neuem Tab öffnen“ beim Kind: kopiert **nur den obersten Frame**
  /// (NAV-026); das Original bleibt unverändert.
  void duplicateTop(String tabId) {
    final tab = _find(tabId);
    if (tab == null) return;
    duplicate(tab.entry, tab.values, afterId: preview == tab ? null : tab.id);
  }

  /// Vorschau für das Tabs-Sheet (NAV-031), aus dem Snapshot berechnet; startet
  /// nie einen Lauf. [title] kommt übersetzt von der Oberfläche.
  ///
  /// Vorrang (NAV-031): `ToolViewBuilder.previewOf` (eigene View) → `Tool.preview`
  /// → Standard. Eine kaputte View-Vorschau fällt auf die nächste Stufe zurück.
  TabPreview previewOf(TabSnapshot tab, {required String title}) {
    final definition = tab.entry.definition;
    final view = customViewFor(definition);
    if (view != null) {
      try {
        final own = view.previewOf(tab.values, title: title);
        if (own != null) return own;
      } on Object {
        // weiter mit der Standardvorschau
      }
    }
    return tab.entry.previewFor(
      tab.values,
      title: title,
      icon: definition.category,
      resultDisplay: tab.resultPreview,
      catalogs: catalogs,
    );
  }

  /// Merkt den `display` des letzten Ergebnisses für die Vorschau (ADR-0049
  /// Nr. 4); `null` löscht ihn (Fehler, leere Eingabe). Schreibt nur bei
  /// Änderung. Gilt für Tab und Vorschau-Tab; unbekannte ID wird ignoriert.
  void setResultPreview(String tabId, String? display) {
    final tab = _find(tabId);
    final preview = _clip(display);
    if (tab == null || tab.resultPreview == preview) return;
    tab.resultPreview = preview;
    _persistStack(tab);
  }

  /// Schließt **alle** Tabs und entsorgt ihre Läufe (ADR-0049 Nr. 1).
  void closeAll() {
    for (final tab in tabs) {
      _disposeSessions(tab);
      services.storage.remove('v1/tabs/${tab.id}');
    }
    tabs.clear();
    index = 0;
    _persistTabs();
    notifyListeners();
  }

  void _persistStack(TabSnapshot tab) {
    if (preview == tab) {
      _persistPreview();
    } else {
      _persistTab(tab);
    }
  }

  /// Liest einen Tab-Record (STATE-043): `v:2` mit `frames`, `v:1` als Stapel
  /// mit einem Frame; unbekannte Version oder Form → `null` (STATE-011).
  static ({List<(String, Map<String, Object?>)> frames, String? resultPreview})?
  _readRecord(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['data'] is! Map) return null;
      final data = (decoded['data'] as Map).cast<String, Object?>();
      switch (decoded['v']) {
        case 1:
          final toolId = data['toolId'];
          final values = data['values'];
          if (toolId is! String || values is! Map) return null;
          return (
            frames: [(toolId, values.cast<String, Object?>())],
            resultPreview: null,
          );
        case 2:
          final list = data['frames'];
          if (list is! List || list.isEmpty) return null;
          final frames = <(String, Map<String, Object?>)>[];
          for (final item in list) {
            if (item is! Map) return null;
            final toolId = item['toolId'];
            final values = item['values'];
            if (toolId is! String || values is! Map) return null;
            frames.add((toolId, values.cast<String, Object?>()));
          }
          final preview = data['resultPreview'];
          return (
            frames: frames,
            resultPreview: preview is String ? preview : null,
          );
        default:
          return null;
      }
    } on FormatException {
      return null;
    }
  }

  /// Schreibt immer `v:2` (nur IDs und Werte, keine Bytes; STATE-043).
  static String _encode(TabSnapshot tab) => jsonEncode({
    'v': 2,
    'data': {
      'frames': [
        for (final frame in tab.frames)
          {'toolId': frame.entry.id, 'values': frame.values},
      ],
      'resultPreview': ?tab.resultPreview,
    },
  });

  void _persistTab(TabSnapshot tab) {
    services.storage.writeString('v1/tabs/${tab.id}', _encode(tab));
  }

  void _persistTabs() {
    services.storage.writeStringList('v1/tabs/index', [
      for (final tab in tabs) tab.id,
    ]);
    for (final tab in tabs) {
      _persistTab(tab);
    }
    final active = index > 0 && index <= tabs.length ? tabs[index - 1].id : '';
    services.storage.writeString('v1/tabs/active', active);
  }

  void _persistPreview() {
    final current = preview;
    if (current == null) {
      services.storage.remove('v1/tabs/preview');
      return;
    }
    services.storage.writeString('v1/tabs/preview', _encode(current));
  }
}
