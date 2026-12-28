// GENERIERT von tool/gen.dart – nicht bearbeiten (ADR-0040).
// Views und Maler der Tools: je Datei ein `deferred`-Import, geladen
// erst beim Öffnen des Tools (NAV-016, P4). Das Start-Bundle enthält
// keinen View-Code.
// ignore_for_file: unused_import
import '../../src/views/symbol_painter.dart';
import '../../src/views/tool_view.dart';
import '../jobs/slow_counter/view.dart' deferred as v0;
import '../math/divide/view.dart' deferred as v1;
import '../symbols/flag_lookup/painter.dart' deferred as p2;

/// Tool-IDs mit eigener View.
const Set<String> customViewIds = {'slow_counter', 'divide'};

/// Lädt das Modul der View eines Tools und liefert die View.
Future<ToolViewBuilder> loadCustomViewModule(String id) async {
  switch (id) {
    case 'slow_counter':
      await v0.loadLibrary();
      return v0.createView();
    case 'divide':
      await v1.loadLibrary();
      return v1.createView();
  }
  throw ArgumentError.value(id, 'id', 'keine View');
}

/// Tool-IDs mit Symbol-Maler.
const Set<String> symbolPainterIds = {'flag_lookup'};

/// Lädt das Modul des Malers eines Tools und liefert den Maler.
Future<SymbolPainterBuilder> loadSymbolPainterModule(String id) async {
  switch (id) {
    case 'flag_lookup':
      await p2.loadLibrary();
      return p2.createPainter();
  }
  throw ArgumentError.value(id, 'id', 'kein Maler');
}
