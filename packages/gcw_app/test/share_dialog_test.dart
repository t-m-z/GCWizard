// Teilen-Dialog (ADR-0049 Nr. 6, NAV-032) und Teilen-Link (NAV-003).
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/deeplink.dart';
import 'package:gcw_app/src/share_dialog.dart';
import 'package:gcw_app/src/ui_kit/gcw_qr_code.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

Future<void> _pumpDialog(WidgetTester tester, String link, {String? text}) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShareDialog(
            link: link,
            locale: 'en',
            clipboard: inMemoryServices().clipboard,
            resultText: text,
          ),
        ),
      ),
    );

void main() {
  test('Link: https://gcwizard.net/tool/<id>?<feld>=<wert> und Rückweg', () {
    final link = buildToolLink('rotation_rot13', {
      'input': 'Hallo Welt',
      'mode': 'encode',
      'leer': '',
      'liste': ['a'],
    });
    expect(
      link,
      'https://gcwizard.net/tool/rotation_rot13?input=Hallo+Welt&mode=encode',
    );
    final target = parseToolLink(Uri.parse(link))!;
    expect(target.toolId, 'rotation_rot13');
    expect(target.values['input'], 'Hallo Welt');
    expect(
      buildToolLink('quadratic_equation', const {}),
      'https://gcwizard.net/tool/quadratic_equation',
    );
  });

  testWidgets('kurzer Link: QR-Option da, zeigt den Code', (tester) async {
    final link = buildToolLink('rotation_rot13', {'input': 'abc'});
    expect(fitsQr(link), isTrue);
    await _pumpDialog(tester, link, text: 'nop');
    expect(find.byKey(const ValueKey('share.qr')), findsOneWidget);
    expect(find.byKey(const ValueKey('share.copy_link')), findsOneWidget);
    expect(find.byKey(const ValueKey('share.copy_text')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('share.qr')));
    await tester.pumpAndSettle();
    expect(tester.widget<GcwQrCode>(find.byType(GcwQrCode)).text, link);
    expect(find.bySemanticsLabel('QR code for the address $link'), findsOne);
  });

  testWidgets('QR-Code bei 360 dp Breite und Textskala 3.0: kein Überlauf', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpDialog(tester, buildToolLink('quadratic_equation', const {}));
    await tester.ensureVisible(find.byKey(const ValueKey('share.qr')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share.qr')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(GcwQrCode));
    expect(size.width, size.height);
    expect(size.width, greaterThanOrEqualTo(170)); // ui:APP-126
  });

  testWidgets('langer Link: QR-Option fehlt, Link kopieren bleibt', (
    tester,
  ) async {
    final link = buildToolLink('rotation_rot13', {'input': 'x' * 1100});
    expect(fitsQr(link), isFalse);
    await _pumpDialog(tester, link);
    expect(find.byKey(const ValueKey('share.qr')), findsNothing);
    expect(find.byKey(const ValueKey('share.copy_link')), findsOneWidget);
    expect(find.byKey(const ValueKey('share.copy_text')), findsNothing);
  });

  testWidgets('Grenze: genau qrMaxBytes passt, ein Byte mehr nicht', (
    tester,
  ) async {
    const base = 'https://gcwizard.net/tool/a?i=';
    final atLimit = base + 'x' * (qrMaxBytes - base.length);
    final over = '${atLimit}x';
    expect(fitsQr(atLimit), isTrue);
    expect(fitsQr(over), isFalse);
    await _pumpDialog(tester, atLimit);
    expect(find.byKey(const ValueKey('share.qr')), findsOneWidget);
    await _pumpDialog(tester, over);
    await tester.pump();
    expect(find.byKey(const ValueKey('share.qr')), findsNothing);
  });

  testWidgets('aus der Tool-Seite: Teilen zeigt den Link des Tools', (
    tester,
  ) async {
    await pumpTool(tester, 'rotation_rot13', values: {'input': 'Hello'});
    await tester.tap(find.byKey(const ValueKey('share')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('share.dialog')), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(find.byKey(const ValueKey('share.link')))
          .data,
      allOf(
        startsWith('https://gcwizard.net/tool/rotation_rot13?'),
        contains('input=Hello'),
        contains('mode=encode'),
      ),
    );
    expect(find.byKey(const ValueKey('share.qr')), findsOneWidget);
  });
}
