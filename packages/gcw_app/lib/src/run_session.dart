/// Baut die Lauf-Sitzung eines Tabs (ADR-0044, RUN-011).
///
/// Die Sitzung gehört dem **Tab** (`TabsController`), nicht dem Widget: Ein
/// Tab-Wechsel zerstört die Tool-Seite, aber nicht den Lauf. Nur das Schließen
/// des Tabs entsorgt die Sitzung und bricht damit ab (RUN-016/017).
library;

import 'package:gcw_core/gcw_core.dart';

import 'services.dart';

/// Erzeugt eine Sitzung für [entry]. Betriebsart und Zeitlimit kommen aus der
/// Definition, Assets aus den Diensten; mehr braucht der Kern nicht.
ToolSession createToolSession(AppServices services, ToolEntry entry) =>
    ToolSession(
      (values, ctx) async* {
        yield* entry.runValues(
          await decodeSounds(entry.definition, values, services.decodeSound),
          ctx,
        );
      },
      runMode: entry.definition.runMode,
      controller: RunController(
        assets: services.assets,
        catalogs: catalogs,
        timeLimit: entry.timeLimit,
      ),
    );
