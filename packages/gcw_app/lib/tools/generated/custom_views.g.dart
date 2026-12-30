// GENERIERT von tool/gen.dart – nicht bearbeiten (ADR-0040).
// Views und Maler der Tools: je Datei ein `deferred`-Import, geladen
// erst beim Öffnen des Tools (NAV-016, P4). Das Start-Bundle enthält
// keinen View-Code.
// ignore_for_file: unused_import
import '../../src/views/symbol_painter.dart';
import '../../src/views/tool_view.dart';
import '../coords/coords_averaging/view.dart' deferred as v0;
import '../coords/coords_openmap/view.dart' deferred as v1;
import '../crypto/multi_tool/view.dart' deferred as v2;
import '../files/wherigo/view.dart' deferred as v3;
import '../jobs/slow_counter/view.dart' deferred as v4;
import '../math/divide/view.dart' deferred as v5;
import '../misc/formulasolver/view.dart' deferred as v6;
import '../misc/gcwizard_script/view.dart' deferred as v7;
import '../science/colors/view.dart' deferred as v8;
import '../symbols/symbol_replacer/view.dart' deferred as v9;
import '../symbols/symboltablesexamples/view.dart' deferred as v10;
import '../symbol_tables/color_honey/painter.dart' deferred as p11;
import '../symbol_tables/color_tokki/painter.dart' deferred as p12;
import '../symbol_tables/puzzle/painter.dart' deferred as p13;
import '../symbol_tables/stippelcode/painter.dart' deferred as p14;
import '../symbol_tables/tenctonese_cursive/painter.dart' deferred as p15;
import '../symbols/flag_lookup/painter.dart' deferred as p16;

/// Tool-IDs mit eigener View.
const Set<String> customViewIds = {
  'coords_averaging',
  'coords_openmap',
  'multi_tool',
  'wherigo',
  'slow_counter',
  'divide',
  'formulasolver',
  'gcwizard_script',
  'colors',
  'symbol_replacer',
  'symboltablesexamples',
};

/// Lädt das Modul der View eines Tools und liefert die View.
Future<ToolViewBuilder> loadCustomViewModule(String id) async {
  switch (id) {
    case 'coords_averaging':
      await v0.loadLibrary();
      return v0.createView();
    case 'coords_openmap':
      await v1.loadLibrary();
      return v1.createView();
    case 'multi_tool':
      await v2.loadLibrary();
      return v2.createView();
    case 'wherigo':
      await v3.loadLibrary();
      return v3.createView();
    case 'slow_counter':
      await v4.loadLibrary();
      return v4.createView();
    case 'divide':
      await v5.loadLibrary();
      return v5.createView();
    case 'formulasolver':
      await v6.loadLibrary();
      return v6.createView();
    case 'gcwizard_script':
      await v7.loadLibrary();
      return v7.createView();
    case 'colors':
      await v8.loadLibrary();
      return v8.createView();
    case 'symbol_replacer':
      await v9.loadLibrary();
      return v9.createView();
    case 'symboltablesexamples':
      await v10.loadLibrary();
      return v10.createView();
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
      await p11.loadLibrary();
      return p11.createPainter();
    case 'symboltables_color_tokki':
      await p12.loadLibrary();
      return p12.createPainter();
    case 'symboltables_puzzle':
      await p13.loadLibrary();
      return p13.createPainter();
    case 'symboltables_stippelcode':
      await p14.loadLibrary();
      return p14.createPainter();
    case 'symboltables_tenctonese_cursive':
      await p15.loadLibrary();
      return p15.createPainter();
    case 'flag_lookup':
      await p16.loadLibrary();
      return p16.createPainter();
  }
  throw ArgumentError.value(id, 'id', 'kein Maler');
}
