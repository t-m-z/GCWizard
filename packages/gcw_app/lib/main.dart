/// Einstiegspunkt der App.
///
/// Hier passieren genau drei Dinge:
/// 1. **Globaler Fehlerfang** (Q1, ERR-008/009): kein roter oder grauer
///    Bildschirm, sondern ein ruhiger Hinweis und höchstens ein Dialog.
/// 2. **Composition Root**: `AppServices.standard()` baut alle Dienste.
/// 3. **App-weiter Zustand**: Sprache, Theme, Schriftstufe im obersten Widget.
///
/// Flutter-Begriffe für Einsteiger:
/// - `runApp(widget)` startet den Widget-Baum.
/// - `WidgetsFlutterBinding.ensureInitialized()` ist nötig, bevor man vor
///   `runApp` Flutter-Dienste nutzt (hier: Fehler-Hooks setzen).
/// - `FlutterError.onError` fängt Fehler beim Bauen/Zeichnen von Widgets,
///   `PlatformDispatcher.instance.onError` alle übrigen (z. B. in `Future`s).
/// - `ErrorWidget.builder` bestimmt, was **an der Stelle** eines kaputten
///   Widgets erscheint (sonst der rote Fehlerbildschirm im Debug-Modus).
/// - `GlobalKey<NavigatorState>` erlaubt einen Dialog ohne eigenen `context`.
library;

import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:gcw_core/gcw_core.dart'
    show ErrorReport, NoopReportSink, ReportSink, languages;
import 'package:material_ui/material_ui.dart';

import 'src/tokens.dart';

import 'app/locations.dart';
import 'app/router.dart';
import 'platform/url_strategy.dart';
import 'src/about_page.dart';
import 'src/app_scope.dart';
import 'src/frame_data.dart';
import 'src/l10n.dart';
import 'src/legacy_import.dart';
import 'src/services.dart';
import 'src/shot_scenes.dart';
import 'src/theme.dart';
import 'tab_host.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Für Snackbars ohne eigenen `context` (globaler Fehlerhinweis).
final messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  // Zuerst merken: Der Router schreibt im Web die Adresse um, der Teil hinter
  // `#` (alte Links, NAV-004) wäre dann weg.
  final startLocation = startLocationOf(Uri.base);
  WidgetsFlutterBinding.ensureInitialized();
  // Web: Ohne diesen Aufruf zeigt der Browser bei Rechtsklick sein eigenes
  // Kontextmenü, und Flutters `contextMenuBuilder` (UI-027, „Zwischenablage…“)
  // kommt nie zum Zug. Auf Android/iOS ist der Aufruf nicht nötig.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  configureUrlStrategy();
  installErrorHandlers();
  registerFontLicenses();
  final services = AppServices.standard();
  await _takeOverOldData(services);
  runApp(GcWizardApp(services: services, startLocation: startLocation));
  scheduleShotScene(); // Doku-Hilfe, nur mit --dart-define=SHOT_SCENES=true
}

/// Holt vor dem ersten Lesen, was die alte App gespeichert hat. Ein Fehler darf
/// den Start nicht verhindern; der nächste Start versucht es wieder.
Future<void> _takeOverOldData(AppServices services) async {
  try {
    await importLegacyPrefs(services);
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'gcw_app storage',
        context: ErrorDescription('bei der Übernahme alter Daten'),
      ),
    );
  }
}

/// Setzt die globalen Fehler-Hooks. Eigene Funktion, damit Tests sie nutzen.
/// [reports] ist der Adapter für „Bericht senden“; der Prototyp sendet nichts.
void installErrorHandlers({ReportSink reports = const NoopReportSink()}) {
  // An der Stelle eines kaputten Widgets: ruhiger, übersetzter Hinweis.
  ErrorWidget.builder = errorPlaceholder;
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // Konsole/Log wie gewohnt
    showErrorDialog(reports: reports);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    showErrorDialog(reports: reports);
    return true; // „behandelt“ – die App läuft weiter
  };
}

/// Ersatz für ein kaputtes Widget: ruhiger, übersetzter Hinweis (kein Rot/Grau).
Widget errorPlaceholder(FlutterErrorDetails details) => Builder(
  builder: (context) {
    final locale = AppScope.maybeOf(context)?.locale ?? 'en';
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space24),
          child: Text(tr(locale, 'error_widget'), textAlign: TextAlign.center),
        ),
      ),
    );
  },
);

/// Zeitpunkt des letzten Hinweises: höchstens einer je 10 s (ui:ERR-38).
/// Ein Fehler in `build` feuert oft in jedem Frame erneut; ohne diese Sperre
/// stapeln sich Hinweise.
DateTime? _lastNotice;

/// Ist gerade der Detail-Dialog offen? Dann keinen zweiten öffnen (ERR-020).
bool _dialogOpen = false;

/// Globaler, keinem Feld zuordenbarer Fehler (ui:ERR-38, ERR-020).
///
/// Sichtbar ist zuerst nur eine **Snackbar** „Unerwarteter Fehler“ mit
/// „Details“. Erst „Details“ öffnet den Dialog mit dem optionalen
/// Fehlerbericht (Opt-in, ERR-010). So unterbricht ein Fehler nie die Arbeit.
/// [reports] empfängt den Bericht, falls die Nutzerin ihn sendet (ERR-016).
void showErrorDialog({
  String code = 'error_internal',
  DateTime? now,
  ReportSink reports = const NoopReportSink(),
}) {
  final at = now ?? DateTime.now();
  final last = _lastNotice;
  if (last != null && at.difference(last) < const Duration(seconds: 10)) {
    return;
  }
  _lastNotice = at;
  // Erst nach dem Frame: Ein Build-Fehler darf den Baum nicht weiter stören.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final messenger = messengerKey.currentState;
    final context = navigatorKey.currentContext;
    if (messenger == null || context == null) return;
    final locale = AppScope.of(context).locale;
    messenger.showSnackBar(
      SnackBar(
        key: const ValueKey('error.notice'),
        content: Text(tr(locale, 'error_unexpected')),
        action: SnackBarAction(
          label: tr(locale, 'details'),
          onPressed: () => _showDetails(code, reports),
        ),
      ),
    );
  });
  // Ein Fehler aus einem `Future` passiert oft zwischen zwei Frames. Ohne
  // ausdrücklich angeforderten Frame liefe der Rückruf erst beim nächsten
  // Tippen – der Hinweis käme scheinbar „zufällig“ später (im Test gefunden).
  WidgetsBinding.instance.scheduleFrame();
}

/// Detail-Dialog mit optionalem Bericht (Opt-in: ohne Tippen wird nichts gesendet).
Future<void> _showDetails(String code, ReportSink reports) async {
  final context = navigatorKey.currentContext;
  if (context == null || _dialogOpen) return;
  _dialogOpen = true;
  await showDialog<void>(
    context: context,
    builder: (dialog) {
      final locale = AppScope.of(dialog).locale;
      return AlertDialog(
        key: const ValueKey('error.dialog'),
        icon: const Icon(Icons.error_outline),
        title: Text(tr(locale, 'error')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(locale, code)),
            const SizedBox(height: GcwMetrics.space12),
            Text(
              tr(locale, 'error_report_hint'),
              style: Theme.of(dialog).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          // Opt-in (ERR-010): Gesendet wird nur nach diesem Tipp, und nur der
          // Code. Wohin, entscheidet der Adapter hinter `ReportSink`.
          TextButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              reports.send(ErrorReport(code));
            },
            child: Text(tr(locale, 'error_report')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(tr(locale, 'close')),
          ),
        ],
      );
    },
  );
  _dialogOpen = false;
}

/// Nur für Tests: Sperre zurücksetzen, damit jeder Test frisch beginnt.
void resetErrorNoticeForTest() {
  _lastNotice = null;
  _dialogOpen = false;
}

class GcWizardApp extends StatefulWidget {
  const GcWizardApp({
    super.key,
    required this.services,
    this.startLocation,
    this.menuInBar = menuInNavigationBar,
  });

  /// Im Test injizierbar (feste Uhr, IDs, Speicher im RAM).
  final AppServices services;

  /// Startadresse aus einem alten Hash-Link; `null` = Adresse der Plattform.
  final String? startLocation;

  /// Menü als fünftes Ziel unten (Standard) oder oben (Rückfall).
  final bool menuInBar;

  @override
  State<GcWizardApp> createState() => _GcWizardAppState();
}

class _GcWizardAppState extends State<GcWizardApp> {
  late AppServices _services = widget.services;
  late FrameData _data;
  late AppRouter _router;

  /// Während eine [DataChange] läuft, zeigt die App nichts.
  bool _replacing = false;

  /// Startsprache Englisch (UI-Tests laufen auf Englisch, TEST-020).
  String _locale = 'en';

  /// Gespeicherte Wahl; `null` = wie im System.
  String? _localeChoice;

  /// Systemvorgabe beim Start; der Nutzer kann umschalten (THM-6).
  ThemeMode _themeMode = ThemeMode.system;

  /// Drei Schriftstufen (THM-33); multipliziert mit der Systemskala.
  FontSizeLevel _fontLevel = FontSizeLevel.medium;

  @override
  void initState() {
    super.initState();
    _build(widget.startLocation);
    _restore();
  }

  void _build(String? startLocation) {
    _data = FrameData(_services);
    _router = AppRouter(
      services: _services,
      data: _data,
      navigatorKey: navigatorKey,
      menuInBar: widget.menuInBar,
      startLocation: startLocation,
    );
  }

  /// Erst verschwinden alle Seiten und speichern ihren Stand, dann ändern sich
  /// die Daten, dann entsteht die App neu (ui:ST-224).
  Future<void> _replaceData(DataChange change) async {
    if (_replacing) return;
    final welcomed = !_services.profile.needsWelcome;
    setState(() => _replacing = true);
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _router.dispose();
    _data.dispose();
    _services = _services.renew();
    String Function(String locale) message;
    try {
      message = await change.run(_services);
      if (change.location != AppLocations.start && welcomed) {
        await _services.profile.dismissWelcome(forever: false);
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'gcw_app storage',
          context: ErrorDescription('beim Ändern aller Daten'),
        ),
      );
      message = (locale) => tr(locale, change.failed);
    }
    if (!mounted) return;
    _build(change.location);
    await _restore();
    if (!mounted) return;
    setState(() => _replacing = false);
    // Der Router braucht einige Frames bis zur ersten Seite; vorher hat die
    // Meldung keinen Platz.
    for (var i = 0; i < 60 && navigatorKey.currentContext == null; i++) {
      await WidgetsBinding.instance.endOfFrame;
    }
    if (navigatorKey.currentContext == null) return;
    messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message(_locale))),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _data.dispose();
    super.dispose();
  }

  /// Liest gespeicherte Einstellungen. `mounted` nach jedem `await` prüfen:
  /// Die App könnte inzwischen beendet sein.
  Future<void> _restore() async {
    final storage = _services.storage;
    final locale = await storage.readString('v1/settings/locale');
    final theme = await storage.readString('v1/settings/theme');
    final font = await storage.readString('v1/settings/font.level');
    final choice = languages.containsKey(locale) ? locale : null;
    final shown = choice ?? _systemLocale();
    await ensureLocale(shown);
    if (!mounted) return;
    setState(() {
      _localeChoice = choice;
      _locale = shown;
      _themeMode = ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system;
      _fontLevel =
          FontSizeLevel.values.asNameMap()[font] ?? FontSizeLevel.medium;
    });
  }

  /// Erste Sprache des Systems, die es hier gibt, sonst Englisch.
  String _systemLocale() => WidgetsBinding.instance.platformDispatcher.locales
      .map((locale) => locale.languageCode)
      .firstWhere(languages.containsKey, orElse: () => 'en');

  Future<void> _setLocale(String? choice) async {
    final shown = choice ?? _systemLocale();
    // Erst laden (Web: eigener Chunk), dann umschalten – kein Flackern.
    await ensureLocale(shown);
    if (!mounted) return;
    setState(() {
      _localeChoice = choice;
      _locale = shown;
    });
    const key = 'v1/settings/locale';
    await (choice == null
        ? _services.storage.remove(key)
        : _services.storage.writeString(key, choice));
  }

  void _setTheme(ThemeMode value) {
    setState(() => _themeMode = value);
    _services.storage.writeString('v1/settings/theme', value.name);
  }

  void _setFontLevel(FontSizeLevel value) {
    setState(() => _fontLevel = value);
    _services.storage.writeString('v1/settings/font.level', value.name);
  }

  @override
  Widget build(BuildContext context) {
    if (_replacing) return const SizedBox.expand();
    return AppScope(
      locale: _locale,
      localeChoice: _localeChoice,
      themeMode: _themeMode,
      fontLevel: _fontLevel,
      onLocaleChanged: _setLocale,
      onFontLevelChanged: _setFontLevel,
      onOpenPage: _router.push,
      onReplaceData: _replaceData,
      onThemeToggled: () => _setTheme(switch (_themeMode) {
        // Hell → Dunkel → System → Hell … (einfacher Kreislauf für den Prototyp).
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      }),
      child: MaterialApp.router(
        title: 'GC Wizard',
        debugShowCheckedModeBanner: false,
        // Palette und Rollen kommen aus der UI-Spec (THM-1/THM-2).
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: _themeMode,
        builder: (context, child) {
          // Systemskala × Stufe, begrenzt auf 0,8–3,0 (THM-34).
          final system = MediaQuery.textScalerOf(context).scale(1.0);
          final scale = (system * _fontLevel.factor).clamp(0.8, 3.0);
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          );
        },
        scaffoldMessengerKey: messengerKey,
        routerConfig: _router.config,
      ),
    );
  }
}
