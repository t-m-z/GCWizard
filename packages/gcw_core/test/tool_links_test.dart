// Knöpfe unter dem Ergebnis, die ein anderes Tool mit gültigen Werten öffnen.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<List<OpenToolAction>> _actions(
  String id,
  Map<String, Object?> values,
) async => (await loadTool(id)).openActionsFor(values, await runOk(id, values));

/// Ergebnis des geöffneten Tools.
Future<ToolOutput> _open(OpenToolAction action) =>
    runOk(action.toolId, action.values);

void main() {
  group('UIC-Wagennummer', () {
    for (final (id, number, opened) in [
      ('checkdigits_checknumber', '21 81 2471 217-3', '218124712173'),
      // Falsche Prüfziffer: Die Nummer lässt sich trotzdem lesen.
      ('checkdigits_checknumber', '218124712174', '218124712174'),
      ('checkdigits_calculate_digit', '21812471217', '218124712173'),
    ]) {
      test('$id $number', () async {
        final [action] = await _actions(id, {
          'member': 'uic',
          'number': number,
        });
        expect(action, OpenToolAction('uic_wagoncode', {'number': opened}));
        expect(
          (await _open(action)).copy,
          (await runOk('uic_wagoncode', {'number': opened})).copy,
        );
      });
    }

    test('nur bei UIC', () async {
      expect(
        await _actions('checkdigits_checknumber', {
          'member': 'ean',
          'number': '4006381333931',
        }),
        isEmpty,
      );
    });
  });

  test('UPC → Bild, das sich wieder als Strichcode lesen lässt', () async {
    final values = {'mode': 'encode', 'input': '036000291452'};
    final [action] = await _actions('universalproductcode', values);
    final code = (await _open(action)).section('binary2image.code');
    expect(code, endsWith('036000291452'));
    expect(
      await _actions('universalproductcode', {...values, 'input': '123'}),
      isEmpty,
      reason: 'Ohne zwölf Ziffern gibt es keine Balken.',
    );
  });

  test('Buchstabenhäufigkeit → Ersetzen', () async {
    final values = {'input': 'aaabbc', 'language': 'en'};
    final [action] = await _actions('textanalysis_letterfrequencies', values);
    expect((await _open(action)).copy, 'EEETTA');
    expect(
      await _actions('textanalysis_letterfrequencies', {
        ...values,
        'sort': 'count',
      }),
      isEmpty,
    );
  });

  test('Gelöste Ersetzung → Ersetzen liefert denselben Klartext', () async {
    const input =
        'WKH TXLFN EURZQ IRA MXPSV RYHU WKH ODCB GRJ DQG WKHQ JRHV KRPH WR '
        'VOHHS EHFDXVH WKH ZHDWKHU LV WRR FROG IRU D ORQJ ZDON';
    final values = {'input': input, 'language': 'en'};
    final solved = await runOk(
      'substitutionbreaker',
      values,
      assets: libAssets,
    );
    final [action] = (await loadTool('substitutionbreaker'))
        .openActionsFor(values, solved);
    expect(
      (await _open(action)).copy,
      solved.section('substitutionbreaker.text'),
    );
  });

  for (final (id, values) in [
    ('iau_constellation', <String, Object?>{}),
    ('periodictable_dataview', <String, Object?>{}),
    ('periodictable_dataview', <String, Object?>{'filter': 'gas'}),
    ('elementsofgeocaching_dataview', <String, Object?>{}),
  ]) {
    test('$id $values: jede Zeile öffnet ihren Eintrag', () async {
      final table = await runOk(id, values, assets: libAssets) as TableOutput;
      final links = table.links!;
      expect(
        (await loadTool(id)).definition.opensTools,
        contains(links.toolId),
      );
      final cells = [for (final row in table.rows) row[links.column]];
      expect(cells.toSet(), hasLength(cells.length));
      for (final cell in cells) {
        final output = await runOk(links.toolId, {
          links.field: links.values[cell],
        }, assets: libAssets);
        // Das geöffnete Tool zeigt genau diesen Eintrag.
        if (id != 'iau_constellation') {
          final entry = await runOk(id, {
            'element': links.values[cell]!.toLowerCase(),
          });
          expect(output.copy, entry.copy);
        }
      }
    });
  }
}
