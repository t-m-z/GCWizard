import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Familien, deren Mitglieder nur den Text der Familie zeigen: Ein eigener
/// Satz je Hash-Funktion sagte nicht mehr als ihr Name.
const _familyTextOnly = {'hashes', 'hashes_hmac'};

final _english = (jsonDecode(
  File('lib/l10n/app_en.arb').readAsStringSync(),
) as Map).cast<String, Object?>();

Iterable<(ToolDefinition, Choice)> get _members sync* {
  for (final tool in toolDefinitions) {
    if (tool.body case FamilyBody(:final members)) {
      for (final member in members) {
        yield (tool, member);
      }
    }
  }
}

List<Choice> _membersOf(String id) => [
  for (final (tool, member) in _members)
    if (tool.id == id) member,
];

(String, String) _example(Choice member) {
  final text = _english[member.exampleKey]! as String;
  final [input, output] = text.split(' → ');
  return (input, output);
}

void main() {
  test('jedes Mitglied einer Familie hat eine Beschreibung', () {
    final missing = [
      for (final (tool, member) in _members)
        if (member.descriptionKey == null) tool.id,
    ];
    expect(missing.toSet(), _familyTextOnly);
  });

  for (final id in [
    'bcd',
    'teletypewriter',
    'gauss_weber_telegraph',
    'rotation',
    'base',
  ]) {
    test('$id: die Beispiele sind, was das Tool ausgibt', () async {
      final tool = toolDefinitions.singleWhere((tool) => tool.id == id);
      for (final member in _membersOf(id)) {
        final (input, output) = _example(member);
        final result = await runOk(id, {
          'member': member.id,
          if (tool.codec) 'mode': 'encode',
          if (id == 'teletypewriter') 'base': 'binary',
          'input': input,
        });
        expect('${result.display}', output, reason: member.id);
      }
    });
  }

  test(
    'Zahlen mit Buchstaben: die Beispiele sind, was das Tool ausgibt',
    () async {
      for (final member in _membersOf('alphabet_number_systems')) {
        final (input, output) = _example(member);
        final result = await runOk('alphabet_number_systems', {
          'member': member.id,
          'mode': 'encode',
          'number': int.parse(input),
        });
        expect('${result.display}', output, reason: member.id);
      }
    },
  );

  test('Zahlenfolgen: die Beispiele sind die ersten Glieder', () async {
    for (final member in _membersOf('numbersequence_range')) {
      final text = _english[member.exampleKey]! as String;
      expect(text, endsWith(', …'), reason: member.id);
      final terms = text.split(', ')..removeLast();
      final result = await runTool('numbersequence_range', {
        'member': member.id,
        'from': 1,
        'to': terms.length,
      }, assets: libAssets);
      expect(result, isA<RunDone>(), reason: member.id);
      final output = (result as RunDone).output;
      final lines = '${output.copy ?? output.display}'.split('\n').skip(1);
      expect(
        [for (final line in lines) line.split('\t').last],
        terms,
        reason: member.id,
      );
    }
  });
}
