/// Öffentliche Oberfläche des Kerns (TOOL-036).
///
/// Exportiert werden **Verträge, Ports, Erweiterungspunkt-Typen und die
/// generierten Listen** – nicht die Modelle und Tools einzelner Ordner. Ein neues
/// Tool ändert diese Datei deshalb nie.
///
/// Für Einsteiger: `export` macht die Namen einer anderen Datei für jeden
/// verfügbar, der `package:gcw_core/gcw_core.dart` importiert. Die App und der
/// Server importieren nur diese eine Datei.
library;

// Verträge
export 'src/board_input.dart';
export 'src/display_input.dart';
export 'src/fields.dart';
export 'src/files.dart';
export 'src/key_pad.dart';
export 'src/map_scene.dart';
export 'src/navigation.dart';
export 'src/output.dart';
export 'src/qr.dart';
export 'src/painter_scene.dart';
export 'src/run_contract.dart';
export 'src/result.dart';
export 'src/tool.dart';
export 'src/tool_aliases.dart';
export 'src/tool_search.dart';
export 'src/search_text.dart';
export 'src/categories.dart';
export 'src/groups.dart';

// Ports (Schnittstellen zur Plattform, umgesetzt in App/Server)
export 'src/assets.dart';
export 'src/key_value_store.dart';
export 'src/clipboard.dart';
export 'src/retention.dart';
export 'src/report.dart';
export 'src/picture.dart' show isPicture;
export 'src/sound.dart';
export 'src/source_code.dart';

// Typen der Erweiterungspunkte
export 'src/alphabets.dart';
export 'src/constants.dart';
export 'src/compass.dart';
export 'src/coords.dart';
export 'src/multitool.dart';
export 'src/sequence_family.dart';
export 'src/symbol_table.dart';
export 'src/symbol_table_tool.dart';
export 'src/symbols.dart';
export 'src/units.dart';

// Fachlogik, die eine eigene View braucht (Farbwähler in `colors`, Skript in
// `gcwizard_script`, Karte in `coords_openmap`, Cartridge in `wherigo`)
export 'domain/colors/color_spaces.dart'
    show RgbRounding, colorSpaceById, readColor, readColorNumbers;
export 'domain/colors/colors.dart' show RgbColor;
export 'domain/formulas/formula_rewrites.dart';
export 'domain/gcwizard_script/words.dart';
export 'domain/map_drawing/drawing_import.dart';
export 'domain/map_drawing/scene_drawing.dart';
export 'domain/wherigo/cartridge.dart';
export 'domain/wherigo/cartridge_map.dart';
export 'domain/wherigo/cartridge_media.dart';

// Generierte Listen (ADR-0040: nicht eingecheckt, vom Setup erzeugt) und ihre
// Verdrahtung. `toolEntries` (alle Tools) steht bewusst in `all_tools.dart`.
export 'alphabet_registry.g.dart';
export 'catalogs.dart';
export 'constant_registry.g.dart';
export 'multi_tool_registry.g.dart';
export 'languages.g.dart';
export 'search_index.g.dart';
export 'texts.g.dart';
export 'symbol_tables.g.dart';
export 'tool_summaries.g.dart';
export 'unit_registry.g.dart';
