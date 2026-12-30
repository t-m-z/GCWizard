// `ToolForm` ohne Widget-Baum: Startwerte und Umwandlung.
//
// Warum ein eigener Test? Hier entscheidet sich, welche Rohwerte der Kern
// bekommt. Ein Fehler hier sähe in der App aus wie ein Fehler im Tool.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/tool_form.dart';
import 'package:gcw_core/gcw_core.dart';

ToolDefinition _definition(String id) =>
    toolDefinitions.firstWhere((d) => d.id == id);

void main() {
  test('Schalterwert aus einem Link kommt als Text (NAV-003)', () {
    Object? flag(Object? value) => ToolForm(
      _definition('beghilos'),
      initial: {'upside_down': ?value},
    ).picked('upside_down');
    expect(flag('false'), false);
    expect(flag('true'), true);
    expect(flag(false), false);
    expect(flag('vielleicht'), true); // Startwert des Feldes
    expect(flag(null), true);
  });

  test('Startwerte der Definition sind sichtbar gesetzt', () {
    final form = ToolForm(_definition('unit_converter'));
    expect(form.picked('category'), 'length');
    expect(form.picked('from'), 'kilometer');
    expect(form.textController('value').text, '1.0');
  });

  test('Kategorie wechseln setzt abhängige Einheiten zurück', () {
    final definition = _definition('unit_converter');
    final form = ToolForm(definition)
      ..pick(definition.body.fields.first, 'temperature');
    expect(form.picked('from'), 'celsius');
    expect(form.picked('to'), 'celsius');
  });

  test('Komma wird Dezimalpunkt, Unsinn bleibt Text für den Kern', () {
    final form = ToolForm(_definition('quadratic_equation'));
    form.textController('a').text = '1,5';
    form.textController('b').text = 'abc';
    final values = form.values();
    expect(values['a'], 1.5);
    expect(values['b'], 'abc'); // → error_field_type im Kern
  });

  test('leeres Zahlenfeld fehlt → Startwert oder error_field_missing', () {
    final form = ToolForm(_definition('quadratic_equation'));
    form.textController('a').text = '';
    expect(form.values().containsKey('a'), isFalse);
  });

  test('Codec sendet mode, andere Tools nicht (TOOL-041)', () {
    expect(ToolForm(_definition('rotation_rot13')).values()['mode'], 'encode');
    expect(
      ToolForm(_definition('quadratic_equation')).values().containsKey('mode'),
      isFalse,
    );
  });

  test('Standard-Koordinatenformat aus den Einstellungen (D2.1)', () {
    final form = ToolForm(
      _definition('coordinate_format'),
      defaultCoordinateFormat: coordinateFormatByKey('coords_dms'),
    );
    expect(form.values()['format'], 'coords_dms');
  });

  test('Untertyp aus den Einstellungen, auch nach einem Umweg', () {
    final gk = coordinateFormatByKey('coords_gausskrueger')!;
    final form = ToolForm(
      _definition('coordinate_format'),
      defaultCoordinateFormat: gk.withDefaultSubtype('coords_gausskrueger_gk4'),
    );
    expect(form.values()['subtype'], 'coords_gausskrueger_gk4');
    form.setFormat('input', coordinateFormatByKey('coords_dms')!);
    form.setFormat('input', gk);
    expect(form.values()['subtype'], 'coords_gausskrueger_gk4');
    form.setSubtype('input', 'coords_gausskrueger_gk2');
    expect(form.values()['subtype'], 'coords_gausskrueger_gk2');
    expect(gk.withDefaultSubtype('coords_lambert_72'), same(gk));
  });

  test('Längeneinheit der Einstellungen nur in leeren Formularen', () {
    Object? unit(
      String id,
      String field, [
      Map<String, Object?> initial = const {},
    ]) => ToolForm(
      _definition(id),
      initial: initial,
      defaultLengthUnit: 'foot',
    ).values()[field];
    expect(unit('distance_bearing', 'unit', {'member': 'geodetic'}), 'foot');
    expect(unit('distance_bearing', 'unit', {'a': '1 2'}), 'meter');
    expect(unit('distance_bearing', 'unit', {'unit': 'mile'}), 'mile');
    // Zentimeter sind Absicht, andere Größen sind nicht gemeint.
    expect(unit('bloodalcoholcontent', 'height_unit'), 'centimeter');
    expect(unit('triangle_area', 'unit'), isNot('foot'));
  });

  group('Koordinatenfelder', () {
    ToolForm form(Map<String, Object?> initial) => ToolForm(
      _definition('distance_bearing'),
      initial: initial,
      defaultCoordinateFormat: coordinateFormatByKey('coords_dms'),
    );

    test('jedes Feld hat sein eigenes Format (UI-158)', () {
      final f = form({'b.format': 'coords_utm'});
      expect(f.values()['format'], 'coords_dms');
      expect(f.values()['b.format'], 'coords_utm');
      f.setFormat('b', coordinateFormatByKey('coords_gausskrueger')!);
      expect(f.values()['b.subtype'], 'coords_gausskrueger_gk1');
      expect(f.values()['format'], 'coords_dms');
      expect(f.values().containsKey('subtype'), isFalse);
    });

    test('ein Formatwechsel rechnet eine lesbare Eingabe um', () {
      final f = form({'a': '50.5, 8.25', 'format': 'coords_dec'});
      f.setFormat('a', coordinateFormatByKey('coords_dmm')!);
      expect(f.values()['a'], 'N 50 30.000 E 008 15.000');
      f.textController('a.latMin').text = '99';
      f.setFormat('a', coordinateFormatByKey('coords_dec')!);
      expect(f.values().containsKey('a'), isFalse);
    });

    test('andere Schreibweise aus einem Link füllt die Teilfelder', () {
      final f = form({'a': "50° 30' N, 8° 15' E", 'format': 'coords_dmm'});
      expect(f.values()['a'], 'N 50 30.000 E 008 15.000');
    });

    test('Unlesbares und unbekannte Formate gehen nicht verloren', () {
      final f = form({'a': 'quatsch', 'format': 'coords_nope'});
      expect(f.values()['format'], 'coords_dms');
      expect(f.values()['a'], contains('quatsch'));
    });

    test('leere Teilfelder zählen als fehlend', () {
      expect(form({}).values().containsKey('a'), isFalse);
    });
  });
}
