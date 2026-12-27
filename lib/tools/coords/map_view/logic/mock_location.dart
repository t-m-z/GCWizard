import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

/// Error code if the app is not selected as mock location app in the developer options
const MOCK_LOCATION_NOT_ALLOWED = 'not_allowed';

// same name as in MainActivity.java
const _CHANNEL = MethodChannel('gc_wizard/mock_location');

/// Sends a mock location to the device (Android only, see MockLocationHandler.java).
/// Independent of the map, so it continues when the map is closed.
class MockLocation extends ChangeNotifier {
  bool _isActive = false;

  bool get isActive => _isActive;

  /// Starts sending or changes the location
  Future<void> start(LatLng position, double altitude) async {
    try {
      await _CHANNEL.invokeMethod<void>('start', {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'altitude': altitude,
      });
      _isActive = true;
    } on PlatformException {
      _isActive = false; // the native part has stopped
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _CHANNEL.invokeMethod<void>('stop');
    _isActive = false;
    notifyListeners();
  }
}

final mockLocation = MockLocation();
