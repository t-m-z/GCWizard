/// Der App-Rahmen: vier Ziele, Tabs, Seitenleiste oder untere Leiste (U1, U3).
///
/// Nach UI-Spezifikation `05-app-rahmen.md` §1 (D24):
/// - genau vier Ziele: Start, Tools, Favoriten, Tabs (APP-1);
/// - `compact` (< 600 dp): untere Leiste, im Tool ausgeblendet (APP-6–8);
/// - `medium`/`expanded`: Seitenleiste 248 dp mit „Offene Tools“ und „Menü“
///   unten; sie bleibt auch im Tool sichtbar (APP-11–18);
/// - die Zahl am Ziel „Tabs“ kommt immer aus `TabsController.count` (APP-5).
///
/// Diese Datei ist nur Darstellung. Zustand liegt in `TabsController` (Tabs),
/// `FavoritesStore` (Favoriten) und den Stores für Verlauf und Nutzung.
///
/// Flutter-Begriffe für Einsteiger:
/// - `IndexedStack` zeigt genau ein Kind, **hält aber alle am Leben**. Darum
///   behält jeder Tab seine Eingaben, wenn man wechselt (U3).
/// - `ValueKey('tab-<id>')` sagt Flutter, welches Kind welcher Tab ist. Ohne
///   Schlüssel würde Flutter nach Position zuordnen – nach dem Schließen eines
///   Tabs bekäme der Nachbar den falschen Zustand (STATE-033).
/// - `addPostFrameCallback`: „nach dem Zeichnen ausführen“. Während des Bauens
///   darf eine neue Adresse den Zustand noch nicht ändern.
/// - `addListener` + `setState`: Der Rahmen hört auf `TabsController` und
///   `FavoritesStore` (beide `ChangeNotifier`) und baut sich bei jeder
///   Meldung neu. `ListenableBuilder` wäre die feinere Alternative.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'src/tokens.dart';

import 'app/locations.dart';
import 'src/app_scope.dart';
import 'src/customize_sheet.dart';
import 'src/deeplink.dart';
import 'src/destination_pages.dart';
import 'src/frame_data.dart';
import 'src/history.dart';
import 'src/history_page.dart';
import 'src/l10n.dart';
import 'src/language_choice.dart';
import 'src/not_found_page.dart';
import 'src/profile.dart';
import 'src/search_page.dart';
import 'src/services.dart';
import 'src/start_page.dart';
import 'src/start_settings.dart';
import 'src/tabs_controller.dart';
import 'src/tabs_sheet.dart';
import 'src/tool_list_page.dart';
import 'src/tool_page.dart';
import 'src/tool_sort.dart';
import 'src/tool_info_sheet.dart';
import 'src/tool_tile.dart';

/// Die Ziele des Rahmens, in dieser Reihenfolge (APP-1). `tabs` und `menu`
/// sind **Aktionsziele**: Sie öffnen ein Sheet und ändern die Auswahl nicht
/// (ADR-0049 Nr. 1 und 5).
enum AppDestination { start, tools, favorites, tabs, menu }

/// „Menü“ als fünftes Ziel der unteren Leiste (ADR-0049 Nr. 5, NAV-033).
/// `false` = Rückfall: Menü oben (⋮ in der Kopfzeile). Der Test bei 360 dp
/// und Textskala 3.0 (`tab_host_menu_test.dart`) belegt, dass fünf Ziele
/// ohne Überlauf passen; deshalb ist der Standard `true`.
const bool menuInNavigationBar = true;

/// Meldet die neue Adresse des Rahmens. [replace] = kein neuer Eintrag im
/// Browserverlauf (nur Schreibweise angeglichen).
typedef LocationChanged = void Function(Uri location, {required bool replace});

class TabHost extends StatefulWidget {
  const TabHost({
    super.key,
    required this.services,
    required this.data,
    required this.location,
    required this.onLocation,
    this.menuInBar = menuInNavigationBar,
  });

  final AppServices services;
  final FrameData data;

  /// Gültige Adresse (Umleitungen sind schon angewendet).
  final Uri location;
  final LocationChanged onLocation;

  /// Menü unten (fünftes Ziel) statt oben; Standard laut ADR-0049.
  final bool menuInBar;

  @override
  State<TabHost> createState() => _TabHostState();
}

/// Adresse und Zustand gehen in beide Richtungen:
/// - Der Nutzer ändert etwas → [_sync] meldet die neue Adresse.
/// - Die Adresse ändert sich (Link, Zurück im Browser) → [_apply] stellt den
///   Zustand her. Solange das läuft, meldet [_sync] nichts.
class _TabHostState extends State<TabHost> {
  late final TabsController _tabs;

  /// Adresse der Seite unter dem Tool: ein Ziel, eine Gruppe oder `/404`.
  String get _root => _rootLocation;
  String _rootLocation = AppLocations.start;
  set _root(String location) {
    final before = _destination;
    _rootLocation = location;
    if (_destination case final destination? when destination != before) {
      // Für „Beim Start: zuletzt besucht“.
      StartSettings.visited(_services.storage, destination.name).ignore();
    }
  }

  /// Sortierung, mit der „Alle Tools“ öffnet (ui:APP-86); `null` =
  /// Einstellung.
  ToolSort? _allSort;

  /// Suchtext der Suchansicht. Er bleibt, solange man aus ihr ein Tool öffnet,
  /// und wird beim Wechsel zu einem Ziel verworfen (ui:APP-10).
  String _query = '';

  /// Die Suche der gezeigten Sprache.
  (String, ToolSearch)? _searchOf;

  ToolSearch _search(String locale) {
    if (_searchOf case (final of, final search) when of == locale) {
      return search;
    }
    final search = toolSearch(_services.tools, locale);
    _searchOf = (locale, search);
    return search;
  }

  bool _applying = true;
  int _turn = 0;

  AppServices get _services => widget.services;
  FrameData get _data => widget.data;

  @override
  void initState() {
    super.initState();
    if (!_isAction(widget.location)) _root = widget.location.path;
    _tabs = TabsController(_services)..addListener(_changed);
    _services.favorites.addListener(_rebuild);
    _services.profile.addListener(_rebuild);
    _services.profile.ready;
    _data.addListener(_rebuild);
    _services.favorites.load();
    _start();
  }

  /// Führt diese Adresse zu einem Tool oder Sheet statt zu einer Seite?
  static bool _isAction(Uri location) =>
      location.path == AppLocations.tabs || parseToolLink(location) != null;

  /// Erst die Tabs laden: Die Startadresse kann einen davon meinen (NAV-008).
  Future<void> _start() async {
    await _tabs.load();
    if (!mounted) return;
    if (_isAction(widget.location)) {
      await _apply(widget.location);
    } else {
      _applying = false;
      _sync();
    }
  }

  @override
  void didUpdateWidget(TabHost old) {
    super.didUpdateWidget(old);
    if (widget.location == old.location) return;
    // Erst nach dem Bauen: `_apply` ändert Zustand, auf den andere hören.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _apply(widget.location);
    });
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_changed)
      ..dispose();
    _services.favorites.removeListener(_rebuild);
    _services.profile.removeListener(_rebuild);
    _data.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _changed() {
    _rebuild();
    _sync();
  }

  /// Die Adresse zum jetzigen Zustand.
  Uri get _location {
    final tab = _currentTab;
    if (tab == null) return Uri(path: _root);
    return _frameLocation(tab, tab.top);
  }

  Uri _frameLocation(TabSnapshot tab, TabFrame frame) => _tabs.index > 0
      ? toolLocation(frame.entry.id, tabId: tab.id)
      : frame.link ?? toolLocation(frame.entry.id);

  void _sync({bool replace = false}) {
    if (_applying || !mounted) return;
    final now = _location;
    if (now != widget.location) widget.onLocation(now, replace: replace);
  }

  Future<void> _apply(Uri location) async {
    if (location == _location) return;
    final turn = ++_turn;
    _applying = true;
    // Verlauf, Auswahlliste und Sheets gehören zur alten Adresse.
    Navigator.of(context)
        .popUntil((route) => route.settings is Page || route.isFirst);
    try {
      await _show(location);
    } finally {
      if (turn == _turn) {
        _applying = false;
        _sync(replace: true);
      }
    }
  }

  Future<void> _show(Uri location) async {
    if (location.path == AppLocations.tabs) {
      // Das Sheet liegt über der jetzigen Ansicht; danach gilt deren Adresse.
      _openTabs().ignore();
      return;
    }
    final target = parseToolLink(location);
    if (target == null) {
      setState(() => _root = location.path);
      _tabs.leaveTool();
      return;
    }
    // Zurück im Browser aus einem Tool, das ein anderes geöffnet hat (NAV-025).
    final tab = _currentTab;
    if (tab != null &&
        tab.depth > 1 &&
        _frameLocation(tab, tab.frames[tab.depth - 2]) == location) {
      _tabs.pop(tab.id);
      return;
    }
    final query = location.queryParameters;
    // Eine unbekannte Tab-ID wird ignoriert (NAV-008); `_tab` geht vor `_resume`.
    final tabId = query[tabParameter];
    if (_tabs.tabs.any((t) => t.id == tabId)) {
      _tabs.selectId(tabId!);
      return;
    }
    var values = target.values;
    if (tabId == null && query[resumeParameter] == '1') {
      await _data.ready;
      if (!mounted) return;
      values =
          _data.lastOf(target.toolId, member: target.member)?.values ?? values;
    }
    await _tabs.openById(target.toolId, initial: values, link: location);
  }

  void _open(ToolDefinition tool, {String? member}) {
    final values = {memberKey: ?member};
    _tabs.openById(
      tool.id,
      initial: values,
      link: member == null ? null : toolLocation(tool.id, values: values),
    );
  }

  /// Zeilenmenü und „Fortsetzen“ je Tool (UI-Spec `GcwListItem`, R6-1).
  ///
  /// „Fortsetzen“ nimmt zuerst einen **offenen Tab** dieses Tools (den gerade
  /// gezeigten, sonst den letzten), dann den **letzten Verlaufsstand**. Gibt
  /// es beides nicht, gibt es keine Pille.
  ToolTileInfo _infoOf(ToolDefinition tool, {String? member}) {
    final locale = AppScope.of(context).locale;
    final values = {memberKey: ?member};
    final id = stateIdOf(tool.id, values);
    final favorite = _services.favorites.contains(id);
    final actions = [
      ToolTileAction(
        id: 'new_tab',
        label: tr(locale, 'open_new_tab'),
        icon: Icons.add_box_outlined,
        onSelected: () => _openNewTab(tool, values),
      ),
      ToolTileAction(
        id: 'favorite',
        label: tr(locale, favorite ? 'favorite_remove' : 'favorite_add'),
        icon: favorite ? Icons.star : Icons.star_outline,
        onSelected: () => _services.favorites.toggle(id),
      ),
      ToolTileAction(
        id: 'info',
        label: tr(locale, 'tool_info.menu'),
        icon: Icons.info_outline,
        onSelected: () => showToolInfo(
          context,
          tool: tool,
          memberId: member,
          locale: locale,
          openUrl: _services.openUrl,
        ),
      ),
    ];
    final texts = _data.toolListTexts.forRow(
      _services.profile.profile,
      compact: const {
        AppLocations.start,
        AppLocations.search,
        AppLocations.notFound,
      }.contains(_root),
    );
    final openTabs = [
      for (final t in _tabs.tabs)
        if (t.entry.id == tool.id &&
            (member == null || t.values[memberKey] == member))
          t,
    ];
    if (openTabs.isNotEmpty) {
      final shown = _tabs.index > 0 ? _tabs.tabs[_tabs.index - 1] : null;
      final tab = openTabs.contains(shown) ? shown! : openTabs.last;
      return ToolTileInfo(
        resume: ToolResume(
          label: tr(locale, 'resume'),
          onResume: () => _tabs.selectId(tab.id),
        ),
        actions: actions,
        texts: texts,
      );
    }
    final last = _data.lastOf(tool.id, member: member);
    return ToolTileInfo(
      resume: last == null
          ? null
          : ToolResume(
              label: resumeLabel(locale, last.at, _services.now()),
              onResume: () => _tabs.openById(
                tool.id,
                initial: last.values,
                link: toolLocation(tool.id, values: values, resume: true),
              ),
            ),
      actions: actions,
      texts: texts,
    );
  }

  /// „In neuem Tab öffnen“: leerer Tab, wird gezeigt (ADR-0049 Nr. 2).
  Future<void> _openNewTab(
    ToolDefinition tool, [
    Map<String, Object?> values = const {},
  ]) async {
    try {
      _tabs.duplicate(await _services.loadTool(tool.id), values);
    } on UnknownToolException {
      // Tool entfernt: nichts zu öffnen.
    }
  }

  /// Ein Ziel antippen öffnet immer dessen Wurzel (APP-10). „Tabs“ und „Menü“
  /// öffnen nur ein Sheet über der aktuellen Ansicht.
  void _go(AppDestination destination) {
    switch (destination) {
      case AppDestination.tabs:
        _openTabs();
      case AppDestination.menu:
        _openMenu(AppScope.of(context).locale);
      case AppDestination.start:
        _goRoot(AppLocations.start);
      case AppDestination.tools:
        _goRoot(AppLocations.tools);
      case AppDestination.favorites:
        _goRoot(AppLocations.favorites);
    }
  }

  void _goRoot(String root) {
    _query = '';
    _root = root;
    _tabs.leaveTool(); // meldet die Änderung und damit die neue Adresse
  }

  Future<void> _openTabs() =>
      showTabsSheet(context, tabs: _tabs, onNew: _pickNewTab);

  /// „Neu“ im Tabs-Sheet: die vollständige Werkzeugliste im Auswahlmodus; die
  /// Wahl legt direkt einen Tab an und zeigt ihn, Abbrechen ändert nichts.
  Future<void> _pickNewTab() async {
    final locale = AppScope.of(context).locale;
    final picked = await Navigator.of(context).push<ToolDefinition>(
      MaterialPageRoute(
        builder: (page) => Scaffold(
          appBar: AppBar(title: Text(tr(locale, 'pick_tool'))),
          body: ToolListPage(
            key: const ValueKey('tabs.picker'),
            title: tr(locale, 'tools_all'),
            search: _search(locale),
            tools: _services.tools,
            lastUsed: _data.lastUsedByTool,
            usageCounts: _data.usageCountsByTool,
            onOpen: (tool) => Navigator.of(page).pop(tool),
          ),
        ),
      ),
    );
    if (picked != null && mounted) await _openNewTab(picked);
  }

  /// Das gezeigte Tab (Vorschau oder Tab), `null` auf einer Zielseite.
  TabSnapshot? get _currentTab =>
      _tabs.index > 0 ? _tabs.tabs[_tabs.index - 1] : _tabs.preview;

  /// Eine Ebene höher (APP-20): Gruppe → ihre Kategorie, Suche → Start, sonst
  /// → Tools.
  String get _parentRoot {
    if (_root == AppLocations.search) return AppLocations.start;
    final members = toolGroups(_services.tools)[_group];
    final category = members == null ? null : MainCategory.of(members.first);
    return category == null ? AppLocations.tools : '/category/${category.id}';
  }

  /// Rahmen-Zurück und Systemzurück: erst den Stapel abbauen (NAV-025), bei
  /// einer Ebene das Tool verlassen.
  void _back() {
    final tab = _currentTab;
    if (tab != null && _tabs.pop(tab.id)) return;
    if (tab == null) return _goRoot(_parentRoot);
    _tabs.leaveTool();
  }

  Future<void> _openHistory() async {
    final selected = await Navigator.of(context).push<HistoryEntry>(
      MaterialPageRoute(
        builder: (_) => HistoryPage(
          entries: _data.history,
          titleOf: (locale, id) => switch (_services.resolve(id)) {
            final target? => toolTitle(locale, target.tool, target.memberId),
            null => id,
          },
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await _tabs.openById(selected.toolId, initial: selected.values);
  }

  /// Das Menü (APP-14): Einstellungen, Verlauf, Sprache, Design.
  Future<void> _openMenu(String locale) async {
    final scope = AppScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      // Scrollbar: bei Textskala 3.0 und 360 dp passen die Zeilen nicht in die
      // Standardhöhe des Sheets (UI-016).
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // „Neu hier“: umschalten. „Erfahren“: Startseite anpassen; zurück
              // geht es über die Einstellungen (ui:APP-157/158).
              ListenableBuilder(
                listenable: _services.profile,
                builder: (_, _) => _services.profile.profile == Profile.expert
                    ? ListTile(
                        key: const ValueKey('menu.customize'),
                        leading: const Icon(Icons.tune),
                        title: Text(tr(locale, 'customize.title')),
                        subtitle: Text(tr(locale, 'customize.menu_hint')),
                        onTap: () {
                          Navigator.of(sheet).pop();
                          showCustomizeSheet(context, _services.profile);
                        },
                      )
                    : SwitchListTile(
                        key: const ValueKey('menu.expert'),
                        secondary: const Icon(Icons.speed),
                        title: Text(tr(locale, 'menu.expert')),
                        subtitle: Text(tr(locale, 'menu.expert_hint')),
                        value: false,
                        onChanged: (_) =>
                            _services.profile.setProfile(Profile.expert),
                      ),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(tr(locale, 'settings')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  scope.onOpenPage?.call(AppLocations.settings);
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(tr(locale, 'history')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _openHistory();
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(tr(locale, 'settings.language')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  showLanguageDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: Text(tr(locale, 'theme')),
                subtitle: Text(tr(locale, 'theme.${scope.themeMode.name}')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  // Ein Tipp wechselt weiter; gezielt wählen lässt es sich in
                  // den Einstellungen.
                  scope.onThemeChanged(switch (scope.themeMode) {
                    ThemeMode.system => ThemeMode.light,
                    ThemeMode.light => ThemeMode.dark,
                    ThemeMode.dark => ThemeMode.system,
                  });
                },
              ),
              ListTile(
                key: const ValueKey('menu.about'),
                leading: const Icon(Icons.info_outline),
                title: Text(tr(locale, 'about.title')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  scope.onOpenPage?.call(AppLocations.about);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Das Ziel, zu dem [_root] gehört; `null` auf `/404` (nichts hervorgehoben).
  AppDestination? get _destination => switch (_root) {
    AppLocations.start || AppLocations.search => AppDestination.start,
    AppLocations.favorites => AppDestination.favorites,
    AppLocations.notFound => null,
    _ => AppDestination.tools, // `/tools` und alle Listen darunter
  };

  String? get _group => _root.startsWith('/group/')
      ? groupKeyOf(_services.tools, Uri.parse(_root).pathSegments.last)
      : null;

  MainCategory? get _category => _root.startsWith('/category/')
      ? MainCategory.byId(Uri.parse(_root).pathSegments.last)
      : null;

  void _goAll([ToolSort? sort]) {
    _allSort = sort;
    _goRoot(AppLocations.allTools);
  }

  void _goCategory(MainCategory category) =>
      _goRoot('/category/${category.id}');

  /// „Alle Tools“, eine Kategorie oder eine Gruppe.
  Widget _listPage(String locale) {
    final category = _category, group = _group;
    final (:groups, :tools) = category == null
        ? (
            groups: const <String, List<ToolDefinition>>{},
            tools: _services.tools,
          )
        : directMembers(toolsByCategory(_services.tools)[category] ?? const []);
    return ToolListPage(
      key: ValueKey(_root), // Suchtext und Sortierung gelten nur je Seite
      title: tr(locale, category?.titleKey ?? group ?? 'tools_all'),
      tools: group == null ? tools : toolGroups(_services.tools)[group]!,
      groups: groups,
      search: _search(locale),
      groupDescriptionLines: _data.toolListTexts
          .forRow(_services.profile.profile)
          .descriptionLines,
      onGroup: (key) => _goRoot('/group/${key.split('.').last}'),
      onOpen: _open,
      lastUsed: _data.lastUsedByTool,
      usageCounts: _data.usageCountsByTool,
      infoOf: _infoOf,
      sort:
          (category == null && group == null ? _allSort : null) ??
          _data.toolSort,
      fixedOrder: group != null,
      // Symboltabellen erklären sich über ihre Bilder (ui:APP-107).
      detailPanel: category != MainCategory.symbolTables,
    );
  }

  /// Benutzte Tools, zuletzt benutzte zuerst.
  List<ToolTarget> get _recentTools {
    final used = _data.lastUsed;
    return targetsOf(_services.tools, used.keys)
      ..sort((a, b) => used[b.id]!.compareTo(used[a.id]!));
  }

  /// Die Seite unter dem Tool.
  Widget _rootPage(String locale) => switch (_root) {
    AppLocations.start => StartPage(
      tools: _services.tools,
      profile: _services.profile.profile,
      onOpen: _open,
      home: _services.profile.home,
      onAllTools: ({required recentFirst}) =>
          _goAll(recentFirst ? ToolSort.recent : null),
      onSearch: () => _goRoot(AppLocations.search),
      onTools: () => _go(AppDestination.tools),
      onCategory: _goCategory,
      onCustomize: () => showCustomizeSheet(context, _services.profile),
      onFavorites: () => _go(AppDestination.favorites),
      infoOf: _infoOf,
      lastUsed: _data.lastUsed,
      usageCounts: _data.usageCounts,
      sort: _data.toolSort,
      favoriteIds: _services.favorites.ids,
    ),
    AppLocations.search => SearchPage(
      search: _search(locale),
      initialQuery: _query,
      onQuery: (query) => _query = query,
      recentTools: _recentTools,
      recentSearches: _data.searches,
      onSubmitted: _data.addSearch,
      onOpen: _open,
      onClose: () => _goRoot(AppLocations.start),
      infoOf: _infoOf,
    ),
    AppLocations.tools => ToolsPage(
      tools: _services.tools,
      onAll: _goAll,
      sort: _data.toolSort,
      onCategory: _goCategory,
      onOpen: _open,
    ),
    AppLocations.favorites => FavoritesPage(
      tools: _services.tools,
      favoriteIds: _services.favorites.ids,
      sort: _data.toolSort,
      usageCounts: _data.usageCounts,
      lastUsed: _data.lastUsed,
      onOpen: _open,
      infoOf: _infoOf,
    ),
    AppLocations.notFound => NotFoundPage(
      search: _search(locale),
      onOpen: _open,
      onStart: () => _go(AppDestination.start),
      infoOf: _infoOf,
    ),
    _ => _listPage(locale),
  };

  ToolPage _toolPage(TabSnapshot tab, {required bool preview}) {
    // Den Frame **jetzt** festhalten: Eine Seite meldet beim Entsorgen noch
    // einmal ihren Stand. Läse der Rückruf `tab.top` erst dann, landete der
    // Stand des Eltern-Frames im neuen Kind-Frame (gefunden mit ADR-0052:
    // das Kind verlor seine Datei-Verweise).
    final frameId = tab.top.frameId;
    return ToolPage(
      key: ValueKey('${preview ? 'preview' : 'tab'}-${tab.id}-$frameId'),
      entry: tab.entry,
      services: _services,
      session: _tabs.sessionFor(tab.top),
      active: preview || _tabs.tabs.indexOf(tab) + 1 == _tabs.index,
      initialValues: tab.values,
      defaultCoordinateFormat: _data.coordinateFormat,
      defaultLengthUnit: _data.lengthUnit,
      defaultEllipsoid: _data.ellipsoid,
      onSaved: _data.addHistory,
      onDuplicate: (values) => _duplicate(tab, values, preview: preview),
      onResult: (display) => _tabs.setResultPreview(tab.id, display),
      files: tab.assets,
      memberTexts: _data.toolListTexts.forRow(_services.profile.profile),
      onOpenTool: (action) async {
        await _tabs.push(
          tab.id,
          action,
        ); // `false` = abgelehnt, nichts ändert sich
      },
      onSnapshot: (values) {
        final before = _favoriteId;
        _tabs.snapshotTab(tab.id, values, frameId: frameId);
        // Anderes Mitglied gewählt: Der Stern oben gilt ab jetzt diesem.
        if (_favoriteId != before) _rebuild();
      },
    );
  }

  /// "In neuen Tab kopieren": aus der Vorschau ans Ende, aus einem Tab direkt
  /// hinter das Original (APP-139).
  void _duplicate(
    TabSnapshot tab,
    Map<String, Object?> values, {
    required bool preview,
  }) {
    _tabs.duplicate(tab.entry, values, afterId: preview ? null : tab.id);
  }

  /// Wofür der Stern oben steht: das gezeigte Tool oder sein Mitglied
  /// (STATE-031).
  String? get _favoriteId => switch (_currentTab) {
    final tab? => stateIdOf(tab.entry.id, tab.values),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;
    // Fensterklassen nach UI-Spec: < 600 compact, < 1100 medium, sonst expanded.
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 600;
    final expanded = width >= 1100;
    final inTool = _tabs.showsTool;
    final favoriteId = _favoriteId;

    final pages = IndexedStack(
      index: _tabs.index,
      children: [
        if (_tabs.preview case final preview?)
          _toolPage(preview, preview: true)
        else
          _rootPage(locale),
        for (final tab in _tabs.tabs) _toolPage(tab, preview: false),
      ],
    );

    // Seiten unter „Tools“ haben einen Zurück-Pfeil dorthin (APP-20).
    final belowTools =
        !inTool &&
        (_group != null || _category != null || _root == AppLocations.allTools);
    final canPop = (_currentTab?.depth ?? 1) > 1;
    final menuBelow = compact && widget.menuInBar;
    // `PopScope`: Systemzurück im Tool poppt den Stapel oder verlässt das Tool,
    // statt die App zu beenden (NAV-025).
    return PopScope(
      canPop: !inTool && !belowTools && _root != AppLocations.search,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          // Im Tool auf compact: Zurück zum Ziel, von dem aus geöffnet wurde (APP-19).
          // Bei einem Stapel (ADR-0048) auf jeder Fenstergröße: eine Ebene zurück.
          leading: (compact && inTool) || canPop || belowTools
              ? BackButton(onPressed: _back)
              : null,
          title: Text(tr(locale, 'app.title')),
          actions: [
            if (favoriteId != null) ...[
              IconButton(
                key: const ValueKey('favorite'),
                tooltip: tr(
                  locale,
                  _services.favorites.contains(favoriteId)
                      ? 'favorite_remove'
                      : 'favorite_add',
                ),
                onPressed: () => _services.favorites.toggle(favoriteId),
                icon: Icon(
                  _services.favorites.contains(favoriteId)
                      ? Icons.star
                      : Icons.star_outline,
                ),
              ),
              IconButton(
                tooltip: tr(locale, 'close'),
                onPressed: _tabs.closeCurrent,
                icon: const Icon(Icons.close),
              ),
            ],
            IconButton(
              tooltip: tr(locale, 'history'),
              onPressed: _openHistory,
              icon: const Icon(Icons.history),
            ),
            // Menü oben: im Rückfall immer, sonst nur im Tool (dort fehlt die Leiste).
            if (compact && (!menuBelow || inTool))
              IconButton(
                tooltip: tr(locale, 'menu'),
                onPressed: () => _openMenu(locale),
                icon: const Icon(Icons.more_vert),
              ),
          ],
        ),
        body: compact
            ? pages
            : Row(
                children: [
                  _Sidebar(
                    locale: locale,
                    destination: inTool ? null : _destination,
                    tabs: _tabs,
                    onDestination: _go,
                    onMenu: () => _openMenu(locale),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                  // „Offene Tools“ rechts nur auf expanded und auf der Startseite.
                  if (expanded && !inTool && _root == AppLocations.start)
                    SizedBox(
                      width: 320,
                      child: _OpenTools(locale: locale, tabs: _tabs),
                    ),
                ],
              ),
        bottomNavigationBar: compact && !inTool
            ? NavigationBar(
                // Die Leiste braucht eine Auswahl; auf `/404` gilt Start.
                selectedIndex: (_destination ?? AppDestination.start).index,
                onDestinationSelected: (i) => _go(AppDestination.values[i]),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: tr(locale, 'start'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.apps_outlined),
                    selectedIcon: const Icon(Icons.apps),
                    label: tr(locale, 'tools'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.star_outline),
                    selectedIcon: const Icon(Icons.star),
                    label: tr(locale, 'favorites'),
                  ),
                  // APP-7: Zählerkasten statt Symbol.
                  NavigationDestination(
                    icon: _TabCounter(count: _tabs.count),
                    label: tr(locale, 'tabs'),
                  ),
                  if (menuBelow)
                    NavigationDestination(
                      key: const ValueKey('nav.menu.bar'),
                      icon: const Icon(Icons.menu),
                      label: tr(locale, 'menu'),
                    ),
                ],
              )
            : null,
      ),
    );
  }
}

/// Seitenleiste für medium/expanded (APP-11–18).
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.locale,
    required this.destination,
    required this.tabs,
    required this.onDestination,
    required this.onMenu,
  });

  final String locale;

  /// Hervorgehobenes Ziel; `null` im Tool (APP-16).
  final AppDestination? destination;
  final TabsController tabs;
  final void Function(AppDestination) onDestination;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(
      AppDestination d,
      IconData icon,
      String key, {
      Widget? trailing,
    }) => ListTile(
      key: ValueKey('nav.${d.name}'),
      selected: destination == d,
      leading: Icon(icon),
      title: Text(
        tr(locale, key),
        style: destination == d
            ? const TextStyle(fontWeight: FontWeight.w700)
            : null,
      ),
      trailing: trailing,
      onTap: () => onDestination(d),
    );
    return SizedBox(
      width: 248,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    radius: 19,
                    child: Icon(Icons.explore),
                  ),
                  title: Text(
                    'GC Wizard',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                item(AppDestination.start, Icons.home_outlined, 'start'),
                item(AppDestination.tools, Icons.apps_outlined, 'tools'),
                item(AppDestination.favorites, Icons.star_outline, 'favorites'),
                item(
                  AppDestination.tabs,
                  Icons.tab_outlined,
                  'tabs',
                  trailing: Text('${tabs.count}'),
                ),
                if (tabs.count > 0) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      GcwMetrics.space16,
                      GcwMetrics.space16,
                      GcwMetrics.space16,
                      GcwMetrics.space4,
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(
                        tr(locale, 'open_tools').toUpperCase(),
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
                  for (var i = 0; i < tabs.tabs.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(
                        left: GcwMetrics.space32,
                        right: GcwMetrics.space16,
                      ),
                      selected: tabs.index == i + 1,
                      title: Text(
                        tr(locale, tabs.tabs[i].entry.definition.titleKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => tabs.selectId(tabs.tabs[i].id),
                    ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          // APP-14: „Menü“ am unteren Rand verankert.
          ListTile(
            key: const ValueKey('nav.menu'),
            leading: const Icon(Icons.menu),
            title: Text(tr(locale, 'menu')),
            onTap: onMenu,
          ),
        ],
      ),
    );
  }
}

/// „Offene Tools“ rechts auf der Startseite (expanded).
class _OpenTools extends StatelessWidget {
  const _OpenTools({required this.locale, required this.tabs});

  final String locale;
  final TabsController tabs;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(GcwMetrics.space12),
    child: Card(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              tr(locale, 'open_tools'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (tabs.count == 0)
            ListTile(dense: true, title: Text(tr(locale, 'no_open_tools')))
          else
            for (var i = 0; i < tabs.tabs.length; i++)
              ListTile(
                dense: true,
                leading: const Icon(Icons.build_outlined),
                title: Text(tr(locale, tabs.tabs[i].entry.definition.titleKey)),
                onTap: () => tabs.selectId(tabs.tabs[i].id),
              ),
        ],
      ),
    ),
  );
}

/// Zählerkasten für das Ziel „Tabs“ (APP-7): 26 dp, 2-dp-Rahmen, Zahl fett.
class _TabCounter extends StatelessWidget {
  const _TabCounter({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('nav.tabs.counter'),
    width: 26,
    height: 26,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(
        width: 2,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}
