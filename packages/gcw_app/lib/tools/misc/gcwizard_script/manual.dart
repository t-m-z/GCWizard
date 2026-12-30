/// Verweise ins Handbuch der Skriptsprache.
library;

import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/services.dart' show UrlOpener;

const _root = 'https://blog.gcwizard.net/manual/de/';

/// Textschlüssel und Seite, wie in der alten App.
const _pages = [
  ('examples', 'basic/04-beispiele/'),
  ('variables', 'variablen-und-datentypen/variablen/'),
  ('types', 'variablen-und-datentypen/01-variablen-und-datentypen/'),
  ('operators', '2-operatoren-und-funktionen/operatoren-und-funktionen/'),
  ('commands', '31-befehle/031-gc-wizard-skript-befehle/'),
  (
    'controls',
    '32-kontrollstrukturen/032-gc-wizard-skript-kontrollstrukturen/',
  ),
  ('math', '41-mathematik/041-gc-wizard-skript-mathematische-funktionen/'),
  (
    'text',
    '42-zeichenketten/'
        '042-gc-wizard-skript-funktionen-fur-zeichen-und-zeichenketten/',
  ),
  ('lists', '48-listen/listen/'),
  ('files', 'dateien/ubersicht/'),
  ('date', '43-datum-zeit/043-gc-wizard-skript-datums-zeitfunktionen/'),
  (
    'drawing',
    '44-grafik/044-gc-wizard-skript-funktionen-zum-erstellen-von-grafiken/',
  ),
  (
    'waypoints',
    '45-wegpunktlisten/045-gc-wizard-skript-funktionen-fur-wegpunktlisten/',
  ),
  (
    'coordinates',
    '46-koordinaten/'
        '046-gc-wizard-skript-funktionen-fur-koordinatenberechnungen/',
  ),
];

/// Zeigt die Kapitel und öffnet das gewählte. `false`: Es ging nicht auf.
Future<bool> openManual(
  BuildContext context, {
  required String locale,
  required UrlOpener openUrl,
}) async {
  final page = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ListView(
        key: const ValueKey('gcwizard_script.manual'),
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              tr(locale, 'gcwizard_script.help'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(tr(locale, 'gcwizard_script.help_note')),
          ),
          for (final (name, page) in _pages)
            ListTile(
              key: ValueKey('gcwizard_script.manual_$name'),
              title: Text(tr(locale, 'gcwizard_script.manual_$name')),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => Navigator.of(context).pop(page),
            ),
        ],
      ),
    ),
  );
  return page == null || await openUrl(Uri.parse('$_root$page'));
}
