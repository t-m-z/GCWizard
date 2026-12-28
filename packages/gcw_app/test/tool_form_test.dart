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
    final form = ToolForm(_definition('divide'));
    form.textController('numerator').text = '1,5';
    form.textController('denominator').text = 'abc';
    final values = form.values();
    expect(values['numerator'], 1.5);
    expect(values['denominator'], 'abc'); // → error_field_type im Kern
  });

  test('leeres Zahlenfeld fehlt → Startwert oder error_field_missing', () {
    final form = ToolForm(_definition('divide'));
    expect(form.values().containsKey('numerator'), isFalse);
  });

  test('Codec sendet mode, andere Tools nicht (TOOL-041)', () {
    expect(ToolForm(_definition('rotation_rot13')).values()['mode'], 'encode');
    expect(
      ToolForm(_definition('divide')).values().containsKey('mode'),
      isFalse,
    );
  });

  test('Standard-Koordinatenformat aus den Einstellungen (D2.1)', () {
    final form = ToolForm(
      _definition('coordinate_format'),
      defaultCoordinateFormat: 'coords_dms',
    );
    expect(form.values()['format'], 'coords_dms');
  });
}
