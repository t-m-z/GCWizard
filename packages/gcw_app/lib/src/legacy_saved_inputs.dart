/// Sammlungen der alten App, die heute gespeicherte Eingaben sind: eigene
/// Alphabete, Zufallslisten und Formeln der variablen Koordinate.
library;

import 'package:gcw_core/gcw_core.dart';

import 'legacy_records.dart';
import 'saved_inputs.dart';

/// Übernimmt alle drei Sammlungen; liefert die Zahl der neuen Sätze.
Future<int> importLegacySavedInputs(
  KeyValueStore storage,
  List<ToolDefinition> tools,
  Map<String, Object?> old,
) async {
  var added = 0;
  for (final (alias, items) in [
    ('alphabetvalues', _alphabets(old['alphabetvalues_custom_alphabets'])),
    ('randomizer_lists', _lists(old['randomizer_lists'])),
    (
      'coords_variablecoordinate',
      _formulas(old['coord_variablecoordinate_formulas']),
    ),
  ]) {
    final sets = [...items];
    final tool = resolveTool(tools, alias)?.tool;
    if (sets.isEmpty || tool?.savedInputs == null) continue;
    added += await addSavedInputs(
      savedInputStore(storage, tool!.id, tool.savedInputs!),
      sets,
    );
  }
  return added;
}

/// `{"name", "alphabet": {"Ä": "1,5"}}` → Zeilen `Ä = 1, 5`.
Iterable<SavedInput> _alphabets(Object? value) sync* {
  for (final record in legacyRecords(value)) {
    if (record['alphabet'] case final Map<String, Object?> letters) {
      final text = [
        for (final MapEntry(key: letter, value: numbers) in letters.entries)
          if (letter.trim().isNotEmpty && numbers is String)
            '${letter.trim()} = ${numbers.split(',').join(', ')}',
      ].join('\n');
      if (text.isEmpty) continue;
      yield (name: _name(record, text), values: {'custom_alphabet': text});
    }
  }
}

/// `{"Name": ["eins", "zwei"]}`, alle Listen in einem Objekt.
Iterable<SavedInput> _lists(Object? value) sync* {
  if (legacyJson(value) case final Map<String, Object?> lists) {
    for (final MapEntry(key: name, value: items) in lists.entries) {
      final text = legacyList(items).whereType<String>().join('\n');
      if (name.trim().isEmpty || text.isEmpty) continue;
      yield (name: name.trim(), values: {'items': text});
    }
  }
}

Iterable<SavedInput> _formulas(Object? value) sync* {
  for (final record in legacyRecords(value)) {
    final formula = record['formula'];
    if (formula is! String || formula.trim().isEmpty) continue;
    final projection = switch (record['projection']) {
      final Map<String, Object?> data => data,
      _ => const <String, Object?>{},
    };
    String text(String key) => switch (projection[key]) {
      final String value => value,
      _ => '',
    };
    yield (
      name: _name(record, formula),
      values: {
        'coordinate': formula,
        'variables': [
          for (final item in legacyList(record['values']))
            if (item case {'key': final String key, 'value': final String value}
                when key.trim().isNotEmpty)
              '${key.trim()} = $value',
        ].join('\n'),
        'bearing': text('bearing'),
        'distance': text('distance'),
        'unit': _units[text('distanceUnit')] ?? 'meter',
        'reverse': projection['reverse'] == true,
      },
    );
  }
}

/// Namenlose Sätze heißen nach ihrem Inhalt.
String _name(Map<String, Object?> record, String content) {
  if (record['name'] case final String name when name.trim().isNotEmpty) {
    return name.trim();
  }
  final line = content.trim().replaceAll('\n', '; ');
  return line.length > 40 ? '${line.substring(0, 40)}…' : line;
}

/// Alte Namen der Längeneinheiten.
final _units = {
  for (final (old, unit) in [
    ('m', 'meter'),
    ('km', 'kilometer'),
    ('cm', 'centimeter'),
    ('mi', 'mile'),
    ('nm', 'nautical_mile'),
    ('in', 'inch'),
    ('ft', 'foot'),
    ('yd', 'yard'),
    ('ussurveyft', 'us_survey_foot'),
    ('ly', 'light_year'),
    ('au', 'astronomical_unit'),
    ('pc', 'parsec'),
    ('lar', 'lar'),
    ('rangar', 'rangar'),
    ('cablelength_imp', 'cable_length_imperial'),
    ('cablelength_us', 'cable_length_us'),
    ('cablelength_gb', 'cable_length_gb'),
    ('fathom', 'fathom'),
    ('klafter', 'klafter'),
    ('furlong', 'furlong'),
    ('chain', 'chain'),
    ('rod', 'rod'),
    ('link', 'link'),
    ('potrzebie', 'potrzebie'),
    ('farshimmelt', 'farshimmelt_potrzebie'),
    ('furshlugginer', 'furshlugginer_potrzebie'),
    ('smoot', 'smoot'),
    ('roman_pes', 'pes'),
    ('roman_digitus', 'digitus'),
    ('roman_palmus', 'palmus'),
    ('roman_cubitus', 'cubitus'),
    ('roman_gradus', 'gradus'),
    ('roman_passsus', 'passus'),
    ('roman_pertica', 'pertica'),
    ('roman_actus', 'actus'),
    ('roman_stadium', 'stadium'),
    ('roman_millepassus', 'mille_passus'),
    ('roman_leuga', 'leuga'),
  ])
    'common_unit_length_${old}_name': unit,
};
