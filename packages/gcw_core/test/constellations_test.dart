// Sternbilder und Flughäfen.
import 'package:gcw_core/domain/astronomy/constellations.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  test('88 Sternbilder bedecken den ganzen Himmel', () {
    expect(constellations, hasLength(88));
    expect({for (final c in constellations) c.iau}, hasLength(88));
    expect(
      constellations.fold(0.0, (sum, c) => sum + double.parse(c.area)),
      closeTo(41252.96, 0.05),
    );
  });

  test('Sichtbarkeit', () {
    // Aus den Grenzen der IAU; Giraffe und Schild hatten in der alten App die
    // Werte ihrer Nachbarn in der Liste.
    String of(String iau) =>
        constellations.singleWhere((c) => c.iau == iau).visibility;
    expect(of('Cam'), '90° N – 4° S');
    expect(of('Sct'), '74° N – 90° S');
    expect(of('Oph'), '60° N – 76° S');
    expect(of('Ori'), startsWith('79° N'));
  });

  test('Liste', () async {
    final stars = await runOk('iau_constellation', {}) as TableOutput;
    expect(stars.rows.first, ['constellation.name_andromeda', 'Sirrah']);
    final sky =
        await runOk('iau_constellation', {'show': 'position'}) as TableOutput;
    expect(sky.rows.first.last, 'constellation.position_north');
    expect(sky.translatedColumns, {0, 1});
  });

  test('jedes Sternbild hat eine Karte', () async {
    for (final c in constellations) {
      final output = await runTool('iau_single_constellation', {
        'constellation': c.id,
      }, assets: libAssets);
      final sections = ((output as RunDone).output as SectionsOutput).sections;
      expect(sections, hasLength(2), reason: c.id);
      expect((sections.first.output as BinaryOutput).bytes, isNotEmpty);
    }
  });

  group('Flughäfen', () {
    Future<List<List<String>>> find(String search, [String by = 'all']) async =>
        (await runOk('iataicao', {
          'search': search,
          'by': by,
        }, assets: libAssets) as TableOutput).rows;

    test('Codes zuerst', () async {
      final rows = await find('fra');
      expect(rows.first.first, 'FRA / EDDF');
      expect(rows.length, greaterThan(10));
      expect((await find('EDDF')).single.first, 'FRA / EDDF');
      expect(
        (await find('fra', 'code')).every((r) => r[0].startsWith('FRA')),
        isTrue,
      );
    });

    test('Name und Ort ohne Rücksicht auf Akzente', () async {
      expect(await find('zurich'), contains(contains('ZRH / LSZH')));
      expect(
        (await find('fra', 'name')).any((r) => r[0] == 'FRA / EDDF'),
        isTrue,
      );
    });

    test('Fehler', () async {
      expect(
        (await runErr('iataicao', {'search': 'f'})).code,
        'error_iataicao_short',
      );
      expect(
        (await runTool('iataicao', {
          'search': 'qqqqq',
        }, assets: libAssets) as RunError).error.code,
        'error_iataicao_nothing',
      );
    });
  });
}
