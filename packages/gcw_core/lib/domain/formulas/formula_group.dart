/// Gruppen von Formeln und ihre Werte (ADR-0016). Die Form ist dieselbe wie in
/// den Links und Exporten der alten App, damit alte Daten lesbar bleiben.
library;

typedef Formula = ({String name, String text, bool padMinutes});

/// Mit [range] steht [text] für mehrere Werte, zum Beispiel `1-3, 7`.
typedef FormulaValue = ({String name, String text, bool range});

typedef FormulaGroup = ({
  String name,
  List<Formula> formulas,
  List<FormulaValue> values,
});

/// Liest eine Gruppe oder liefert `null`. Einzelne kaputte Einträge fehlen.
FormulaGroup? readFormulaGroup(Object? json) {
  if (json is! Map<String, Object?>) return null;
  if (json['formulas'] == null && json['values'] == null) return null;
  List<Map<String, Object?>> list(String key) => switch (json[key]) {
    final List<Object?> items => [
      for (final item in items)
        if (item is Map<String, Object?>) item,
    ],
    _ => const [],
  };
  return (
    name: '${json['name'] ?? ''}',
    formulas: [
      for (final item in list('formulas'))
        (
          name: '${item['name'] ?? ''}',
          text: '${item['formula'] ?? ''}',
          padMinutes: item['dmmLeadZeros'] != false,
        ),
    ],
    values: [
      for (final item in list('values'))
        (
          name: '${item['key'] ?? ''}',
          text: '${item['value'] ?? ''}',
          range: item['type'] == 'interpolate',
        ),
    ],
  );
}

/// Das Gegenstück zu [readFormulaGroup]. Die alte App findet Formeln und Werte
/// nur über ihre Nummern.
Map<String, Object?> writeFormulaGroup(FormulaGroup group) => {
  'name': group.name,
  'formulas': [
    for (final (i, formula) in group.formulas.indexed)
      {
        'id': i + 1,
        'formula': formula.text,
        if (formula.name.isNotEmpty) 'name': formula.name,
        if (!formula.padMinutes) 'dmmLeadZeros': false,
      },
  ],
  'values': [
    for (final (i, value) in group.values.indexed)
      {
        'id': i + 1,
        'key': value.name,
        'value': value.text,
        if (value.range) 'type': 'interpolate',
      },
  ],
};
