// Quelltext aus einzelnen Zeichen (Befunge) im Code-Editor.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/ui_kit/gcw_code_editor.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';

/// Farbige Stücke des Felds mit ihrem Stil.
Map<String, TextStyle> _styles(WidgetTester tester) {
  final editable = find.descendant(
    of: find.byType(GcwCodeEditor),
    matching: find.byType(EditableText),
  );
  final span = tester
      .widget<EditableText>(editable)
      .controller
      .buildTextSpan(context: tester.element(editable), withComposing: false);
  return {
    for (final child in span.children!.cast<TextSpan>())
      if (child.style case final style?) child.text!: style,
  };
}

void main() {
  testWidgets('Befunge: Befehle farbig, Text dazwischen nicht', (tester) async {
    await pumpTool(
      tester,
      'befunge',
      values: {'mode': 'decode', 'input': '>25*"v,ab"v\n@,:+x'},
    );
    final styles = _styles(tester);
    expect(styles.keys, ['>', '*', '"v,ab"', 'v', '@', ',', ':+']);
    expect(styles['>'], styles['@']);
    expect(styles['*'], styles[':+']);
    expect({
      for (final key in ['>', '*', ',', '"v,ab"']) styles[key],
    }, hasLength(4));
  });

  testWidgets('Beim Erzeugen ist das Feld gewöhnlicher Text', (tester) async {
    await pumpTool(tester, 'befunge', values: {'mode': 'encode'});
    expect(find.byType(GcwCodeEditor), findsNothing);
    await tester.tap(find.text('Run').last);
    await tester.pumpAndSettle();
    expect(find.byType(GcwCodeEditor), findsOneWidget);
  });

  testWidgets('Lange Zeilen rollen, statt umzubrechen', (tester) async {
    await pumpTool(
      tester,
      'befunge',
      values: {'mode': 'decode', 'input': '${'>' * 79}v\n@'},
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
    final state = tester.state<EditableTextState>(
      find.descendant(
        of: find.byType(GcwCodeEditor),
        matching: find.byType(EditableText),
      ),
    );
    final render = state.renderEditable;
    double top(int offset) =>
        render.getLocalRectForCaret(TextPosition(offset: offset)).top;
    expect(top(79), top(0));
    expect(top(81), greaterThan(top(0)));
    expect(render.size.width, greaterThan(360));
  });
}
