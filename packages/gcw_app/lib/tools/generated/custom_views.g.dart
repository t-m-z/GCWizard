// GENERIERT von tool/gen.dart – nicht bearbeiten (ADR-0040).
// Views und Maler der Tools: je Datei ein `deferred`-Import, geladen
// erst beim Öffnen des Tools (NAV-016, P4). Das Start-Bundle enthält
// keinen View-Code.
// ignore_for_file: unused_import
import '../../src/views/symbol_painter.dart';
import '../../src/views/tool_view.dart';
import '../jobs/slow_counter/view.dart' deferred as v0;
import '../math/divide/view.dart' deferred as v1;
import '../science/colors/view.dart' deferred as v2;
import '../symbol_tables/color_honey/painter.dart' deferred as p3;
import '../symbol_tables/color_tokki/painter.dart' deferred as p4;
import '../symbol_tables/puzzle/painter.dart' deferred as p5;
import '../symbol_tables/stippelcode/painter.dart' deferred as p6;
import '../symbol_tables/tenctonese_cursive/painter.dart' deferred as p7;
import '../symbols/flag_lookup/painter.dart' deferred as p8;

/// Tool-IDs mit eigener View.
const Set<String> customViewIds = {'slow_counter', 'divide', 'colors'};

/// Lädt das Modul der View eines Tools und liefert die View.
Future<ToolViewBuilder> loadCustomViewModule(String id) async {
  switch (id) {
    case 'slow_counter':
      await v0.loadLibrary();
      return v0.createView();
    case 'divide':
      await v1.loadLibrary();
      return v1.createView();
    case 'colors':
      await v2.loadLibrary();
      return v2.createView();
  }
  throw ArgumentError.value(id, 'id', 'keine View');
}

/// Tool-IDs mit Symbol-Maler.
const Set<String> symbolPainterIds = {
  'symboltables_color_honey',
  'symboltables_color_tokki',
  'symboltables_puzzle',
  'symboltables_stippelcode',
  'symboltables_tenctonese_cursive',
  'flag_lookup',
};

/// Lädt das Modul des Malers eines Tools und liefert den Maler.
Future<SymbolPainterBuilder> loadSymbolPainterModule(String id) async {
  switch (id) {
    case 'symboltables_color_honey':
      await p3.loadLibrary();
      return p3.createPainter();
    case 'symboltables_color_tokki':
      await p4.loadLibrary();
      return p4.createPainter();
    case 'symboltables_puzzle':
      await p5.loadLibrary();
      return p5.createPainter();
    case 'symboltables_stippelcode':
      await p6.loadLibrary();
      return p6.createPainter();
    case 'symboltables_tenctonese_cursive':
      await p7.loadLibrary();
      return p7.createPainter();
    case 'flag_lookup':
      await p8.loadLibrary();
      return p8.createPainter();
  }
  throw ArgumentError.value(id, 'id', 'kein Maler');
}
