import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/coords/map_view/logic/mock_location.dart';
import 'package:latlong2/latlong.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('gc_wizard/mock_location');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('is active from start to stop', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });

    final location = MockLocation();
    await location.start(const LatLng(52.5, 13.4), 34.0);
    expect(location.isActive, true);
    expect(calls.single.arguments, {'latitude': 52.5, 'longitude': 13.4, 'altitude': 34.0});

    await location.stop();
    expect(location.isActive, false);
    expect(calls.last.method, 'stop');
  });

  test('is not active if the app is not allowed to mock the location', () async {
    messenger.setMockMethodCallHandler(
        channel, (call) async => throw PlatformException(code: MOCK_LOCATION_NOT_ALLOWED));

    final location = MockLocation();
    await expectLater(location.start(const LatLng(52.5, 13.4), 0.0), throwsA(isA<PlatformException>()));
    expect(location.isActive, false);
  });
}
