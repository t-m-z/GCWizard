/// Der Router: verbindet Adressen und Seiten (NAV-001, NAV-002, ADR-0005).
///
/// Nur dieser Ordner kennt `go_router`. Der Rahmen (`TabHost`) bekommt die
/// Adresse als Wert und meldet eine neue zurück.
///
/// Warum teilen sich alle Rahmen-Adressen eine Seite? Der Rahmen hält die Tabs
/// mit ihren Eingaben und Läufen am Leben (`IndexedStack`). Ein eigener Rahmen
/// je Adresse würde sie bei jedem Wechsel verwerfen. Gleicher `key` heißt für
/// Flutter: dieselbe Seite, nur mit neuer Adresse.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../src/about_page.dart';
import '../src/clipboard_page.dart';
import '../src/frame_data.dart';
import '../src/services.dart';
import '../src/settings_page.dart';
import '../src/start_settings.dart';
import '../src/welcome_page.dart';
import '../tab_host.dart';
import 'locations.dart';

final class AppRouter {
  AppRouter({
    required AppServices services,
    required FrameData data,
    required GlobalKey<NavigatorState> navigatorKey,
    required bool menuInBar,
    String? startLocation,
  }) {
    // Einstellungen liegen über dem Rahmen; ihre Adresse soll trotzdem in der
    // Browserzeile stehen und mit „Zurück“ verschwinden.
    GoRouter.optionURLReflectsImperativeAPIs = true;

    Page<void> frame(BuildContext context, GoRouterState state) => MaterialPage(
      key: const ValueKey('frame'),
      child: TabHost(
        services: services,
        data: data,
        menuInBar: menuInBar,
        location: state.matchedLocation == state.uri.path
            ? state.uri
            : Uri(path: state.matchedLocation),
        onLocation: (location, {required replace}) {
          void go() => _router.go('$location');
          replace ? Router.neglect(context, go) : go();
        },
      ),
    );

    var starting = true;
    _router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: startLocation,
      overridePlatformDefaultLocation: startLocation != null,
      redirect: (_, state) async {
        final first = starting;
        starting = false;
        final target = redirectOf(services.tools, state.uri);
        if (target != null || '${state.uri}' != AppLocations.start) {
          return target;
        }
        // Erststart (ui:APP-23): nur `/` ohne Parameter. Links auf Tools gehen
        // direkt zum Tool (ui:APP-24).
        await services.profile.ready;
        if (services.profile.needsWelcome) return AppLocations.welcome;
        // „Beim Start“ (STATE-036): nur einmal, später führt `/` zur Startseite.
        if (!first) return null;
        final start = await StartSettings.load(services.storage);
        return start.location(services.storage);
      },
      onException: (_, _, router) => router.go(AppLocations.notFound),
      routes: [
        GoRoute(
          path: AppLocations.start,
          pageBuilder: frame,
          routes: [
            GoRoute(
              path: 'settings',
              builder: (_, _) => SettingsPage(data: data, services: services),
            ),
            GoRoute(
              path: 'clipboard',
              builder: (_, _) =>
                  ClipboardPage(clipboard: services.clipboard, data: data),
            ),
            GoRoute(
              path: 'about',
              builder: (_, _) => AboutPage(openUrl: services.openUrl),
            ),
          ],
        ),
        GoRoute(
          path: AppLocations.welcome,
          builder: (context, _) => WelcomePage(
            profile: services.profile,
            // Kein Eintrag im Browserverlauf: Zurück führt nicht wieder hierher.
            onDone: () =>
                Router.neglect(context, () => _router.go(AppLocations.start)),
          ),
        ),
        for (final path in [
          AppLocations.search,
          AppLocations.tools,
          AppLocations.allTools,
          AppLocations.favorites,
          AppLocations.tabs,
          AppLocations.notFound,
          '/category/:id',
          '/group/:id',
          '/tool/:id',
          '/tool/:id/:member',
        ])
          GoRoute(path: path, pageBuilder: frame),
      ],
    );
  }

  late final GoRouter _router;

  RouterConfig<Object> get config => _router;

  /// Legt eine Seite über die aktuelle; Zurück führt wieder her.
  void push(String location) => _router.push(location);

  void dispose() => _router.dispose();
}
