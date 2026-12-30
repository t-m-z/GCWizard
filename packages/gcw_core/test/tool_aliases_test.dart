// Alte IDs führen zum heutigen Tool (TOOL-003, TOOL-034, NAV-005).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

ToolDefinition _tool(
  String id, {
  List<ToolAlias> aliases = const [],
  List<Choice>? members,
}) => ToolDefinition(
  id: id,
  aliases: aliases,
  titleKey: 'x',
  category: 'x',
  body: members == null
      ? const FormBody([FieldSpec('input', 'x', TextFieldKind())])
      : FamilyBody(members, const []),
);

void main() {
  group('stateIdOf (STATE-031)', () {
    test('Mitglied gehört zur ID und lässt sich auflösen', () {
      expect(stateIdOf('base64', {'input': 'x'}), 'base64');
      expect(stateIdOf('rotation', const {}), 'rotation');
      expect(stateIdOf('rotation', {'member': 'rot5'}), 'rotation/rot5');

      final target = resolveTool(toolDefinitions, 'rotation/rot5')!;
      expect(target.id, 'rotation/rot5');
      expect(target.memberId, 'rot5');
      for (final id in ['rotation/nope', 'nope/rot5', 'base64/x', '/', '']) {
        expect(resolveTool(toolDefinitions, id), isNull, reason: id);
      }
    });

    test('targetsOf behält die Reihenfolge und lässt Unbekanntes weg', () {
      final ids = ['rotation/rot18', 'weg', 'base64', 'rotation', 'rotation/x'];
      expect(
        [for (final target in targetsOf(toolDefinitions, ids)) target.id],
        ['rotation/rot18', 'base64', 'rotation'],
      );
    });
  });

  group('resolveTool', () {
    test('heutige ID, Alias, longId und Großschreibung', () {
      for (final id in [
        'rotation_rot13',
        'rot13',
        'ROT13',
        'Rot13_rotation_rot13',
      ]) {
        final target = resolveTool(toolDefinitions, id);
        expect(target?.tool.id, 'rotation_rot13', reason: id);
        expect(target!.values, isEmpty);
      }
    });

    test('Alias eines Familienmitglieds bringt seine Werte mit', () {
      final old = resolveTool(toolDefinitions, 'fibonacci_numbersequence_nth')!;
      expect(old.tool.id, 'numbersequence_nth');
      expect(old.values, {'member': 'fibonacci'});
      final derived = resolveTool(
        toolDefinitions,
        'numbersequence_nth_primes',
      )!;
      expect(derived.tool.id, 'numbersequence_nth');
      expect(derived.values, {'member': 'primes'});
    });

    test('unbekannt', () {
      expect(resolveTool(toolDefinitions, 'gibt_es_nicht'), isNull);
      expect(resolveTool(toolDefinitions, ''), isNull);
    });

    test('eine heutige ID geht jedem Alias vor', () {
      final tools = [
        _tool('a', aliases: const [ToolAlias('b')]),
        _tool('b'),
      ];
      expect(resolveTool(tools, 'b')!.tool.id, 'b');
    });
  });

  group('aliasProblems', () {
    test('doppelt vergeben, auch gegen IDs und Mitglieder', () {
      const member = [Choice('m', 'x')];
      expect(
        aliasProblems([
          _tool('a', aliases: const [ToolAlias('Alt')]),
          _tool('b', aliases: const [ToolAlias('alt'), ToolAlias('a')]),
          _tool('f', members: member),
          _tool('c', aliases: const [ToolAlias('f_m')]),
        ]),
        hasLength(3),
      );
    });

    test('unbekanntes Feld und Mitglied', () {
      expect(
        aliasProblems([
          _tool(
            'a',
            aliases: const [
              ToolAlias('x', {'nope': 1}),
            ],
          ),
          _tool(
            'f',
            members: const [Choice('m', 'x')],
            aliases: const [
              ToolAlias('y', {'member': 'z'}),
            ],
          ),
        ]),
        hasLength(2),
      );
    });
  });
}
