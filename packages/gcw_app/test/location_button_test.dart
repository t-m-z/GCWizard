// Der Knopf „Mein Standort“ an Koordinatenfeldern.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_app/src/location_port.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'support/pump.dart';
import 'support/test_services.dart';

final class _Location implements LocationPort {
  StreamController<LocationReading>? now;

  @override
  Stream<LocationReading> readings() =>
      (now = StreamController<LocationReading>()).stream;

  void read(double latitude, double longitude, double accuracy) =>
      now!.add((point: Coordinate(latitude, longitude), accuracy: accuracy));
}

void main() {
  late _Location location;
  final button = find.byKey(const ValueKey('location:b'));

  String part(WidgetTester tester, String key) => tester
      .widget<TextField>(find.byKey(ValueKey('field:$key')))
      .controller!
      .text;

  /// Das Rädchen dreht sich ohne Ende, darum kein `pumpAndSettle`.
  Future<void> open(WidgetTester tester) async {
    location = _Location();
    await pumpTool(
      tester,
      'distance_bearing',
      values: {'member': 'geodetic', 'b': 'N 50 30.0 E 8 15.0'},
      services: inMemoryServices(location: location),
    );
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('eine genaue Messung zählt sofort, das Format bleibt', (
    tester,
  ) async {
    await open(tester);
    expect(find.byTooltip('Cancel locating'), findsOneWidget);
    location.read(-33.5, 151.25, 20);
    await tester.pumpAndSettle();
    expect(part(tester, 'b.latDeg'), '33');
    expect(part(tester, 'b.latMin'), startsWith('30.0'));
    expect(part(tester, 'b.lonDeg'), '151');
    expect(part(tester, 'a.latDeg'), isEmpty);
    expect(location.now!.hasListener, isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('ungenau: nach zehn Sekunden die beste, mit Hinweis', (
    tester,
  ) async {
    await open(tester);
    location.read(10, 10, 300);
    await tester.pump(const Duration(seconds: 3));
    location.read(20, 20, 45.4);
    await tester.pump(const Duration(seconds: 3));
    location.read(30, 30, 80);
    await tester.pump(const Duration(seconds: 3));
    expect(part(tester, 'b.latDeg'), '50');
    await tester.pump(const Duration(seconds: 2));
    expect(part(tester, 'b.latDeg'), '20');
    expect(find.textContaining('accurate to 45 m'), findsOneWidget);
  });

  testWidgets('abbrechen, verlassen, keine Messung', (tester) async {
    await open(tester);
    location.read(10, 10, 300);
    await tester.pump();
    await tester.tap(button);
    await tester.pump(const Duration(minutes: 2));
    expect(part(tester, 'b.latDeg'), '50');
    expect(location.now!.hasListener, isFalse);

    await tester.tap(button);
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(find.textContaining('cannot be determined'), findsOneWidget);

    await tester.tap(button);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(location.now!.hasListener, isFalse);
  });

  testWidgets('Fehler nennen den Grund', (tester) async {
    for (final (problem, text) in [
      (LocationProblem.denied, 'not allowed'),
      (LocationProblem.off, 'switched off'),
      (LocationProblem.failed, 'cannot be determined'),
    ]) {
      await open(tester);
      location.now!.addError(LocationException(problem));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
      expect(find.byTooltip('Use my location'), findsNWidgets(2));
      expect(part(tester, 'b.latDeg'), '50');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
