// GCWizard Script: Editor, Angaben nach Bedarf, Eingaben, Dateien, Hilfe.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_file_picker.dart';
import 'support/pump.dart';
import 'support/test_services.dart';

Finder _key(String name) => find.byKey(ValueKey('gcwizard_script.$name'));
Finder _field(String id) => find.byKey(ValueKey('field:$id'));

String _text(WidgetTester tester, String id) => tester
    .widget<EditableText>(
      find.descendant(of: _field(id), matching: find.byType(EditableText)),
    )
    .controller
    .text;

void main() {
  testWidgets('Skript ausführen, Fehlerzeile zeigen', (tester) async {
    await pumpTool(tester, 'gcwizard_script');
    await enter(tester, 'script', 'PRINT "Hallo"');
    await run(tester);
    expect(find.text('Hallo'), findsOneWidget);

    await enter(tester, 'script', 'A=1\nPRINT A/0');
    await run(tester);
    expect(find.textContaining('Division by zero'), findsOneWidget);
    expect(find.text('2: PRINT A/0'), findsOneWidget);
  });

  testWidgets('Angaben erscheinen erst, wenn das Skript sie braucht', (
    tester,
  ) async {
    await pumpTool(tester, 'gcwizard_script');
    for (final id in ['input', 'file', 'location', 'date.year', 'seed']) {
      expect(_field(id), findsNothing, reason: id);
    }
    await enter(tester, 'script', 'PRINT RND(1), DATE()');
    await tester.pumpAndSettle();
    expect(_text(tester, 'seed'), isNot('1'), reason: 'frische Startzahl');
    final year = tester.widget<TextField>(_field('date.year')).controller!.text;
    expect(year, '${DateTime.now().year}');
    expect(_field('input'), findsNothing);
  });

  testWidgets('INPUT fragt nach und läuft weiter', (tester) async {
    await pumpTool(tester, 'gcwizard_script');
    await enter(
      tester,
      'script',
      'INPUT "Erste"; A\nINPUT "Zweite"; B\nPRINT "Summe", A+B',
    );
    await run(tester);
    for (final answer in ['2', '3']) {
      await tester.ensureVisible(_key('answer'));
      await tester.enterText(_key('answer'), answer);
      await tester.tap(_key('continue'));
      await tester.pumpAndSettle();
    }
    expect(_key('answer'), findsNothing);
    expect(_text(tester, 'input'), '2 3');
    expect(find.textContaining(RegExp(r'Summe\s+5')), findsOneWidget);
  });

  testWidgets('Startposition darf leer bleiben', (tester) async {
    await pumpTool(tester, 'gcwizard_script');
    await enter(tester, 'script', 'PRINT "Breite", GETLAT()');
    await run(tester);
    expect(find.textContaining(RegExp(r'Breite\s+0')), findsOneWidget);
  });

  testWidgets('Skript öffnen, auch aus der alten App, und speichern', (
    tester,
  ) async {
    final saved = <FileValue>[];
    await pumpTool(
      tester,
      'gcwizard_script',
      services: inMemoryServices(
        filePicker: FakeFilePicker(
          FileValue('a.script', latin1.encode('PRINT "Größe"')),
        ),
        saveFile: (file) async {
          saved.add(file);
          return true;
        },
      ),
    );
    await tester.tap(_key('open'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'script'), 'PRINT "Größe"');
    await tester.tap(_key('save'));
    await tester.pumpAndSettle();
    expect(utf8.decode(saved.single.bytes), 'PRINT "Größe"');
  });

  testWidgets('Eine Datei ohne Text bleibt draußen', (tester) async {
    await pumpTool(
      tester,
      'gcwizard_script',
      services: inMemoryServices(
        filePicker: FakeFilePicker(
          FileValue('a.script', Uint8List.fromList([80, 0, 1])),
        ),
      ),
    );
    await tester.tap(_key('open'));
    await tester.pumpAndSettle();
    expect(find.text('The file is not a text.'), findsOneWidget);
    expect(_text(tester, 'script'), '');
  });

  testWidgets('Hilfe öffnet das Handbuch', (tester) async {
    final opened = <Uri>[];
    await pumpTool(
      tester,
      'gcwizard_script',
      services: inMemoryServices(
        openUrl: (url) async {
          opened.add(url);
          return true;
        },
      ),
    );
    await tester.tap(_key('help'));
    await tester.pumpAndSettle();
    await tester.tap(_key('manual_commands'));
    await tester.pumpAndSettle();
    expect(opened.single.path, contains('befehle'));
  });

  testWidgets('Der Editor färbt Befehle, Funktionen und Kommentare', (
    tester,
  ) async {
    await pumpTool(tester, 'gcwizard_script');
    await enter(tester, 'script', 'PRINT SIN(1)\nREM PRINT\nx = 1');
    await tester.pumpAndSettle();
    final editable = tester.state<EditableTextState>(
      find.descendant(
        of: _field('script'),
        matching: find.byType(EditableText),
      ),
    );
    final styles = <String, TextStyle?>{};
    editable.renderEditable.text!.visitChildren((span) {
      if (span is TextSpan && span.text != null)
        styles[span.text!] = span.style;
      return true;
    });
    expect(styles['PRINT']?.fontWeight, FontWeight.bold);
    expect(styles['SIN']?.color, isNotNull);
    expect(styles['REM PRINT']?.fontStyle, FontStyle.italic);
  });
}
