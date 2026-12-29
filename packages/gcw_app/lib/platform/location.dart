/// Eigener Standort. Einzige Datei, die `location` kennt (Wrapper-Pflicht, Q4);
/// alle anderen nutzen `AppServices.location`.
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:location/location.dart';

import '../src/location_port.dart';

final class PlatformLocation implements LocationPort {
  const PlatformLocation();

  @override
  Stream<LocationReading> readings() async* {
    final location = Location();
    try {
      if (!await location.serviceEnabled() &&
          !await location.requestService()) {
        throw const LocationException(LocationProblem.off);
      }
      var permission = await location.hasPermission();
      if (permission == PermissionStatus.denied) {
        permission = await location.requestPermission();
      }
      if (permission != PermissionStatus.granted) {
        throw const LocationException(LocationProblem.denied);
      }
      await for (final data in location.onLocationChanged) {
        final accuracy = data.accuracy;
        // 0, 0 melden manche Geräte, solange sie noch keinen Standort haben.
        if (accuracy == null || data.latitude == 0 && data.longitude == 0) {
          continue;
        }
        yield (
          point: Coordinate(data.latitude, data.longitude),
          accuracy: accuracy,
        );
      }
    } on PlatformException catch (error) {
      throw LocationException(
        error.code.startsWith('PERMISSION_DENIED')
            ? LocationProblem.denied
            : LocationProblem.failed,
      );
    } on MissingPluginException {
      throw const LocationException(LocationProblem.failed);
    }
  }
}
