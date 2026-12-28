# GC Wizard 4.0: Neubau

Die neue App entsteht hier neben der alten in `../lib`. Fundament ist der Prototyp aus
[S-Man42/GCW4.0](https://github.com/S-Man42/GCW4.0) (Stand `e5c6227`). Dort liegen auch die verbindlichen
Vorgaben: [Spezifikation](https://github.com/S-Man42/GCW4.0/tree/main/spec),
[Architekturentscheidungen](https://github.com/S-Man42/GCW4.0/tree/main/adr) und das
[Handbuch](https://s-man42.de/gcwizard/refactoring/).

| Paket | Inhalt |
|---|---|
| `gcw_core` | Logik, Modelle, Texte und Tools, ohne Flutter |
| `gcw_app` | Flutter-App |
| `gcw_server` | REST-Server, reines Dart |

Die drei Pakete bilden einen Workspace mit gemeinsamer `pubspec.lock`. Mit der alten App teilen sie nichts.
In Befehlen aus dem Handbuch steht `packages/gcw_core`; hier lautet der Pfad `gcw_core`, gestartet im Ordner `packages`.

## Einrichten

Nötig ist Flutter 3.50.0. Nach jedem frischen Checkout einmal, im Ordner `packages`:

```sh
sh tool/setup.sh        # Windows: ./tool/setup.ps1
```

Das Skript lädt die Pakete und erzeugt die Tool-Registrierung (`gcw_core/lib/*.g.dart`), die nicht eingecheckt ist.
Ohne diesen Schritt meldet die Analyse fehlende Dateien.

## Starten

```sh
cd gcw_app && flutter run -d chrome              # Web
cd gcw_app && flutter run --flavor nightly       # Android
dart run gcw_server/bin/server.dart              # REST-Server auf Port 8080
```

In Android Studio den Ordner `packages/gcw_app` öffnen. Der Flavor `normal` hat dieselbe App-ID wie die veröffentlichte
App (`de.sman42.gc_wizard`); auf dem eigenen Handy deshalb `nightly` nehmen.

## Prüfen

Dieselben Schritte laufen auf GitHub (`.github/workflows/packages.yml`):

```sh
sh tool/check.sh
```

## Was aus dem Prototyp noch fehlt

Dateiauswahl, Speichern und Teilen, gezeichneter QR-Code, Symboltabellen mit Bildern, eigene Routen je Liste
(`go_router`), Aliase für alte Link-IDs, Willkommensseite und Profile, Suchindex, iOS. Die 13 Tools sind Beispiele aus dem Prototyp und noch
nicht gegen die alte App abgenommen.
