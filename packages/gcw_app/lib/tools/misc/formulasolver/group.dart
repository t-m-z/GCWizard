/// Eine Formelgruppe zum Bearbeiten. Die Form im Feld `input`, im Speicher und
/// beim Export ist dieselbe und passt zur alten App; der Kern liest sie in
/// `domain/formulas/formula_group.dart`.
library;

import 'dart:convert';

import '../../../src/tool_data.dart';

final class Formula {
  Formula(this.text, {this.name = '', this.padMinutes = true});
  String name, text;
  bool padMinutes;
}

final class Value {
  Value(this.name, this.text, {this.range = false});
  String name, text;
  bool range;
}

final class Group {
  Group(this.name, {this.id}) : formulas = [], values = [];

  /// Nummer in der Liste der gespeicherten Gruppen.
  int? id;
  String name;
  final List<Formula> formulas;
  final List<Value> values;

  /// `null`, wenn [json] keine Gruppe ist.
  static Group? read(String json) {
    try {
      return fromData(jsonDecode(json));
    } on FormatException {
      return null;
    }
  }

  static Group? fromData(Object? data) {
    if (data is! Map<String, Object?>) return null;
    if (data['formulas'] == null && data['values'] == null) return null;
    String text(Map<String, Object?> item, String key) => '${item[key] ?? ''}';
    List<Map<String, Object?>> list(String key) => switch (data[key]) {
      final List<Object?> items => [
        for (final item in items)
          if (item is Map<String, Object?>) item,
      ],
      _ => const [],
    };
    final group = Group(
      text(data, 'name'),
      id: switch (data['id']) {
        final int id => id,
        _ => null,
      },
    );
    for (final item in list('formulas')) {
      group.formulas.add(
        Formula(
          text(item, 'formula'),
          name: text(item, 'name'),
          padMinutes: item['dmmLeadZeros'] != false,
        ),
      );
    }
    for (final item in list('values')) {
      group.values.add(
        Value(
          text(item, 'key'),
          text(item, 'value'),
          range: item['type'] == 'interpolate',
        ),
      );
    }
    return group;
  }

  Map<String, Object?> toData() => {
    'id': ?id,
    'name': name,
    'formulas': [
      for (final (i, formula) in formulas.indexed)
        {
          // Die alte App findet Formeln und Werte nur über ihre Nummern.
          'id': i + 1,
          'formula': formula.text,
          if (formula.name.isNotEmpty) 'name': formula.name,
          if (!formula.padMinutes) 'dmmLeadZeros': false,
        },
    ],
    'values': [
      for (final (i, value) in values.indexed)
        {
          'id': i + 1,
          'key': value.name,
          'value': value.text,
          if (value.range) 'type': 'interpolate',
        },
    ],
  };

  String toJson() => jsonEncode(toData());

  /// Vorschlag für den nächsten Namen: der Buchstabe nach dem letzten.
  String get nextValueName {
    var last = 0x40;
    for (final value in values) {
      final name = value.name.toUpperCase();
      if (RegExp(r'^[A-Z]$').hasMatch(name) && name.codeUnitAt(0) > last) {
        last = name.codeUnitAt(0);
      }
    }
    return last < 0x5A ? String.fromCharCode(last + 1) : '';
  }
}

/// Die gespeicherten Gruppen. Jede Änderung liest erst nach, was ein anderer
/// Tab inzwischen gespeichert hat.
final class GroupLibrary {
  GroupLibrary(this._data);

  final ToolDataStore _data;
  Future<void> _last = Future.value();

  Future<List<Group>> load() async => switch (await _data.read()) {
    final List<Object?> items => [
      for (final item in items) ?Group.fromData(item),
    ],
    null => [],
    _ => throw const FormatException('formulasolver'),
  };

  /// Führt Änderungen nacheinander aus und liefert den neuen Stand.
  Future<List<Group>> _change(void Function(List<Group> groups) change) {
    final result = _last.then((_) async {
      final groups = await load();
      change(groups);
      await _data.write([for (final group in groups) group.toData()]);
      return groups;
    });
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Fügt [group] hinzu und gibt ihr eine freie Nummer und einen freien Namen.
  Future<List<Group>> add(Group group) => _change((groups) {
    final ids = {for (final other in groups) other.id};
    var id = 1;
    while (ids.contains(id)) {
      id++;
    }
    final names = {for (final other in groups) other.name};
    var name = group.name;
    for (var i = 2; name.isNotEmpty && names.contains(name); i++) {
      name = '${group.name} ($i)';
    }
    group
      ..id = id
      ..name = name;
    groups.add(group);
  });

  /// Ersetzt den Stand [before] durch [after]. Steht inzwischen etwas anderes
  /// in der Liste, bleibt das stehen.
  Future<List<Group>> replace(String before, Group after) => _change((groups) {
    final index = groups.indexWhere((group) => group.toJson() == before);
    if (index >= 0) groups[index] = after;
  });

  Future<List<Group>> remove(int id) =>
      _change((groups) => groups.removeWhere((group) => group.id == id));
}
