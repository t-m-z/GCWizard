/// Port „eigener Standort“ (ARCH-005, COMP-008, ARC-028).
///
/// Das Paket steckt hinter dieser Schnittstelle (Q4). Die App nutzt
/// `PlatformLocation` (`platform/location.dart`), Tests einen eigenen Port.
library;

import 'package:gcw_core/gcw_core.dart';

/// Eine Messung; [accuracy] ist die Genauigkeit in Metern.
typedef LocationReading = ({Coordinate point, double accuracy});

enum LocationProblem {
  /// Der Nutzer oder das Gerät erlaubt den Zugriff nicht.
  denied,

  /// Der Standort ist auf dem Gerät ausgeschaltet.
  off,

  /// Alles andere, zum Beispiel ein Gerät ohne Ortung.
  failed,
}

final class LocationException implements Exception {
  final LocationProblem problem;
  const LocationException(this.problem);

  @override
  String toString() => 'LocationException(${problem.name})';
}

abstract interface class LocationPort {
  /// Laufende Messungen, bis niemand mehr zuhört. Fragt vorher nach der
  /// Erlaubnis. Fehler kommen als [LocationException].
  Stream<LocationReading> readings();
}

/// Kein Standort: Jede Messung scheitert.
final class UnwiredLocation implements LocationPort {
  const UnwiredLocation();

  @override
  Stream<LocationReading> readings() =>
      Stream.error(const LocationException(LocationProblem.failed));
}
