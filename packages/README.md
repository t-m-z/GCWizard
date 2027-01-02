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

## Eigenständige App (Android)

Die Release-Fassung läuft ohne Rechner und Entwicklungsumgebung. Bei angeschlossenem Handy im Ordner `gcw_app`:

```sh
flutter build apk --release --flavor nightly
adb install -r build/app/outputs/flutter-apk/app-nightly-release.apk
```

`adb` liegt im Android-SDK unter `platform-tools`. `-r` behält die Daten der App; `flutter install` löscht sie, weil es
die alte Fassung vorher deinstalliert. Nach jedem `git pull` zuerst wieder das Setup-Skript starten (siehe „Einrichten“).

Die Datei liegt danach unter `build/app/outputs/flutter-apk/app-nightly-release.apk`. GitHub baut sie bei jedem Merge
nach `neubau-4.0` mit (Lauf „Neubau“, Artefakt `android-nightly`).

- **Name und Symbol:** Jede Variante hat ihre eigenen. `normal` steht in `android/app/src/main/res`, `gold` und
  `nightly` in `android/app/src/<variante>/res`. Alle stammen aus `../assets/logo`.
- **Version:** `gcw_app/pubspec.yaml`. Die Zahl hinter dem `+` muss mit jeder Veröffentlichung steigen und über der der
  alten App liegen.
- **Signatur:** Ohne eigenen Schlüssel signiert der Debug-Schlüssel des Rechners. Android nimmt ein Update nur an, wenn
  es denselben Schlüssel trägt; sonst muss man vorher deinstallieren, und die Daten sind weg. Für einen festen
  Schlüssel `gcw_app/android/key.properties` mit `storeFile` (Pfad ab `android/app`), `storePassword`, `keyAlias` und
  `keyPassword` anlegen. Die Datei ist nie einzuchecken. Auf GitHub leisten das die Secrets `ANDROID_KEYSTORE_BASE64`
  (die `.jks`-Datei in Base64) und `ANDROID_KEY_PROPERTIES` (Inhalt der Datei, `storeFile=release.jks`).

Im Browser lässt sich die Web-Fassung über „App installieren“ als eigenes Fenster mit Symbol ablegen, sobald sie auf
einem Server mit `https` liegt (lokal reicht `localhost`).

## Prüfen

Dieselben Schritte laufen auf GitHub (`.github/workflows/packages.yml`):

```sh
sh tool/check.sh
```

## Adressen und Web-Server

Jede Seite hat eine Adresse ohne `#`, zum Beispiel `/tool/quadratic_equation?a=6`. Die Regeln stehen in
`gcw_app/lib/app/locations.dart`. Der Web-Server muss für jede Adresse, zu der es keine Datei gibt, `index.html` liefern;
sonst scheitern Links und Neuladen (nginx: `try_files $uri $uri/ /index.html;`).

## Links, die die App öffnen (Android)

Tippt jemand auf `https://gcwizard.net/tool/…`, öffnet Android die installierte App (NAV-017). Der Filter dafür steht in
`gcw_app/android/app/src/main/AndroidManifest.xml`. Damit Android ihm glaubt, muss
`https://gcwizard.net/.well-known/assetlinks.json` diese Datei liefern. Ohne sie öffnet sich weiter der Browser.

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "de.sman42.gc_wizard",
      "sha256_cert_fingerprints": ["<SHA-256 des App-Signaturschlüssels>"]
    }
  }
]
```

Der Fingerabdruck steht in der Play-Console bei der App-Signatur (nicht der des Upload-Schlüssels). Für
`de.sman42.gc_wizard_gold` kommt ein zweiter Block dazu. Testen, auch ohne die Datei:

```sh
adb shell am start -a android.intent.action.VIEW -d "https://gcwizard.net/tool/rotation_rot13?input=abc" de.sman42.gc_wizard_nightly
```

## Pakete der App

| Paket | Wofür | Nur in |
|---|---|---|
| `shared_preferences` | Einstellungen, Tabs, Verlauf speichern | `lib/src/prefs_key_value_store.dart` |
| `go_router` | Adressen und Seiten (ADR-0005) | `lib/app/` |
| `url_launcher` | Links im Browser öffnen | `lib/platform/open_url.dart` |
| `file_picker` | Dateien wählen und speichern | `lib/platform/files.dart` |
| `audio_decoder` | MP3, OGG und Ähnliches in WAV wandeln (MIT, von Thomas (TMZ) am 30.12.2026 freigegeben) | `lib/platform/sound.dart` |
| `audioplayers` | Töne abspielen (MIT, wie in der alten App; von Thomas (TMZ) am 30.12.2026 freigegeben) | `lib/platform/sound_player.dart` |
| `location` | Eigener Standort | `lib/platform/location.dart` |
| `flutter_map` (mit `latlong2`) | Karte zu Koordinaten | `lib/platform/map/flutter_map_surface.dart` |
| `flutter_web_plugins` | Teil des SDK: Web-Adressen ohne `#` | `lib/platform/url_strategy.dart` |

## Pakete des Kerns

| Paket | Wofür | Nur in |
|---|---|---|
| `archive` | Bild-ZIPs der Symboltabellen entpacken (ADR-0011, MIT, reines Dart) | `lib/src/symbol_table.dart` |
| `diacritic` | Akzente entfernen (BSD-3, reines Dart; von Thomas (TMZ) am 28.12.2026 freigegeben) | `lib/domain/text/text.dart` |
| `image` | Bilddateien lesen, bearbeiten, als PNG schreiben (ADR-0011, MIT, reines Dart; von Thomas (TMZ) am 28.12.2026 freigegeben) | `lib/domain/images/image_file.dart` |
| `pointycastle` | Hashes und HMAC berechnen (MIT, reines Dart; von Thomas (TMZ) am 29.12.2026 freigegeben) | `lib/domain/hashes/hashes.dart` |
| `qr` | QR-Codes berechnen (BSD-3, reines Dart; von Thomas (TMZ) am 28.12.2026 freigegeben) | `lib/src/qr.dart` |
| `zxing_lib` | QR-Codes und Strichcodes lesen (Apache-2.0, reines Dart, mit `charset` und `intl`; von Thomas (TMZ) am 30.12.2026 freigegeben) | `lib/domain/barcodes/barcode_reader.dart` |

## Eine Symboltabelle hinzufügen

1. Ordner `gcw_core/lib/tools/symbol_tables/<key>/assets/` anlegen: ein Bild-ZIP, `logo.png` und bei Bedarf `config.file`.
2. `l10n/en.arb` im Tabellen-Ordner mit `symboltables_<key>.title` und `symboltables_<key>.keywords`. Steht ein Bild in `config.file` unter
   `translate`, kommt sein Text dazu: `symboltables_<key>_<bild>` oder `<translation_prefix><bild>`; deutsch in `app_de.arb`.
3. Nur bei besonderer Reihenfolge oder Verschlüsselung: `hooks.dart` mit `symbolTableHooks`.
   Setzt sich die Symbolfolge zu einem eigenen Bild zusammen: `"special_encryption": true` in `config.file` und ein Maler
   `gcw_app/lib/tools/symbol_tables/<key>/painter.dart`, Vorlage `stippelcode`. Eigene Bilder dafür liegen in
   `<key>_encryption.zip`. Alte IDs weiterer Tools mit denselben Bildern stehen unter `"aliases"`.
4. `licenses.dart` mit `symbolTableLicenses`: die Quellen der Bilder. Nur weglassen, wenn es keine fremde Quelle gibt.
5. `dart run tool/gen.dart` in `gcw_core`. Die Tabelle ist jetzt ein Tool.
6. In `gcw_core/test/symbol_tables_expected.json` Anzahl, erstes und letztes Symbol eintragen; der Test vergleicht sie.
7. Nach jeder Änderung an Bildern oder `config.file`: `dart run tool/symbol_prints.dart` in `gcw_core`. Damit findet „Symbole im
   Bild ersetzen“ die Tabelle; `symbol_prints_test.dart` wird rot, wenn der Schritt fehlt.

## Eigene Daten eines Tools

Sammlungen wie die Formelgruppen speichert eine eigene View über `ToolViewController.data` (`ToolDataStore`, Schlüssel
`v1/tool_data/<toolId>`). Kann der Speicher nicht gelesen werden, darf die View ihn nicht überschreiben. Feldwerte gehören
nicht hierher, sie stehen im Tab und im Verlauf.

Will ein Tool nur seine Eingaben unter einem Namen speichern, braucht es keine eigene View: `savedInputs` in der Definition
nennt die Felder, die App zeigt „Speichern“ und „Gespeicherte“ unter dem Formular. Mit `shared` liegen die Sätze unter
`v1/tool_data/shared/<art>` (STATE-029), damit mehrere Tools sie lesen können; so bei den eigenen Alphabeten.

## Ellipsoid

Jedes Tool, das mit Koordinaten auf dem Ellipsoid rechnet, hat als letztes Feld `ellipsoidField`: ein Name aus
`allEllipsoids` oder eigene Werte wie `6378137 / 298.257`. Koordinatenfelder desselben Tools lesen damit auch Formate wie UTM
(`CoordinateValue.ellipsoid`). Die Vorgabe steht in den Einstellungen (`v1/settings/coord.ellipsoid`) und gilt nur für leere
Formulare. Das Feld ist nur zu sehen, wenn Vorgabe oder Wert nicht WGS84 sind. Ohne Angabe gilt immer WGS84, darum rechnet
ein Link überall gleich. Die Karte (`coords_openmap`) hat das Feld nicht und misst mit der
Vorgabe; ihre Dateien rechnen mit WGS84. GCWizard Script, Wherigo und Exif bleiben bei WGS84: Skripte sollen überall gleich
rechnen, und die Koordinaten in den Dateien sind WGS84.

Zeigt ein Tool eine Karte im Ergebnis, nennt es `coords_openmap` in `opensTools`. Dann bietet die Karte „In eigene Karte“
an: Punkte, Linien und Kreise lassen sich dort weiterbearbeiten und speichern.

Liefert ein Tool eine Datei oder ein Bild, bietet das Ergebnis „In anderem Tool öffnen“ an. Angeboten werden die Tools aus
`opensTools`, deren erstes Dateifeld die Datei annimmt (`gcw_app/lib/src/result_opener.dart`); mehr als die Liste braucht das
Tool nicht. Farbfelder in Tabellen lassen sich antippen, wenn `colors` in der Liste steht. `Tool.openActions` bleibt für alles andere, zum Beispiel die gewählte Datei von Exif in „Versteckte Daten“.

## Daten der bisherigen App übernehmen

Beim ersten Start nach dem Update liest `gcw_app/lib/src/legacy_import.dart` die alten Einstellungsschlüssel. Dieselbe
Tabelle liest auch eine Sicherung der bisherigen App (Einstellungen, „Sicherung laden“, Datei `.gcw`).
Alte Schlüssel bleiben stehen, bis jemand „Alle Daten löschen“ wählt. Die Auswahl unten ist ein Vorschlag von Claude und gilt mit dem Merge.

- **Übernommen (27 Schlüssel):** Favoriten, Zähler der Tools, Formelgruppen, Karten, Auswahl des Multi-Decoders,
  Zwischenablage und ihre zwei Grenzen, Koordinatenformat samt Untertyp, Standard-Längeneinheit, Ellipsoid (4 Schlüssel), Sprache, Hell/Dunkel, Schriftgröße, Startseite (3 Schlüssel) und
  „Häufig genutzte oben“ als „Sortierung der Tools und Favoriten“ (ui:ST-169 bis ST-172), Beschreibungen und Beispiele in den Listen (2, ui:ST-167/168). Eigene Alphabete, Formeln
  der variablen Koordinate und Listen der Zufallsgeneratoren werden gespeicherte Eingaben ihrer Tools.
- **Noch ohne Platz (1):** der OpenGTIN-Schlüssel. Weil die alten Schlüssel bleiben, lassen
  sie sich später noch holen. Wer die alten Daten dann schon übernommen hat, lädt dafür eine Sicherung.
- **Verworfen (14)**, von Thomas (TMZ) am 2026-12-31 bestätigt, obwohl die UI-Spezifikation für die meisten ein Ziel nennt (ui:ST-163 ff.), weil dem Neubau dafür
  die Einstellung fehlt:
  - Spalten der Symboltabellen (2 Schlüssel): Das Raster passt sich an (ui:ST-195/196).
  - Vorgabe für N/S und E/W (2): Die Himmelsrichtung tippt man an jeder Koordinate ein.
  - Zahl der App-Starts, gelesene Neuigkeiten: Das gibt es noch nicht.
  - Alphabet der Buchstabenwerte, Maya-Korrelation, Expertenmodus von Wherigo, farbige Formeln, Marker-Symbol,
    Genauigkeit der Kartenlinien, Vorschauhöhe der Farbkorrektur, Nachkommastellen beim Kopieren: Diese Werte wählt man
    im Tool, oder es gibt nur eine Darstellung.

Grenzen: Mehrere alte Karten werden zu einer. Alte Auswahlseiten bleiben nur, wenn daraus ein Tool geworden ist. Im
Multi-Decoder entfallen die Formate DEC, DMM und DMS. Die Willkommensseite erscheint nach dem Update neu.
Die alte App begann von sich aus mit der zuletzt gezeigten Liste. Wer das nie geändert hat, beginnt darum auch jetzt mit
„Tools“ oder „Favoriten“ und nicht mit der neuen Startseite (ui:ST-170).

## Sicherung und „Alle Daten löschen“

`gcw_app/lib/src/backup.dart` schreibt und liest das heutige Format (STATE-020, UI-Spezifikation ST-207 bis ST-232): eine
unverschlüsselte JSON-Datei `gcwizard_<Datum>.gcw` mit den Bereichen Einstellungen, Favoriten, Nutzung, Verlauf und
Tool-Daten. Tabs und `v1/meta/` sind nie dabei. Neue Daten unter `v1/<bereich>/<id>` mit `{v, data}` sind von selbst
sicherbar. Beim Laden lässt sich ersetzen oder ergänzen; scheitert das Schreiben, stehen wieder die alten Daten da.

„Ergänzen“ weicht an zwei Stellen von ST-232 ab. Formelgruppen und gespeicherte Eingaben gelten bei gleichem **Namen** als
gleich, denn ihre Nummern zählen je Gerät ab 1. Die Auswahl des Multi-Decoders hat keine Namen und wird als Ganzes ersetzt.

Nach dem Laden und nach „Alle Daten löschen“ (STATE-021) baut die App sich mit frischen Diensten neu auf
(`AppScope.onReplaceData`). Offene Tabs bleiben beim Laden erhalten, darin gewählte Dateien nicht. Danach gelten die
Regeln zum Aufräumen: Mit den Startwerten fallen Verlauf über 30 Tage und Zwischenablage über 7 Tage gleich wieder weg.
„Alle Daten löschen“ entfernt auch die Daten der alten App. Nur in den Varianten `gold` und `nightly` bleiben sie
stehen, weil sich im Web alle Varianten eine Ablage teilen.

## Sprachen und Übersetzungen

Jede Datei `gcw_core/lib/l10n/app_<sprache>.arb` ist eine Sprache; die Sprachwahl entsteht daraus (`language.name` ist die
Eigenbezeichnung, die Prozentzahl der übersetzte Anteil). Fehlt ein Text, steht der englische da. Ohne eigene Wahl gilt
die erste bekannte Sprache des Systems.

Die Dateien außer Deutsch stammen aus der alten App. `tool/migration/translations.dart` hat sie einmal erzeugt: Ein alter
Text zählt, wenn seine englische und seine deutsche Fassung zum neuen Schlüssel passen. Alles, was im Neubau neu oder
anders formuliert ist, fehlt und muss noch übersetzt werden.

Für Crowdin schreibt der Generator alle englischen Texte nach `gcw_core/lib/l10n/app_en.arb` (nicht eingecheckt). Quelle
ist diese Datei, Ziel `app_%two_letters_code%.arb` daneben. Das Crowdin-Projekt selbst ist noch nicht umgestellt; vorher
die Dateien hier als vorhandene Übersetzungen hochladen, sonst gehen sie beim ersten Herunterladen verloren.

## Entscheidungen zu Tools

Hier weicht der Neubau auf Wunsch eines Maintainers von der alten App ab:

- **Ave Maria:** Ein einzelnes Leerzeichen bleibt beim Verschlüsseln als Wortlücke erhalten. Die alte App ließ es weg.
  Entschieden von Thomas (TMZ) am 28.12.2026.
- **Prüfziffern:** ISBN-10, EAN-8, GTIN-14, SSCC, Nummern mit Prüfziffer 0 und der Vorschlag zur IBAN waren in der alten
  App falsch. Der Neubau rechnet nach den Normen, die alte App bekommt eine eigene Korrektur. Entschieden von Thomas (TMZ)
  am 28.12.2026.
- **Excel-Zeit:** Daten vor dem 01.03.1900 lagen in der alten App einen Tag daneben, viele Uhrzeiten eine Sekunde. In
  beiden Apps berichtigt. Entschieden von Thomas (TMZ) am 29.12.2026.
- **Wheatstone-Cooke-Telegraph:** Falsch waren W mit fünf Nadeln, A mit zwei Nadeln und die Ausgabe `null` mit einer
  Nadel. In beiden Apps berichtigt. Entschieden von Thomas (TMZ) am 29.12.2026.
- **Fernschreiber:** Falsch waren einzelne Codes oder Umschaltcodes bei Baudot, ITA-1, ITA-2, ITA-3, ITA-4, CCIR 476, TTS
  und ALGOL (Liste in Pull Request 58). In beiden Apps berichtigt. Entschieden von Thomas (TMZ) am 29.12.2026.
- **Scrabble:** Falsch waren einzelne Werte in den Ausgaben Englisch, Französisch, Deutsch (1955-1987), Schwedisch und
  Finnisch (Liste in Pull Request 62). In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026 gemergt.
- **Whirlpool:** Der Hash eines leeren Textes war falsch, der Fehler steckt in `pointycastle`. In beiden Apps umgangen, von
  Thomas (TMZ) am 29.12.2026 gemergt.
- **Zufall:** Tools mit Zufallswerten haben ein Feld für die Startzahl (`seedField`), ein Knopf würfelt eine neue. So bleibt
  RUN-006 (kein Zufall im Lauf) gültig, und geteilte Links zeigen dasselbe Ergebnis. Entschieden von Thomas (TMZ) am
  29.12.2026.
- **Vigenère:** Enthielt der Schlüssel Leer- oder Satzzeichen, blieb das Ende längerer Texte unverschlüsselt. In beiden
  Apps berichtigt, von Thomas (TMZ) am 29.12.2026 gemergt. Autokey ist kein eigenes Tool mehr, sondern eine Variante; alte
  Links führen dorthin.
- **Porta und Jägerzaun:** Bei Porta mit 22 Buchstaben gehörten viele Schlüsselbuchstaben (L bis Z) zum falschen Alphabet. Der
  Jägerzaun ließ Punkte weg und vertauschte ab 33 Latten die Reihenfolge. In beiden Apps berichtigt, von Thomas (TMZ)
  am 29.12.2026 gemergt.
- **Gespreiztes Schachbrett:** Die alte App verlor Leerzeichen, wenn der Schlüssel einen Schrägstrich enthielt, las Ziffern dann
  falsch und ließ bei Z–A im Feld 3x10 Punkt und Schrägstrich weg. In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026
  gemergt.
- **Hill und Mexican-Army-Scheibe:** Hill lehnte Alphabete mit primer Länge ab, etwa A–Z mit Umlauten, und rechnete ab Größe 7
  ungenau. Die Scheibe konnte im vierten Ring Zahlen des dritten ausgeben. In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026
  gemergt.
- **Codetafeln der DDR:** Die Zebra-Tafel der alten App verschob W bis Z um eins. Juno, Jupiter und HV A lasen Codewörter nach
  Ziffern falsch und hingen bei manchen Zahlen fest. Verglichen mit https://scz.bplaced.net/m.html. In beiden Apps berichtigt,
  von Thomas (TMZ) am 29.12.2026 gemergt.
- **Morse, Kenny, Pollux, Morbit:** Ältere Morsefassungen haben Codes mit mehreren Bedeutungen. Der Neubau liest den Buchstaben
  und nennt die übrigen, die alte App las die Ziffer oder den letzten Buchstaben. J von 1844 war falsch. Kennys Code veränderte
  unvollständige Gruppen, Pollux verlor Wortlücken. In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026 gemergt.
- **Major-System, Pokémon-Code, Schiffe versenken, Navajo:** Das Major-System erkannte auf Englisch und Französisch sh, ch und ph
  nicht und las ß und ch als „sch“. Der Pokémon-Code las manche Wörter falsch. Bei Schiffe versenken hieß Spalte 52 „B@“
  statt „AZ“. Im Navajo-Wörterbuch stand bei ARE die Übersetzung „BIG“ im Code. In beiden Apps berichtigt, von Thomas (TMZ)
  am 29.12.2026 gemergt.
- **Slash & Pipe, Bacon-Chiffre im Text, RC4 und Rabbit:** Bei Slash & Pipe hatten J und P sowie K und Q (je nach Tafel)
  denselben Code wie ein anderer Buchstabe; richtig sind die Formen der Symboltabellen. Die Bacon-Untersuchung erkannte
  Codes aus 0 und 1 oder mit Leerzeichen nicht. RC4 und Rabbit lasen Binärzahlen ohne Leerzeichen als eine einzige Zahl.
  In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026 gemergt.
- **Enigma und NEMA:** Bei der Enigma drehte die Kerbe der linken Walze diese selbst weiter, und Beta und Gamma drehten mit.
  Die Eintrittswalzen von D, G, K, T und der Bahn waren andersherum verdrahtet, und Swiss-K hatte die Walzen der
  Handels-K. Bei der NEMA war Walze F falsch verdrahtet, und die Zeichen für Ziffern und Buchstaben waren vertauscht.
  Quelle: cryptomuseum.com. In beiden Apps berichtigt, von Thomas (TMZ) am 29.12.2026 gemergt. Modell G schaltet nur im
  Neubau mit Zahnrädern und drehender Umkehrwalze.
- **Esoterische Programmiersprachen:** In fünf Brainf**k-Varianten (German, Ternary, ScreamCode, Fluffle Puff, UwU) waren
  Befehle vertauscht oder falsch geschrieben. Deadfish setzte 256 und −1 nicht auf 0. COW übersah Sprünge über `mOO`.
  Whitespace brach bei Zahleneingaben ab. Befunge ging bei `?` nie nach unten, las Eingaben von hinten, und der Generator
  schrieb für vier Zeichen (darunter `$`) ein anderes. Quelle: esolangs.org. In beiden Apps berichtigt, von Thomas
  (TMZ) am 29.12.2026 gemergt.
- **Robot Karol, RSA, Vigenère-Knacker:** Karol verlor Befehle an Zeilenumbrüchen, löschte bei unbekannten Wörtern die Marke
  unter sich (darum fehlte in jedem H ein Punkt) und vertauschte Hell- und Dunkelorange. RSA nahm p = q an. Der Knacker
  fand bei Autokey oft einen falschen ersten Schlüsselbuchstaben. In beiden Apps berichtigt, von Thomas
  (TMZ) am 29.12.2026 gemergt.
- **Chef:** Schleifen enden wie in der alten App auch bei negativen Mengen; die Sprachbeschreibung sagt „ungleich null“,
  verbreitete Rezepte verlassen sich aber darauf. Ausgießen und Beilagen kopieren die Werte, wie es die Beschreibung
  verlangt. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Permutierte Kombinationen:** Ohne Duplikate zählen „AB“ und „BA“ aus „ABA“ als eine Auswahl, weil sie dieselben
  Anordnungen haben. Die alte App zählte sie doppelt. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Tag des Jahres:** Die Woche ab dem 1. Januar war in der alten App in Jahren, die mit einem Sonntag beginnen, um eins zu
  hoch und nach Schalttagen montags falsch. Berichtigt, ebenso drei Namen der Hochzeitstage: Mahagoni (stand als
  „Opal“), Zobel („Säbel“) und Veilchen („Violett“). Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Kalenderumrechnung:** Monatsnamen, Wochentage und Excel-Zahl der alten App waren zum Teil falsch; berichtigt. Im
  Haab-Kalender der Maya heißt der erste Tag eines Monats 0 (0 Pop), die alte App schrieb 5 Uayeb oder 20 Pop.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Wigwag und Buchstabiertafeln:** Einzelne Codes, Buchstaben und Wörter der alten App waren falsch; berichtigt.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Vanity:** Die Tastenziffern der Zahlwörter werden aus den Buchstaben berechnet; 22 waren in der alten App falsch.
  Einzeltasten lösen Umlaute auf, statt sie wegzulassen. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Zahlwörter:** Rund 60 Wörter der alten App waren falsch geschrieben oder hatten falsche Werte; berichtigt. Der
  Umrechner schreibt Klingonisch ab 10.000, Maori und Rumänisch jetzt richtig. Von Thomas (TMZ) am 29.12.2026
  gemergt.
- **Blutalkohol:** Die Formeln von Seidl, Watson und Eicker hatten in der alten App falsche Zahlen oder Vorzeichen;
  berichtigt. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Humidex und Windchill:** Der Hinweis richtet sich immer nach °C, auch wenn das Ergebnis in °F erscheint. Von Thomas (TMZ)
  am 29.12.2026 gemergt.
- **Geschwindigkeit und Beschleunigung:** Die alte App gab bei „Geschwindigkeit aus Strecke und Zeit“ die Strecke aus und
  rechnete bei „Zeit aus Strecke und Geschwindigkeit“ mit der Beschleunigung; berichtigt. Von Thomas (TMZ) am
  29.12.2026 gemergt.
- **Papierformate:** Tabloid ist hochkant (11 × 17 Zoll), Ledger quer (17 × 11 Zoll); in der alten App waren beide
  vertauscht. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Zahlensysteme:** Nachkommastellen rechnet der Neubau mit Brüchen statt mit `double`. Sie sind auf mindestens 15
  Dezimalstellen gerundet, darum ergibt das Zurückrechnen wieder die Eingabe. Die alte App rechnete bei negativen Basen
  oft falsch. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **IEEE 754:** 0, unendlich, NaN und die kleinsten Zahlen hatten in der alten App falsche Werte; 128 Bit brachen ab.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **UFI:** Spanische Umsatzsteuer-IDs kamen beim Entschlüsseln in falscher Reihenfolge heraus, IDs mit führenden Nullen
  mit einem Fehler; berichtigt. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Periodensystem:** Neun Werte der alten App sind berichtigt, geprüft gegen die Daten des Pakets `mendeleev`: Siedepunkt
  von Kupfer (2562 °C), häufigstes Isotop von Gallium, Zinn, Erbium und Lawrencium, Halbwertszeit von Radium,
  Protactinium, Americium und Berkelium (waren 1000-mal zu klein). Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Farbringe auf Widerständen:** Die Toleranzen folgen IEC 60062:2016, also Orange 0,05 %, Gelb 0,02 % und Grau 0,01 %.
  Das frühere Grau mit 0,05 % ist ein eigener Eintrag. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Wörtersuche:** Wörter dürfen sich überlappen, auch in derselben Zeile („ABC“ und „CDE“ in „ABCDE“). Die alte App
  fand dort nur das erste. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Zentroid (arithmetisches Mittel):** Längen werden nur an der Datumsgrenze umgerechnet. Die alte App tat es auch weit
  weg davon, sobald Länge und Schwerpunkt zusammen über 180° lagen: 80° und 110° Ost ergaben 85° West statt 95° Ost.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Mittelpunkt von drei Koordinaten:** Er liegt immer auf der Seite der Erde, auf der die Punkte liegen. Die alte App
  nahm an der Datumsgrenze und am Pol manchmal die Gegenseite. Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Schnittpunkte mit Kreisen:** Gerechnet wird mit eigenen Verfahren auf den Geodäten. Die alte App verwechselte Meter und
  Seemeilen: Kreise am Pol, sich berührende Kreise und manche Schnitte von Linie und Kreis waren falsch.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Napoleon-Punkte:** Der erste gehört immer zu den Dreiecken außen auf den Seiten, der zweite zu denen innen. In der
  alten App hing das davon ab, in welcher Reihenfolge die Ecken eingegeben wurden Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Dämmerung:** Sie gilt für die Nacht vor und nach dem Höchststand der Sonne am gewählten Tag. Wird es nicht dunkel genug,
  steht dort ein Strich. Die alte App nannte dann die Uhrzeit der nächsten passenden Nacht, auch Wochen später.
  Von Thomas (TMZ) am 29.12.2026 gemergt.
- **Zufallskoordinaten:** Jede gleich große Fläche wird gleich oft getroffen. In der alten App häuften sich die Punkte in der
  Mitte des Umkreises und nahe den Polen (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Passwörter:** Ihre Startzahl hat 128 statt 32 Bit, sonst ließen sich alle durchprobieren. Wer die Startzahl kennt, kennt
  auch das Passwort (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Farben:** Aus HSI wird wieder genau die Farbe, die man umgerechnet hat; die alte App wich um bis zu 4 Stufen ab. Bei
  Pantone kommen 59 fehlende Farben dazu (100 bis 143, 1205 bis 1405 und Black). Zu den xkcd-Farben steht nur noch ihr
  Name; die alte App zeigte dort RAL-Namen und RAL-Nummern anderer Farben (von Thomas (TMZ) am 29.12.2026 gemergt).
- **UIC-Wagennummern:** Maßgeblich sind die Tabellen der Europäischen Eisenbahnagentur und der OTIF. Danach sind mehrere
  Angaben der alten App berichtigt (Heizung, Spurwechsel, druckdichte Wagen, Schlafwagen, Kennbuchstaben mm und ii,
  Länderkürzel). Nicht vergebene Codes heißen „nicht vergeben“ (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Tastaturen:** Maßgeblich sind die Tabellen von X.Org (xkeyboard-config). Danach sind mehrere Tasten der alten App
  berichtigt, vor allem die Ziffernreihe von Dvorak, die um eine Taste verschoben war. Zeichen, die es auf einer der beiden
  Tastaturen nicht gibt, werden genannt statt still ausgelassen (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Sternbilder:** Die Breitengrade, von denen aus ein Sternbild ganz zu sehen ist, sind aus den Grenzen der IAU gerechnet.
  Die Liste der alten App wich bei mehreren stark ab, etwa bei der Giraffe um 33 Grad (von Thomas (TMZ) am 29.12.2026
  gemergt).
- **Wherigo-Texte:** Umlaute zählen bei Earwigo und Urwigo wie in Lua als zwei Bytes. Die alte App zählte sie bei gsub_wig
  als ein Zeichen und machte bei Urwigo aus ä ein å (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Konstanten:** Die beiden alten Tools sind eins, dazu alle Beiträge zum Erweiterungspunkt. Physikalische Werte nach
  CODATA 2018 (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Ballistik:** „Nach Newton“ rechnet den Luftwiderstand gegen die Flugrichtung. Die alte App rechnete waagerecht und
  senkrecht getrennt und kam zu weit (Fußball mit 68 m/s und 18°: 76 statt 65 m). Das bleibt als „Nach Newton,
  vereinfacht“ wählbar (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Bezugssysteme:** Bei S42/83 (1995), IRL 1965 und ED50 hatten Drehwinkel der alten App ein falsches Vorzeichen oder
  stammten aus einer anderen Zeile. Maßgeblich ist die EPSG-Datenbank. Die Ergebnisse ändern sich um rund 18, 69 und 37 m.
  Bei Gauß-Krüger waren die Namen vertauscht: GK 1 ist DHDN 1995, GK 2 ist DHDN 2001 (von Thomas (TMZ) am 29.12.2026
  gemergt).
- **Formeln:** `e^2+1` ist (e^2)+1, die alte App rechnete e^3. `arcsindeg`, `arccosdeg` und `arctandeg` liefern Grad, die
  alte App rechnete stattdessen die Eingabe um. `2^3!` bleibt wie in der alten App (2^3)! (von Thomas (TMZ) am
  29.12.2026 gemergt).
- **Variable Koordinate:** Kombinationen, die keine gültige Koordinate ergeben (etwa 75 Minuten), fallen weg. Die alte App
  deutete sie um und zeigte Punkte an ganz anderen Orten (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Koordinatenformate:** XYZ liefert auch westlich von Greenwich die richtige Länge, Lambert 72 benutzt das belgische
  Bezugssystem (vorher rund 220 m daneben), und der Makaney-Code rundet wie der Standard, statt abzuschneiden. MGRS geht
  auch am Ostrand der Zonen 3, 6, 9 usw. Unlesbare Zeichen, Orte außerhalb der Erde und falsche Prüfziffern werden
  abgelehnt. Außerhalb Frankreichs zeigt DFCI einen Strich (von Thomas (TMZ) am 29.12.2026 gemergt).
- **MapCode:** Zwischen Gebiet und Code gehört ein Leerzeichen (`NLD 49.4V`). Gebiete als bloße Nummer liest der Neubau
  nicht, weil sonst andere Zahlen als MapCode gelten (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Bezugssystem umrechnen:** Das Ergebnis erscheint nur in Formaten, die zu jedem Ellipsoid passen: Grad, UTM, MGRS und
  XYZ. Schweizer Gitter, Rijksdriehoek, Geohash usw. gelten nur für ihr eigenes Bezugssystem oder für WGS84 (von Thomas (TMZ)
  am 29.12.2026 gemergt).
- **Telegrafen:** Berichtigt nach den Bildern der Symboltabellen: `N` bei Pasley, `7` bei Steinheil, `P`, `R`, `W`, `X` und
  `Z` der Murray-Tafel der Royal Navy und die `2` der Tafel nach Roucoux. In der alten App waren sie falsch oder nicht zu
  lesen. Tafeln mit gleichem Inhalt stehen nur einmal in der Auswahl. Zeichen ohne Bedeutung werden □
  (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Winkeralphabet:** Ein Leerzeichen wird zur Ruhestellung. Das Umschaltzeichen für Buchstaben steht nur noch nach
  Ziffern; die alte App begann damit jeden Text und las es dann selbst als J (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Eingabe durch Antippen:** Der Wert ist Text, je Zeichen die Namen der gesetzten Segmente, `-` für ein leeres Zeichen
  (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Telegrafen mit Codebuch:** Man tippt Zeichen an oder schreibt ihren Code, etwa `013` oder `A5.3B7C4.3`. Verschlüsselt
  wird wie in der alten App Buchstabe für Buchstabe, bei Ohlsen in ganzen Sätzen. Codes ohne Bedeutung werden □. Die Sätze
  der Museumsfassung von Edelcrantz stehen auf Englisch, weil Ergebnisse nicht übersetzt werden (von Thomas
  (TMZ) am 29.12.2026 gemergt).
- **Foy-Breguet:** Elf Buchstaben der alten App stimmten nicht mit den Bildern der Symboltabelle überein, sieben Paare
  waren nicht zu unterscheiden. Es gelten die Bilder, damit bleiben zwei Paare. Die Tafel steht nur noch in diesem Tool,
  nicht zusätzlich bei Chappe (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Edelcrantz, 1808 und Museum:** 004, 005 und 006 sind 4, 5 und 6; vorher stand dort 3, 4 und 5, und die 6 fehlte. 1808
  sind 765 und 774 ä und ö statt å und o. Beides ist aus der Reihenfolge erschlossen. Hat ein Code mehrere Lesarten,
  gilt die erste (`b` vor `bb`), die Tabelle zeigt alle (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Preußischer Telegraf:** Zwei Codes waren verschrieben: `4.14.10` und `4.24.20`. Meldungen mit Stationsnummer gehen auch
  mit angetippten Zeichen (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Predator:** `q`, `r` und `V` folgen den Bildern der Symboltabelle. In der alten App waren je ein oder zwei Striche
  falsch, und `V` war nicht von `R` zu unterscheiden (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Maya-Kalender:** Die Lange Zählung steht wie in der Kalenderumrechnung ohne führende Nullen da, der Beginn als
  `0.0.0.0.0` statt `13.0.0.0.0`. Die Korrelation ist ein Feld des Tools statt einer Einstellung (von Thomas (TMZ) am
  29.12.2026 gemergt).
- **Zamonische Zahlen:** Eine 8 oder 9 zwischen den Oktalziffern ist ein Fehler; die alte App ließ sie weg und rechnete
  mit dem Rest (von Thomas (TMZ) am 29.12.2026 gemergt).
- **Braille:** „Braille“ und „Braille-Punktnummern“ sind ein Tool, weil man die Punkte antippen und auch als Zahlen
  schreiben kann. Schreiben und Lesen passen jetzt zusammen und folgen den Regelwerken der drei Sprachen („Das System der
  deutschen Brailleschrift“, „Unified English Braille“, „Code braille français uniformisé“) und den Tabellen von liblouis
  (Vorschlag von Claude, von Thomas (TMZ) am 29.12.2026 gemergt).
- **Braille, Mehrdeutiges:** Englisch `ea`, `bb`, `cc`, `ff` und `gg` gelten nur zwischen zwei Buchstaben, sonst ist die
  Zelle ein Satzzeichen. Deutsch `346` ist `ie`, allein vor einer Zahl `§`. Gleich geschriebene Klammern und
  Anführungszeichen wechseln sich beim Lesen ab (Vorschlag von Claude, von Thomas (TMZ) am 29.12.2026 gemergt).
- **Noten:** Das Ergebnis steht auf Deutsch, Englisch, Italienisch und mit Oktave da, weil Ergebnisse nicht übersetzt
  werden. Beim Schreiben wählt man, ob ein bloßes `B` der Ton unter H ist (Vorgabe) oder H. Was kein Notenname ist, wird
  gemeldet statt weggelassen (Vorschlag von Claude, von Thomas (TMZ) am 29.12.2026 gemergt).
- **Lochstreifen:** Eine Reihe steht immer so da wie die Binärzahl, links das höchste Bit (54321), beim Code von Baudot
  (1926) 54 123. Die alte App zeichnete Baudot 1926, IA-5 und ILLIAC seitenverkehrt; dafür gibt es jetzt den Schalter
  „Von der Rückseite“. Bei Baudot 1926 waren die beiden anderen Leserichtungen falsch umgerechnet. Das Führungsloch liegt
  ab sieben Löchern zwischen 3 und 4 wie in der Norm ECMA-10 (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **WASD:** Eine Ziffer wird auch erkannt, wenn dieselben Striche in anderer Folge gezeichnet sind, und `.`, `/` und `|`
  trennen Zeichen wie ein Leerzeichen (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Druckeridentifizierungscode:** Bei einem Paritätsfehler stehen die Werte der Spalten trotzdem da, nur Datum und
  Seriennummer fehlen (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Lüneburger Rechentisch:** Die Rechnung steht als Text im Feld (`27+15`), Tippen auf Münzen und Rechenzeichen ändert
  ihn. Alle Zwischenschritte stehen im Ergebnis statt hinter Pfeiltasten (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Spielbretter (Sudoku, Wordoku, Tridoku, Zahlenpyramide):** Das Rätsel steht als Text im Feld, eine Zeile je Reihe und
  `.` für leer; Antippen ändert ihn. Darum lassen sich Rätsel einfügen, teilen und speichern. Statt mit Pfeiltasten wählt
  man die Lösung über ihre Nummer (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Tridoku:** Widersprechen sich schon die Vorgaben, gibt es eine Meldung. Die alte App nannte dann trotzdem Lösungen
  (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Zahlenpyramide:** Vorgegebene Steine der untersten Reihe bleiben, wie sie sind. Die alte App erhöhte sie manchmal um
  eins und nannte Lösungen doppelt. Höchstens 20 Reihen statt 100, dafür bis zu 1000 Lösungen statt 10 (Vorschlag von
  Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Spiel des Lebens:** Statt vor und zurück zu blättern, gibt man die Zahl der Schritte ein. Muster gehen als Kästchen, als
  RLE oder als Datei; die Regeln aus einer RLE-Datei gelten, solange „Wie im Muster“ gewählt ist. Antiwelten sind von
  selbst rund, das lässt sich ändern (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Nonogramme:** Alle Hinweise stehen in zwei Textfeldern, eine Zeile je Reihe oder Spalte, oder als JSON. Das Tool nennt
  die Zahl der Lösungen, auch beim Erstellen (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Wortarithmetik:** Das Gitter der alten App ist ein Text mit Zeilen aus Rechenzeichen dazwischen. Verschiedene Wörter
  haben verschiedene Zahlen, die größte ist die größte Zahl in den Gleichungen, falls nichts anderes eingestellt ist
  (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Hex-Ansicht:** Das Beispiel `hex_dump` aus dem Prototyp ersetzt den `hexviewer` der alten App. Statt zu blättern,
  wählt man das erste Byte und die Zahl der Zeilen (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Hexadezimalzahlen in Datei:** Buchstaben, die keine Ziffern sind, und halbe Bytes werden gemeldet statt übergangen
  (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Tuppers Formel:** „Original“ sind einfach die Voreinstellungen 106 × 17 mit zwei Farben. Ist k kein Vielfaches der
  Höhe, zeigt das Tool genau das, was die Formel an dieser Stelle zeichnet (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Codes in „Binärcode zu Bild“ und Tuppers Formel:** Beide lesen QR-Codes und Strichcodes im Bild wie in der alten App,
  auch hell auf dunkel. Strichcodes suchen sie nur, wenn die meisten Zeilen oder Spalten gleich sind: In Zufallsmustern
  fände die Suche sonst Codes, die keine sind (Vorschlag von Claude).
- **Visuelle Kryptografie:** Das bereinigte Bild steht immer mit im Ergebnis und hat einen Punkt je 2 × 2 Kästchen. Ein zu
  großes Bild wird für das Schlüsselbild verkleinert statt beschnitten (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Versteckte Daten:** Alle Funde stehen in einer Liste, auch was in Archiven und Vorschaubildern steckt, höchstens 100.
  Beim Verstecken gehen Datei und Text zusammen. RAR und 7z erkennt das Tool, packt sie aber nicht aus. Die alte App
  schnitt versteckten ZIP-Dateien das Ende ab; das Tool liest sie trotzdem (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **LSB-Steganografie:** Umlaute bleiben ein Byte wie in der alten App. Erst bei Zeichen wie € wird der Text zu UTF-8, das
  die alte App nicht lesen kann (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Farbkorrektur:** Zahlen in den Einheiten der Beschriftung statt Schieberegler. Das Ergebnis ist zuerst eine Vorschau
  bis 1000 Punkte, für die volle Größe gibt es eine Auswahl (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Magisches Auge:** Voreingestellt sind farbige Punkte statt eines eigenen Bilds. Mit derselben Startzahl entsteht
  dasselbe Bild (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Piet:** Zahlen sind beliebig groß. Teilen durch null und zu tiefes Rollen zählen wie jeder unmögliche Befehl nicht,
  wie die Beschreibung der Sprache es empfiehlt. Die Codelgröße errät das Tool auch aus senkrechten Strecken; sie lässt
  sich auch eingeben (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Exif- und Metadatenansicht:** Exif, XMP und Kommentare liest der Kern selbst, ohne das Paket `exif`. Neu sind Texte in
  PNG- und Kommentare in GIF-Dateien. Herstellerangaben (MakerNote) schlüsselt das Tool nicht mehr auf (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Animierte Bilder:** Ein Dateifeld nimmt genau eine Datei. Zum Zusammensetzen gibt es darum vier Felder oder ein ZIP mit
  beliebig vielen Bildern, die Reihenfolge steht als Text (`1:400 2`) (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Morsecode in Bildern:** Welche Bilder leuchten, errät das Tool auch bei mehr als zwei Bildern; seltene zählen nicht.
  Eigene Bilder sind freiwillig, und nach dem Text folgt eine Pause (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Dreiecksgeometrie:** Drei beliebige Angaben aus Seiten und Winkeln genügen, statt sechs fester Arten. Ergeben sie
  zwei Dreiecke, zeigt das Tool beide. X14, X17, X18 und X22 sind berichtigt und wie alle Punkte über ihre geometrische
  Bedeutung geprüft (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Tafeln der Elemente:** Ein Tipp auf ein Element zeigt seine Daten auf derselben Seite statt in einem zweiten Tool
  (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Länderflaggen:** Das Tool zeigte dieselben Bilder wie die Symboltabelle „Flaggen (Länder)“. Seine alten IDs führen
  jetzt dorthin (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Buchstabenwerte:** Das Ergebnis nennt nur die Werte, die Summe steht in den Tabellen darunter. Statt die Buchstaben
  einzeln zu bearbeiten, schreibt man das eigene Alphabet als Text und kann es speichern. Bei Griechisch mit Akzenten
  sprang die alte App von 27 auf 29; Χ, Ψ, Ω und Ώ haben jetzt die Werte 28 bis 31 (Vorschlag von Claude).
- **Logikrätsel-Helfer:** Höchstens 10 Kategorien und 15 Elemente statt 26 und 99, damit das Raster lesbar bleibt.
  Dateien der alten App lassen sich laden, und neue passen auch dort (Vorschlag von Claude,
  von Thomas (TMZ) am 30.12.2026 gemergt).
- **Sprechtafel der Bundeswehr:** Bleiben beim Erstellen oder Verschlüsseln die Buchstaben am Rand leer, entsteht aus der
  Startzahl eine zufällige Tafel; sie lässt sich speichern und in beiden Tools laden. Beim Prüfen gelten beide Ziffern wie
  in der alten App auch vertauscht (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Gitter:** Höchstens 60 mal 60 statt 100 mal 100 Kästchen, damit man sie antippen kann. Beim Schachbrett steht die
  Reihe 1 unten (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Beschriftung der Richtungen (Vorschlag von Claude):** Wo „Verschlüsseln/Entschlüsseln“ nicht passt, nennt die
  Definition ein anderes Paar (`CodecLabels`), zum Beispiel „Erzeugen/Lesen“ beim QR-Code. In Links und auf dem Server
  heißen die Richtungen weiter `encode` und `decode`.
- **Base-Kodierungen:** Beim Entschlüsseln erkennt das Tool nicht nur Bilder, sondern auch andere Dateien an ihren ersten
  Bytes (ZIP, PDF, Klänge, Cartridges …) und gibt sie als Datei zurück. Unbekannte Bytes bleiben Text (Vorschlag von
  Claude).
- **Verknüpfungen zwischen Tools (Vorschlag von Claude):** Wie in der alten App führt ein Knopf unter dem Ergebnis von den
  UIC-Prüfziffern zur Wagennummer, vom UPC zu „Binärcode zu Bild“ und vom Ersetzungs-Knacker und der
  Buchstabenhäufigkeit zu „Ersetzen“. Neu ist der Knopf auch beim Berechnen der UIC-Prüfziffer.
  In der Sternbilder-Liste und den Elementlisten öffnet ein Tipp auf den Namen das Sternbild oder das Element in seiner
  Tafel (`TableOutput.links`). Von jeder Symboltabelle führt ein Knopf zu „Symbole im Bild ersetzen“, die Tabelle ist
  dort schon gewählt.
- **Kurze Plus Codes (Vorschlag von Claude):** Neues Tool `coords_shortpluscode`, die alte App meldete nur „Kurzformat
  wird nicht unterstützt“. Es ergänzt und kürzt Plus Codes mit einem Ort in der Nähe, nach denselben Regeln und
  Testdaten wie Google. Nur an der Datumsgrenze kürzt es auch, wo Google es nicht tut. Ortsnamen kennt es nicht.
- **Tauschknopf und Hinweis bei zu kurzem Schlüssel (Vorschlag von Claude):** Beim Polybios-Quadrat und im
  Einheiten-Umrechner tauscht ein Knopf zwei Felder wie in der alten App (`FieldSpec.swapWith`). One-Time-Pad und die
  Codetafeln der DDR sagen, wenn der Schlüssel kürzer als der Text ist (`TextOutput.noticeKey`). Der Hinweis gehört nicht
  zum kopierten Text; auf dem Server steht er als `notice`.
- **Aufwendige reguläre Ausdrücke (Vorschlag von Claude):** Ausdrücke wie `(a+)+$` können die App einfrieren, denn
  `RegExp` lässt sich nicht abbrechen. Das Tool probiert die Suche darum vorher mit einem eigenen, abbrechbaren Zähler
  durch und lehnt sie ab 20 Millionen Schritten ab (`regex/logic/effort.dart`). Häufige Tippfehler im Ausdruck
  erklärt es in der Sprache der App.
- **Treffer im Text (Vorschlag von Claude):** Der reguläre Ausdruck und die Suche nach Zahlwörtern zeigen den Text noch
  einmal mit hervorgehobenen Treffern (`TextOutput.marked`). Treffer sind fett auf farbigem Grund, zwei Töne im Wechsel.
  Die alte App färbte Zahlwörter nach ihrem Wert; hier steht der Wert nur in der Tabelle darunter. Der Text lässt sich
  dort nicht kopieren, weil er die Eingabe ist; auf dem Server stehen die Stellen als `marks`.
- **Unpassende Felder ausblenden (Vorschlag von Claude):** Ein Feld kann in der Definition eine Bedingung haben
  (`FieldSpec.when`), zum Beispiel die Masse in der Ballistik nur mit Luftwiderstand. Die App zeigt es sonst nicht und
  lässt es beim Rechnen und in Links weg; sein Wert bleibt im Formular (FW-6). `show_when_test.dart` prüft für jedes
  solche Feld, dass es ausgeblendet keinen Einfluss auf das Ergebnis hat.
- **Tasten unter dem Eingabefeld (Vorschlag von Claude):** Morse, TomTom, Slash & Pipe, Abaddon, Decabit, DTMF und WASD
  zeigen beim Entschlüsseln Tasten für ihre Zeichen (UI-406). Welche es sind, liefert das Tool als Daten (`HasKeyPad`).
  DTMF hat acht Tasten für die Frequenzen statt zweier Auswahllisten.
- **Eigener Standort an Koordinatenfeldern (Vorschlag von Claude):** Der Knopf übernimmt eine Messung sofort, wenn sie auf
  20 m genau ist, sonst nach zehn Sekunden die beste. Das Format des Feldes bleibt. Die alte App nahm immer die erste
  Messung.
- **Töne bei DTMF und MIDI (Vorschlag von Claude):** Beide Tools berechnen ihre Töne als WAV-Datei, die sich auch
  speichern lässt. DTMF spielt bis zu 200 Tasten mit je 160 ms und 80 ms Pause. „MIDI-Definitionen“ spielt eine einzelne
  Note als angeschlagene Saite. Lautstärke und Instrument lassen sich nicht wählen; die Klangdatei der alten App enthält
  ohnehin nur einen Flügel.
- **MIDI-Verschlüsselung:** Das mittlere C steht im Notenblatt auf der Hilfslinie zwischen den Systemen; in der alten App
  standen alle Noten eine Oktave höher (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Wellenform:** Morsezeichen erkennt das Tool an der Lautstärke über die Zeit statt am einzelnen Messwert und bestimmt
  Schwelle und Tempo selbst. In 189 künstlichen Tönen las die alte App 17 richtig, die neue alle. Einstellen lassen sich
  Schwelle und Punktlänge; Glättung, Mindestlänge und Toleranz entfallen (Vorschlag von Claude, von
  Thomas (TMZ) am 30.12.2026 gemergt). MP3, OGG, FLAC und M4A entpackt das Gerät vor dem Lauf, bis zehn Minuten Länge; der
  Server liest nur WAV. Abtastrate und Bitrate stehen dann nicht im Ergebnis, weil sie vom Gerät kämen (Vorschlag von
  Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Suche mit Beispieltext:** Ohne Auswahl zeigt das Tool alle Symboltabellen, immer zwanzig auf einmal. Darum entfällt die
  Rückfrage bei mehr als 50 Tabellen (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Symbole im Bild ersetzen:** Das Tool vergleicht 16 Helligkeitsstufen je Kästchen und das Seitenverhältnis statt nur
  hell und dunkel, und in einer Symboltabelle jedes Zeichen für sich. In 62 Testbildern las die alte App 308 von 744
  Zeichen richtig, die neue 515, in keinem Bild weniger. Die Symboltabelle sucht es von selbst und nennt die fünf besten.
  Der Kontrast gilt nur noch für das Bild. Die Symbolgröße mit Plus und Minus heißt jetzt „Lücke“ in Prozent der
  Zeichenbreite. Zeilen des Bildes bleiben Zeilen, ein unbekanntes Zeichen ist ein `?` (Vorschlag von Claude, von
  Thomas (TMZ) am 30.12.2026 gemergt).
- **Formelrechner:** Text außerhalb der Klammern behält seine Schreibweise. Klammern in Texten (`bww("A(B")`) stören nicht,
  Werte mit `:` oder `×` rechnen wie in Klammern, und unendliche Ergebnisse gelten als nicht berechenbar. Bei mehreren
  Werten zählen und erscheinen nur die, die in der Formel vorkommen, auch über Verweise wie `{1}`. Gespeicherte Gruppen
  der alten App kommen über Export und Import herüber (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Multi-Decoder:** Er zeigt nur Ergebnisse, die etwas sagen: Base-Codes nur als gültiges UTF-8 oder als Bild,
  Koordinaten nur im Gebiet des Formats, nie eine Reihe aus lauter `□`, nie den unveränderten Text. Beghilos liest auch
  Ziffern als Buchstaben. Beim Polybios-Quadrat ist der Schlüssel wie bisher die Beschriftung der Zeilen und Spalten
  (`ADFGX`); ohne Schlüssel gilt `12345`. Koordinaten stehen im Format und mit dem Ellipsoid der Einstellungen. Programme
  enden nach 200.000 Schritten. Die eigene Auswahl der alten App wird beim Update übernommen (Vorschlag von Claude, von
  Thomas (TMZ) am 30.12.2026 gemergt).
- **QR-Code:** Der helle Rand ist wie in der Norm vier Felder breit statt zwei. Zu langer Text ist ein Fehler und wird
  nicht mehr gekürzt. Gelesen werden auch Aztec, Data Matrix, PDF417 und Strichcodes, mehrere Codes im Bild, wenn es
  QR-Codes oder Strichcodes sind. Alles läuft auf dem Gerät (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026
  gemergt).
- **JAB Code:** Text steht mit einem Byte je Zeichen im Code, wie bisher; das Eurozeichen hat den eigenen Platz des
  Verfahrens, und Text mit anderen Zeichen steht als UTF-8 darin. Fehlen Teile eines Codes aus mehreren Symbolen,
  erscheint der lesbare Teil als „unvollständig“ (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt).
- **Kartenansicht (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt):** Das Tool zeigt Punkte und Linien als Listen; die Karte
  öffnet sich erst auf Knopfdruck und lädt erst dann Kacheln. Eine Karte aus einem Link überschreibt die gespeicherte
  nicht, man kann sie speichern, hinzufügen oder verwerfen. Das JSON ist das der alten App. GPX und KML kennen keine
  Kreise; sie stehen als Linie in der Datei und werden beim Öffnen wieder erkannt. Neue Punkte wechseln durch fünf feste
  Farben statt zufälliger. Es fehlen: Satellitenbild (Mapbox-Token), wählbares Symbol für die eigene Position, „Ergebnis
  zur Karte“ aus anderen Tools und die Übernahme der gespeicherten Karte aus der alten App (bis dahin: dort als JSON
  speichern, hier öffnen).
- **GCWizard Script (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt):** Das Skript läuft in einem Zug (RUN-006). Fehlt ein Wert
  für `INPUT`, nennt das Ergebnis die Frage; die Antwort kommt in das Feld „Werte für INPUT“ und das Skript läuft von vorn.
  Die Angaben für Eingabe, Datei, Startposition, Zeit und Zufall zeigt die Seite nur, wenn das Skript sie benutzt. Die
  Startzahl hat hier einen Startwert, weil die meisten Skripte nicht würfeln; sonst trägt die Seite eine neue ein.
  Grafiken sind Zeichnungen statt Bilder, `BEEP` und `SLEEP` ergeben eine Tondatei. Ein Lauf endet nach 30 Millionen
  Anweisungen oder 100.000 Zeichen Ausgabe. Gegenüber der alten App berichtigt: Text hinter `THEN` zählt; Vergleiche mit
  `<` und `>` gehen auch mit Text; `ROT13` und `ROT18` verschieben um 13 statt 5; `ROUND`, `FLOATTOBINARY`, `WHILE`,
  `UNTIL` und `ELSEIF` nehmen auch ganze Zahlen; `FOR` läuft nicht, wenn das Ziel in der falschen Richtung liegt, und
  `STEP 0` ist ein Fehler; `CONTINUE` in `WHILE` beendet die Schleife nicht; geöffnete Dateien behalten ihr letztes Byte;
  Grafiken beginnen mit Schwarz statt mit Weiß auf Weiß; `DATA` lässt Text in Anführungszeichen, wie er ist. Nach einem
  Fehler bleibt nur die Ausgabe davor stehen, kein Ersatzwert. Es fehlen: die Nachfrage beim Verlassen
  (der Tab behält das Skript) und das Weiterlaufen nach `INPUT` ohne Neuanfang.
- **Wherigo-Cartridge (Vorschlag von Claude, von Thomas (TMZ) am 30.12.2026 gemergt):** Ein eigener Leser versteht den Lua-Code
  (`gcw_core/lib/domain/lua/`), statt wie die alte App Zeile für Zeile nach Mustern zu suchen. Der Code selbst kommt aus
  der Portierung von unluac. Statt des Expertenmodus gibt es den Schalter „Technische Angaben“. Listen haben eine Suche
  und sind auf der ganzen Seite zu sehen. Karte und Export der Koordinaten übernimmt das Werkzeug „Kartenansicht“, den
  Bytecode zeigt „Hex-Ansicht“. Gegenüber der alten App berichtigt: Antworten stehen auch dann bei der richtigen Frage,
  wenn sie im Code anders sortiert sind; alle Meldungen einer Folge und Texte mit Sonderzeichen erscheinen; Uhrzeiten mit
  12 AM und PM, das Erstellungsdatum (es zählt ab dem 10.02.2004) und die Spieler-ID stimmen; der Startpunkt wird
  gelesen; `&lt;`, `&gt;` und `&amp;` zählen bei Earwigo in
  `WWB_deobf` als ein Zeichen, nicht in `gsub_wig`. Ist der Lua-Code beschädigt,
  bleiben Kopfdaten und Medien. Bilder und Töne liest die Seite aus der gewählten Datei, sie fehlen also nach einem
  Neustart. Töne spielt die Seite erst auf Tippen ab.

Noch zu prüfen:

- **Symboltabelle Braille (Euro):** Das Bild zum kleinen `e` zeigt `135`, das ist `o`; richtig ist `15`. Das Bild zum
  geschützten Leerzeichen zeigt `368`, bei liblouis ist das der weiche Trennstrich.
- **Predator:** `d` und `B`, `s` und `y` sowie `t` und `C` teilen sich je ein Zeichen, auch in der Symboltabelle. Ob das
  am Film oder an der Tabelle liegt, ist offen.
- **Symboltabelle Preußischer Telegraf:** Die Buchstaben sind gegenüber dem Tool gespiegelt, die Ziffern nicht. Das Tool
  folgt der üblichen Zählung (rechts 1 bis 3, links 4 bis 6). Vermutlich zeigen die Bilder die Rückseite des Mastes.
- **Symboltabelle Chappe (Buchstaben):** Beim K fehlt der untere Flügel, darum gleicht es der 4.
- **Foy-Breguet:** A und W sowie S und Z teilen sich ein Zeichen, auch in der Symboltabelle. Eine Quelle fehlt.
- **Edelcrantz 1808:** Viele Wörter haben å oder o, wo ä oder ö stehen müsste. Sie sind unverändert übernommen.
- **Murray nach Fischer:** `Ö` und `Ü` sind im Tool gegenüber den Bildern der Symboltabellen vertauscht. Die Vorlagen ließen
  sich nicht als Bild lesen; das Tool folgt der alten App.
- **Murray, Geocaching Toolbox 2:** Beim `I` war eine Klappe doppelt genannt. 1, 3, 5, 6 ist aus der Reihe erschlossen.
- **Reverse Wherigo (day1976):** Die letzte Stelle von Breite und Länge wiederholt die vorletzte. So machen es beide Apps
  und die Beispiele in den Tests, der Ort weicht dadurch bis zu 40 m ab. Es fehlt ein echter Code zum Vergleich.
- **ED50:** Für die Verschiebung (−102, −102, −129) gibt es in der EPSG-Datenbank keinen Eintrag mit genau diesen Werten.
  Mit den berichtigten Drehwinkeln liegt das Ergebnis 1 bis 6 m neben EPSG 1133, vorher 13 bis 18 m.
- **Tastaturen Dvorak Typ I und Ristome:** Für beide fehlt eine Quelle mit allen Tasten. Bei Typ I ist die unterste Reihe
  gegenüber der alten App um eine Taste nach rechts gerückt, weil j bis z nur so wie bei Dvorak und Typ II liegen, und auf
  der Taste neben der Eingabetaste stehen bei den Varianten 2 und 3 wie bei Variante 1 „-“ und „_“.
- **UIC-Reisezugwagen:** Bei den Gattungen 17, 28 und 38 nennt die alte App höchstens 7 oder 8 Abteile, die Tabelle der
  Europäischen Eisenbahnagentur mindestens. Einen Lesefehler beim Auslesen der PDF kann ich nicht ausschließen.
- **Wheatstone-Cooke-Telegraph, zwei Nadeln:** C und D sind vielleicht vertauscht. In der Symboltabelle
  `cookewheatstone_2` hat C dieselbe Form wie L und U, und D dieselbe wie M und V; in der Codetabelle
  (`gauss_weber_telegraph/codes.dart`) ist es umgekehrt. Es fehlt eine Quelle, die das entscheidet.
- **Fernschreiber:** In den Tabellen der alten App teilen sich bei Murray „(“ und „)“ den Code 30, bei ITA-2 (1929) liegt P
  auf 24 statt 31, und beim Teletypesetter fehlen die Ziffern 1 und 3. Quellen dafür fehlen; die Stellen sind in
  `gcw_core/lib/domain/teletypewriter/codes.dart` vermerkt.
- **BCD, Gray-Excess:** Ab der 3 weicht die Tabelle beider Apps vom Gray-Code der um 3 erhöhten Ziffer ab (3 wäre
  `0101`, die Apps nennen `0100`). Zwischen 2 und 3 ändern sich dadurch zwei Stellen, was ein Gray-Code vermeiden soll.
  Eine Quelle für die Tabelle fehlt.
- **Blutalkohol nach Eicker:** Das Körperwasser nimmt hier mit dem Alter ab (− 0,07 je Jahr), die alte App rechnete mit
  +. Dafür spricht, dass die Formel nur so bei 33 Jahren mit Watson übereinstimmt; eine Quelle mit der Formel fehlt.
- **Feuchtkugeltemperatur:** Der Hinweis ab 25 °C klingt strenger als der ab 27 °C. Vielleicht sind beide vertauscht.
- **UFI, Belgien:** Beide Apps nehmen nur Umsatzsteuer-IDs mit 0 am Anfang an, wie auch andere Umsetzungen des
  ECHA-Handbuchs. Neuere belgische IDs beginnen mit 1. Das Handbuch selbst war nicht abrufbar.
- **Siedepunkte von Silicium und Nickel:** Beide Apps nennen 2355 °C und 2730 °C, neuere Tabellen (CRC) 3265 °C und
  2913 °C. Welche Werte gelten sollen, ist offen.
- **Enigma D:** Das Crypto Museum nennt für alle drei Walzen den Übertrag Z, beide Apps benutzen wie bei der K die
  Überträge Y, E und N. Für die Modelle D, K, T und G fehlt ein echter Funkspruch zum Vergleich.
- **Beatnik:** Rücksprünge zählen beide Apps ab dem Befehl. Ein Beispiel auf esolangs.org („Infinite loop“) geht nur auf,
  wenn man ab der Zahl dahinter zählt, andere Beispiele gehen mit der jetzigen Zählung auf.
- **Wigwag:** Die alte App datiert den Code mit zwei Zeichen auf 1856 und den mit drei Zeichen auf 1860. Wikipedia nennt
  den ersten „General Service Code“ von 1864 und einen Code mit drei Zeichen von 1872.
- **Französische Buchstabiertafeln:** In den Tafeln für Belgien, die Schweiz und Québec fehlen die Wörter für V und Y.

## Entscheidungen zur Seite „Über GC Wizard“

Die Spezifikation (APP-171) nennt beide Punkte nicht. Thomas (TMZ) hat am 28.12.2026 entschieden, sie aus der alten App
zu übernehmen:

- **Team und Danksagungen** stehen auf der Seite `/about`. Neue Namen kommen in `gcw_app/lib/src/about_credits.dart`.
- **Der Satz „Nicht für Nazis, Rassisten und Faschisten!“** steht ebenfalls dort, wie bisher zwischen zwei
  Regenbogenflaggen (Text `about.not_for_nazis`).

## Was aus dem Prototyp noch fehlt

Teilen über das System, iOS (samt Universal Links).

Die Tools aus dem Prototyp sind mit der alten App abgeglichen. Vier davon hatten dort kein Gegenstück und sind entfernt:
`divide`, `slow_counter`, `checker_image` und `flag_lookup` (Thomas (TMZ), 30.12.2026). Wo kein echtes Tool eine Fähigkeit
des Rahmens zeigt (Teilergebnisse, Symboltabelle ohne Bilder), bringen die Tests ein eigenes kleines Tool mit.
