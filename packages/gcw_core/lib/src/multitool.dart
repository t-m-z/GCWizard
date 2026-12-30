/// Vertrag des Erweiterungspunkts „Multitool-Decoder“ (TOOL-020, EXT-016,
/// EXT-027/028/035/037).
///
/// Welche Decoder es gibt, steht als Daten in `multi_tool/members_data.dart`:
/// ID, Textschlüssel, Einstellungen mit Startwert und die Einträge der
/// Standardauswahl. Die Funktionen hängen in `multi_tool/members.dart` an
/// derselben ID. Ein Test hält beide Seiten gleich
/// (`members_consistency_test.dart`).
library;

import 'dart:async';

import 'ellipsoid.dart';
import 'fields.dart';
import 'output.dart';
import 'run_contract.dart';

/// Braucht ein Decoder das gemeinsame Schlüsselfeld?
enum DecoderKey {
  /// Rechnet nur, solange das Feld leer ist.
  none,

  /// Rechnet mit und ohne Schlüssel, zum Beispiel mit der Eingabe eines
  /// Programms.
  optional,

  /// Rechnet nur mit Schlüssel.
  required,
}

/// Ein Decoder als Daten.
final class MultiToolMember {
  const MultiToolMember(
    this.choice, {
    this.key = DecoderKey.none,
    this.options = const [],
    this.presets = const [{}],
  });

  final Choice choice;
  final DecoderKey key;

  /// Einstellungen: `ChoiceFieldKind` oder `IntegerFieldKind`, immer mit
  /// Startwert.
  final List<FieldSpec> options;

  /// Einträge in der Standardauswahl, je mit den Werten, die vom Startwert
  /// abweichen.
  final List<Map<String, Object>> presets;

  String get id => choice.id;

  /// Alle Einstellungen, was in [values] fehlt mit seinem Startwert.
  Map<String, Object> complete(Map<String, Object> values) => {
    for (final option in options)
      option.id: values[option.id] ?? option.defaultValue!,
  };
}

/// Eine Zeile der Auswahl: ein Decoder mit seinen Einstellungen. Derselbe
/// Decoder darf mehrmals vorkommen (EXT-029).
final class MultiToolInstance {
  MultiToolInstance(this.member, [Map<String, Object> values = const {}])
    : values = member.complete(values);

  final MultiToolMember member;
  final Map<String, Object> values;

  /// Titel mit den Einstellungen in Klammern, zum Beispiel `Base (Base32)`.
  String title(String Function(String key) translate) {
    final details = [
      for (final option in member.options)
        switch (option.kind) {
          ChoiceFieldKind(:final options) => translate(
            options
                .firstWhere((choice) => choice.id == values[option.id])
                .labelKey,
          ),
          _ => '${values[option.id]}',
        },
    ];
    final name = translate(member.choice.labelKey);
    return details.isEmpty ? name : '$name (${details.join(', ')})';
  }

  /// So steht der Eintrag im Feld `decoders`: `base base=base32`. Startwerte
  /// stehen mit dabei, damit ein Link sie überlebt, wenn sie sich ändern.
  @override
  String toString() => [
    member.id,
    for (final MapEntry(:key, :value) in values.entries) '$key=$value',
  ].join(' ');

  /// Liest eine Zeile; `null`, wenn es den Decoder, eine Einstellung oder ihren
  /// Wert nicht gibt.
  static MultiToolInstance? read(String line, List<MultiToolMember> members) {
    final [id, ...parts] = line.trim().split(RegExp(r'\s+'));
    final member = members.where((member) => member.id == id).firstOrNull;
    if (member == null) return null;
    final values = <String, Object>{};
    for (final part in parts) {
      final split = part.indexOf('=');
      if (split < 0) return null;
      final option = member.options
          .where((option) => option.id == part.substring(0, split))
          .firstOrNull;
      final text = part.substring(split + 1);
      final value = switch (option?.kind) {
        ChoiceFieldKind(:final options)
            when options.any((choice) => choice.id == text) =>
          text,
        IntegerFieldKind(:final min, :final max) => switch (int.tryParse(
          text,
        )) {
          final number?
              when number >= (min ?? number) && number <= (max ?? number) =>
            number,
          _ => null,
        },
        _ => null,
      };
      if (value == null) return null;
      values[option!.id] = value;
    }
    return MultiToolInstance(member, values);
  }
}

/// Was ein Decoder bekommt.
final class DecoderCall {
  const DecoderCall(
    this.input,
    this.key,
    this._values,
    this.ctx, {
    this.ellipsoid = Ellipsoid.wgs84,
  });

  final String input;
  final String key;
  final Map<String, Object> _values;
  final RunContext ctx;
  final Ellipsoid ellipsoid;

  String choice(String option) => _values[option]! as String;
  int integer(String option) => _values[option]! as int;
}

/// Funktionstyp eines Decoders. `null` oder ein leerer Text heißt: Die Eingabe
/// passt nicht, der Decoder kommt im Ergebnis nicht vor.
typedef Decoder = FutureOr<ToolOutput?> Function(DecoderCall call);

/// Die Standardauswahl, in der Reihenfolge der Daten.
List<MultiToolInstance> standardInstances(List<MultiToolMember> members) => [
  for (final member in members)
    for (final values in member.presets) MultiToolInstance(member, values),
];
