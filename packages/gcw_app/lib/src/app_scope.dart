/// Gemeinsamer Zugriff auf Sprache, Theme und Schriftgröße.
///
/// Warum ein `InheritedWidget`? Flutter reicht Daten normalerweise von oben
/// nach unten weiter. `InheritedWidget` ist der **eingebaute** Weg dafür:
/// Jedes Kind kann mit `AppScope.of(context)` lesen, ohne dass Parameter durch
/// alle Ebenen gereicht werden. Änderungen wirken sofort – ohne Neustart
/// (UIX-THM-011).
///
/// Sprachliche Hinweise:
/// - `InheritedWidget` ist unveränderlich; Änderungen kommen von oben (neuer
///   Wert + `updateShouldNotify`). Deshalb liegt der Zustand im `GcWizardApp`.
/// - `dependOnInheritedWidgetOfExactType` meldet das Kind als „abhängig“ an;
///   bei Änderungen wird es neu gebaut.
library;

import 'package:material_ui/material_ui.dart';

import 'services.dart';
import 'sounds.dart';

/// Drei Schriftstufen wie in der UI-Spec (THM-33); kein Schieberegler.
enum FontSizeLevel {
  small(0.875),
  medium(1.0),
  large(1.25);

  const FontSizeLevel(this.factor);
  final double factor;
}

/// Eine Änderung an allen Daten, zum Beispiel das Laden einer Sicherung.
final class DataChange {
  const DataChange({
    required this.run,
    required this.failed,
    this.location = '/settings',
  });

  /// Bekommt frische Dienste und liefert die Meldung in der Sprache, die
  /// danach gilt.
  final Future<String Function(String locale)> Function(AppServices services)
  run;

  /// Textschlüssel der Meldung, falls [run] scheitert.
  final String failed;

  /// Seite, mit der die App danach beginnt.
  final String location;
}

/// Sprache, Theme und Schriftstufe für die ganze App.
final class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.locale,
    required this.themeMode,
    required this.fontLevel,
    this.localeChoice,
    required this.onLocaleChanged,
    required this.onThemeChanged,
    required this.onFontLevelChanged,
    this.onOpenPage,
    this.onReplaceData,
    this.sounds,
    required super.child,
  });

  /// Angezeigte Sprache.
  final String locale;

  /// Gewählte Sprache; `null` = wie im System.
  final String? localeChoice;
  final ThemeMode themeMode;

  /// Schriftstufe; multipliziert mit der Systemskala (UIX-THM-012).
  final FontSizeLevel fontLevel;

  /// `null` = wie im System.
  final void Function(String? locale) onLocaleChanged;
  final ValueChanged<ThemeMode> onThemeChanged;
  final void Function(FontSizeLevel value) onFontLevelChanged;

  /// Öffnet eine App-Seite (`AppLocations`) über der aktuellen; Zurück führt
  /// wieder her. `null` = ohne Router (einzelne Seiten im Test).
  final void Function(String location)? onOpenPage;

  /// Ändert die gespeicherten Daten im Ganzen und baut die App danach neu auf.
  final void Function(DataChange change)? onReplaceData;

  /// Spielt Töne ab; `null` = hier gibt es keine.
  final Sounds? sounds;

  /// Wie [of], aber `null` statt Fehler – für das Fehler-Widget, das auch
  /// außerhalb des Scopes gezeichnet werden kann.
  static AppScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>();

  /// Kurzschreibweise: `AppScope.of(context)` statt `context.dependOn...`.
  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope fehlt im Widget-Baum');
    return scope!;
  }

  /// Nur neu bauen, wenn sich wirklich etwas Sichtbares ändert.
  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      locale != oldWidget.locale ||
      localeChoice != oldWidget.localeChoice ||
      themeMode != oldWidget.themeMode ||
      fontLevel != oldWidget.fontLevel ||
      sounds != oldWidget.sounds;
}
