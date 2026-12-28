/*
    Dart port of C++ implementation of
    ======================
    GeographicLib
    ======================

 * Copyright (c) Charles Karney (2014-2022) <charles@karney.com> and licensed
 * under the MIT/X11 License.  For more information, see
 * https://geographiclib.sourceforge.io/
 * https://sourceforge.net/projects/geographiclib/
*/

part of '../geographic_lib.dart';

/// Loxodromen mit der exakten Rechnung der Vorlage; Flächen und
/// Reihenentwicklung fehlen.
class _Rhumb {
  final _DAuxLatitude _aux;
  final double _rm;

  _Rhumb(double a, double f) : this._(_DAuxLatitude(a, f));

  _Rhumb._(this._aux) : _rm = _aux.RectifyingRadius();

  ({double lat2, double lon2}) direct(
    double lat1,
    double lon1,
    double azi12,
    double s12,
  ) {
    final p = _Pair();
    _GeoMath.sincosd(_GeoMath.AngNormalize(azi12), p);
    final salp = p.first, calp = p.second;
    final phi1 = _AuxAngle.degrees(lat1);
    final mu1 = _aux.Convert(
      _AuxLatitude._PHI,
      _AuxLatitude._MU,
      phi1,
    ).degrees0();
    double r12 =
            s12 / (_rm * _GeoMath.degree()), // scaled distance in degrees
        mu12 = r12 * calp,
        mu2 = mu1 + mu12;
    if (mu2.abs() <= _GeoMath.qd) {
      final phi2 = _aux.Convert(
        _AuxLatitude._MU,
        _AuxLatitude._PHI,
        _AuxAngle.degrees(mu2),
      );
      final dmudpsi =
          _aux.DRectifying(phi1, phi2) / _aux.DIsometric(phi1, phi2);
      return (
        lat2: phi2.degrees0(),
        lon2: _GeoMath.AngNormalize(
          _GeoMath.AngNormalize(lon1) + r12 * salp / dmudpsi,
        ),
      );
    }
    // Reduce to the interval [-180, 180)
    mu2 = _GeoMath.AngNormalize(mu2);
    // Deal with points on the anti-meridian
    if (mu2.abs() > _GeoMath.qd) {
      mu2 = _GeoMath.AngNormalize(_GeoMath.hd - mu2);
    }
    return (
      lat2: _aux.Convert(
        _AuxLatitude._MU,
        _AuxLatitude._PHI,
        _AuxAngle.degrees(mu2),
      ).degrees0(),
      lon2: double.nan,
    );
  }

  ({double s12, double azi12}) inverse(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final phi1 = _AuxAngle.degrees(lat1), phi2 = _AuxAngle.degrees(lat2);
    final psi1 = _aux.Convert(_AuxLatitude._PHI, _AuxLatitude._CHI, phi1).lam(),
        psi2 = _aux.Convert(_AuxLatitude._PHI, _AuxLatitude._CHI, phi2).lam(),
        psi12 = psi2 - psi1;
    final lam12 = _GeoMath.AngDiff(lon1, lon2) * _GeoMath.degree();
    final azi12 = _GeoMath.atan2d(lam12, psi12);
    if (psi1.isInfinite || psi2.isInfinite) {
      double mu(_AuxAngle phi) =>
          _aux.Convert(_AuxLatitude._PHI, _AuxLatitude._MU, phi).radians0();
      return (s12: (mu(phi2) - mu(phi1)).abs() * _rm, azi12: azi12);
    }
    final h = _GeoMath.hypot(lam12, psi12);
    // dmu/dpsi = dmu/dchi / dpsi/dchi
    final dmudpsi = _aux.DRectifying(phi1, phi2) / _aux.DIsometric(phi1, phi2);
    return (s12: h * dmudpsi * _rm, azi12: azi12);
  }
}
