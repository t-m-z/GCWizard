# Prototyp – How-to (Windows)

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Stand: 2026-12-01 · Getestet mit Flutter 3.50.0 / Dart 3.14.0 auf Windows 11 (PowerShell).

Diese Anleitung zeigt, wie Du das Prototyp startest, den Server ausprobierst und die Tests
ausführst. Alle Befehle laufen **im Ordner** `refactoring/arc/prototype`.

## 1. Was schon läuft

| Teil | Status | Befehl |
|---|---|---|
| Workspace (3 Pakete) | ✅ | `flutter pub get` |
| Kern + 11 Tools | ✅ | `dart test packages/gcw_core` |
| Generator | ✅ | `dart run tool/gen.dart` (erzeugen) (in `packages/gcw_core`) |
| Server + Job-Endpunkt | ✅ | `dart test packages/gcw_server` (20 Tests) |
| Flutter-App | ✅ | `flutter run -d chrome` (Widget-/Controller-Tests: `flutter test packages/gcw_app`) |
| Web-Build | ✅ | `flutter build web` (in `packages/gcw_app`) |
| Android-Flavors | ✅ | `flutter build apk --debug --flavor gold` (in `packages/gcw_app`) |
| Pipeline | ⚠️ | `.woodpecker.yml` vorhanden; Stages lokal nachgestellt, auf Codeberg **nicht** ausgeführt |

## 2. Einmalig einrichten

```powershell
cd refactoring\arc\prototype
flutter pub get
```

`flutter pub get` löst alle drei Pakete gemeinsam auf (Dart-Workspace). Es entsteht `pubspec.lock`;
die Datei bleibt lokal (siehe `.gitignore`).

## 3. Tests ausführen

```powershell
# Kern: Logik, Result/Job-Vertrag, ROT-13
dart test packages/gcw_core

# Server: HTTP, Fehlerpfad, Job-Abbruch
dart test packages/gcw_server

# Später, wenn die App steht:
flutter test packages/gcw_app
```

Ein einzelner Test:

```powershell
dart test packages/gcw_core/test/rot13_test.dart
```

## 4. Generator prüfen oder laufen lassen

```powershell
cd packages\gcw_core

dart run tool/gen.dart          # erzeugt die Registry (nicht eingecheckt)
dart run tool/gen.dart           # schreibt die Datei neu
```

Der Generator scannt `lib/tools/**/run.dart`, sammelt alle `createEntry()` und schreibt
`lib/tool_entries.g.dart`. Neue Tools werden also **ohne** Änderung einer zentralen Datei sichtbar
(T1). Der Generatorlauf ist Teil des Builds (ADR-0040).

## 5. Server starten

```powershell
cd refactoring\arc\prototype
dart run packages/gcw_server/bin/server.dart
```

Ausgabe: `GCW Prototyp-Server läuft auf http://127.0.0.1:8080`. Beenden mit **Strg+C**.

Anderer Port:

```powershell
$env:PORT = 9090
dart run packages/gcw_server/bin/server.dart
```

### Server ausprobieren (zweites PowerShell-Fenster)

```powershell
# Gesundheit
Invoke-RestMethod http://127.0.0.1:8080/health

# Tool-Liste
Invoke-RestMethod http://127.0.0.1:8080/tools

# Kurzes Tool: ROT-13
Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"input":"Hello"}' http://127.0.0.1:8080/tools/rotation_rot13

# Fehlerpfad: Division durch 0 (HTTP 422)
Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"numerator":1,"denominator":0}' http://127.0.0.1:8080/tools/divide
```

### Job starten, beobachten, abbrechen

```powershell
# 1. Job starten (202 + id)
$job = Invoke-RestMethod -Method Post -ContentType 'application/json' `
  -Body '{"limit":5000000}' http://127.0.0.1:8080/tools/slow_counter/jobs
$job

# 2. Status abfragen (done/total)
Invoke-RestMethod "http://127.0.0.1:8080/jobs/$($job.id)"

# 3. Abbrechen (nur solange der Job läuft)
Invoke-RestMethod -Method Delete "http://127.0.0.1:8080/jobs/$($job.id)"

# 4. Nochmal löschen → HTTP 409 (Zustand bleibt)
Invoke-RestMethod -Method Delete "http://127.0.0.1:8080/jobs/$($job.id)"
```

Hinweis: `Invoke-RestMethod` zeigt bei HTTP-Fehlern eine Ausnahme. Für den Statuscode:

```powershell
try { Invoke-RestMethod ... } catch { $_.Exception.Response.StatusCode.value__ }
```

## 6. Server als eigenständige Datei bauen

```powershell
dart compile exe packages/gcw_server/bin/server.dart -o build/server.exe
.\build\server.exe
```

Das belegt P2: Der Server braucht kein Flutter. `build/` ist in `.gitignore`.

## 7. App starten

```powershell
cd refactoring\arc\prototype\packages\gcw_app
flutter run -d chrome     # Web
```

Alternativ als Dateien bauen:

```powershell
cd refactoring\arc\prototype\packages\gcw_app
flutter build web
# Ergebnis liegt in build\web
```

Die App zeigt Toolliste, Suche, Formular, Ergebnis, Job-Anzeige, Tabs, Sprach- und Theme-Wechsel.
Das `web/`-Verzeichnis ist bereits angelegt.

## 8. Mit Android Studio starten (Web oder Emulator)

### Einmalig einrichten

1. **Plugins:** Android Studio → *Settings → Plugins* → **Flutter** und **Dart** installieren
   (Dart kommt meist mit).
2. **SDK-Pfad:** *Settings → Languages & Frameworks → Flutter* → Flutter-SDK eintragen:
   **`C:\workspace\flutter`**. (Auf diesem Rechner liegt Dart unter
   `C:\workspace\flutter\bin\cache\dart-sdk`; Android Studio setzt es automatisch mit.)
3. **Projekt öffnen:** **`refactoring/arc/prototype/packages/gcw_app`** öffnen, **nicht** den Ordner
   `packages` und **nicht** `prototype`. Grund: Das Wurzel-Paket ist nur ein Workspace ohne
   Flutter-Abhängigkeit; `packages` enthält gar kein `pubspec.yaml`. Die App erkennt Android Studio an
   ihrem eigenen `pubspec.yaml`. Den Kern findet sie über `../gcw_core` und den Workspace automatisch.

   > **Häufigster Fehler:** Android Studio mit `...\prototype\packages` öffnen. Dann fehlt das
   > Geräte-Dropdown und der Balken „Dart SDK is not configured“ erscheint. Richtig ist der
   > App-Ordner; das SDK stellst Du unter *Settings → Languages & Frameworks → Flutter* auf
   > `C:\workspace\flutter`.
4. **Synchronisieren:** Android Studio fragt nach `pub get` – zustimmen. Alternativ im Terminal:
   `cd refactoring\arc\prototype` und `flutter pub get`.

### Variante A: im Browser (Chrome)

1. Oben rechts im Geräte-Dropdown **Chrome (web)** wählen.
2. **Run** (grünes Dreieck) oder `Shift+F10`.
3. Beim ersten Start dauert der Web-Build ~30 s; danach öffnet sich Chrome mit der App.
4. Breakpoints funktionieren in `lib/…`; die Konsole zeigt `print`-Ausgaben.

Terminal-Alternative:

```powershell
cd refactoring\arc\prototype\packages\gcw_app
flutter run -d chrome
```

### Variante B: Android-Emulator

1. **Emulator starten:** *Tools → Device Manager* → `Pixel_6_Pro` → ▶.
   (Der Emulator ist auf Deinem Rechner bereits angelegt.)
   Terminal-Alternative: `flutter emulators --launch Pixel_6_Pro`.
2. **Gerät prüfen:** `flutter devices` sollte zusätzlich `sdk gphone64 x86 64` o. ä. zeigen.
3. **Lizenzen:** `flutter doctor` meldet aktuell *„Some Android licenses not accepted“*. Einmalig im
   Terminal:
   ```powershell
   flutter doctor --android-licenses
   ```
   Alle Fragen mit `y` bestätigen. (Das ist eine Systemänderung – bewusst Du, nicht das Projekt.)
4. In Android Studio das Emulator-Gerät im Dropdown wählen → **Run**.
   Der erste Android-Build lädt Gradle-Abhängigkeiten und dauert einige Minuten.
5. Terminal-Alternative:
   ```powershell
   cd refactoring\arc\prototype\packages\gcw_app
   flutter run -d emulator-5554
   ```
   Die Geräte-ID steht in `flutter devices`.

### Was Du in der App siehst

- **Startseite:** sechs Tools mit Suche.
- **Tippen** öffnet das Tool als Tab (unten); der Zustand bleibt beim Wechseln erhalten.
- **ROT-13:** Text eingeben → *Run* → Ergebnis.
- **Slow counter (job):** großer Wert (z. B. `20000000`) → Fortschrittsbalken → *Cancel*.
- **Multitool:** Decoder wählen (ROT-13, Atbash) → Text → Ergebnis.
- **Deeplink:** im Browser `http://localhost:<port>/tool/number_sequences/fibonacci?index=10`
  öffnen → Fibonacci-Tool mit Position 10.
- **Kopie:** im Tool auf das Kopier-Symbol → neuer Tab mit denselben Werten.
- **Einstellungen:** Zahnrad → Sprache, Theme, Standard-Koordinatenformat, Verlauf/Zähler löschen.
- **Häufig:** auf der Startseite das Trend-Symbol → Sortierung nach Nutzung.
- **Division:** Nenner `0` → Fehlermeldung.
- **Sprache/Theme:** oben rechts umschalten.

### Typische Stolpersteine

| Meldung | Lösung |
|---|---|
| „No devices found“ | Emulator starten; `flutter devices` prüfen. |
| „Android license status unknown“ | `flutter doctor --android-licenses`. |
| Emulator startet nicht | Im Device Manager „Cold Boot Now“; Hypervisor (WHPX) aktiv? |
| Gradle hängt beim ersten Build | Netzwerk prüfen; einmalig warten, danach gecacht. |
| Android Studio erkennt kein Flutter-Projekt | Falscher Ordner geöffnet – **`packages/gcw_app`** öffnen, nicht `packages`. |
| „Dart SDK is not configured“ | *Settings → Languages & Frameworks → Flutter* → Pfad `C:\workspace\flutter`. |
| Kein Geräte-Dropdown | Erst nach SDK-Konfiguration und `pub get` sichtbar; sonst *Run → Edit Configurations → + → Flutter* mit `lib/main.dart`. |
| Windows-Desktop fehlt | Die Visual-Studio-C++-Workload ist unvollständig; nutze Chrome oder den Emulator. |

## 9. Wenn etwas klemmt

| Problem | Ursache / Lösung |
|---|---|
| `Target of URI doesn't exist` | `flutter pub get` im Ordner `prototype` vergessen. |
| Port belegt | `$env:PORT = 9090` setzen oder Prozess beenden (`Get-NetTCPConnection -LocalPort 8080`). |
| `dart test` findet Paket nicht | Im **Prototyp-Wurzelordner** ausführen, nicht in `packages/gcw_core`. |
| Import fehlt (generierte Datei) | `dart run tool/gen.dart` in `packages/gcw_core`, dann erneut testen. |
| PowerShell blockiert Skripte | Aufrufe funktionieren ohne Skriptdateien; bei `.ps1` ggf. `-ExecutionPolicy Bypass`. |

## 10. Verlauf ausprobieren

1. Ein Tool öffnen, Eingabe machen, **Run** – nach dem Ergebnis wird der Stand gespeichert.
2. Oben auf das **Uhr-Symbol** tippen: Liste der letzten Läufe (Tool, Zeit, Kurzfassung).
3. Eintrag antippen: Er öffnet einen **neuen Tab mit den alten Werten**.
4. Gespeichert wird über `shared_preferences` (im Web `localStorage`), **max. 50 Einträge**; die
   ältesten fallen heraus. Zum Zurücksetzen App-Daten löschen bzw. den Browser-Speicher leeren.

Der Verlauf ist ein UI-Konzept (STATE-010/015), kein Tool: Er speichert die Werte, nicht die
Ergebnisansicht, und ruft sie über dieselbe Tool-Seite wieder auf.

## 11. Etwas hinzufügen – ohne UI-Arbeit (Plugin-Prinzip)

### Neue Zahlenfolge

Datei: `packages/gcw_core/lib/src/sequence_family.dart`

```dart
SequenceMember(
  id: 'triangular',
  labelKey: 'member.triangular',
  kind: SequenceKind.arithmetic, // oder neue Art + Fall in sequenceValue
  start: 1,
  step: 0, // Beispiel; für Dreieckszahlen eigene Art
),
```

Nur diese Zeile ergänzen (plus Textschlüssel in `l10n.dart`). Die Auswahlseite und das Untertool
entstehen automatisch aus der Mitgliederliste – **keine** Änderung an `ToolPage`, keine neue Tool-ID.

### Neues Koordinatenformat

Datei: `packages/gcw_core/lib/src/coords.dart`

```dart
CoordinateFormatInfo('coords_mgrs', 'coord.mgrs', _parseMgrs, _formatDec),
```

Die Formatwahl im Eingabe-Widget liest `coordinateFormats`; ein Eintrag mehr erscheint sofort im
Dropdown. Parser/Formatter sind die einzige neue Logik.

### Ganz neues Tool

1. Ordner `lib/tools/<kategorie>/<tool_id>/` mit `model.dart`, `definition.dart`, `run.dart`.
2. In `run.dart` eine Funktion `ToolEntry createEntry()` exportieren.
3. `dart run tool/gen.dart` – fertig. Keine zentrale Liste, kein `pubspec`-Eintrag.

## 12. Kommentare im Code

Der Code ist absichtlich **ausführlich auf Deutsch kommentiert**. Jede Datei beginnt mit einer
kurzen Erklärung, *was* sie tut und *warum*; Sprachmittel wie `library`, `sealed`, `final class`,
`async*`, `yield` oder `Stream` werden direkt an der Stelle erklärt. Die kompakte Übersicht steht im
Handbuch: [`handbuch/src/96-dart-flutter-referenz.md`](../handbuch/src/96-dart-flutter-referenz.md),
die Begriffe im [`Glossar`](../handbuch/src/95-glossar.md).
