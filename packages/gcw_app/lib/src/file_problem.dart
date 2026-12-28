/// Meldung, wenn eine Datei nicht gelesen oder geschrieben werden konnte (Q1).
library;

import 'package:material_ui/material_ui.dart';

/// Zeigt [message] kurz an. Der Fehler selbst geht an den globalen Abfang; dem
/// Nutzer sagt sein Wortlaut nichts.
void reportFileProblem(
  BuildContext context,
  String message,
  Object error,
  StackTrace stack,
) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'gcw_app files',
      context: ErrorDescription('beim Lesen oder Schreiben einer Datei'),
    ),
  );
  ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(message)));
}
