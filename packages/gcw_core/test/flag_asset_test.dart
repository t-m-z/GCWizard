import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/symbols/flag_lookup/run.dart';
import 'package:test/test.dart';

void main() {
  final ctx = RunContext(
    assets: InMemoryAssetSource({
      flagTablePath: '[{"code":"DE","name":"Germany"}]',
    }),
  );

  test('Symboltabelle kommt aus dem Asset', () async {
    final events = await createEntry().runValues({'code': 'DE'}, ctx).toList();
    expect(events.single, isA<RunDone>());
    final output = (events.single as RunDone).output as TextOutput;
    expect(output.value, contains('Germany'));
  });

  test('unbekannter Code → typisierter Fehler', () async {
    final events = await createEntry().runValues({'code': 'XX'}, ctx).toList();
    expect(events.single, isA<RunError>());
  });

  // Q1: Eine fehlende Tabelle ist ein IO-Fehler, nicht „Code unbekannt“.
  test('fehlendes Asset → error_symbol_asset (io)', () async {
    final empty = RunContext(assets: InMemoryAssetSource());
    final events = await createEntry().runValues({
      'code': 'DE',
    }, empty).toList();
    final error = (events.single as RunError).error;
    expect(error.code, 'error_symbol_asset');
    expect(error.kind, ErrorKind.io);
  });

  test('kaputtes Asset → error_symbol_asset', () async {
    final broken = RunContext(
      assets: InMemoryAssetSource({flagTablePath: '{kaputt'}),
    );
    final events = await createEntry().runValues({
      'code': 'DE',
    }, broken).toList();
    expect((events.single as RunError).error.code, 'error_symbol_asset');
  });
}
