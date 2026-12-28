/*
    Dart port of C++ implementation of
    ======================
    GeographicLib
    ======================

 * Copyright (c) Charles Karney (2008-2022) <charles@karney.com> and licensed
 * under the MIT/X11 License.  For more information, see
 * https://geographiclib.sourceforge.io/
 * https://sourceforge.net/projects/geographiclib/
*/

part of '../geographic_lib.dart';

/// Nur die symmetrischen elliptischen Integrale nach Carlson, die Loxodromen
/// brauchen.
abstract final class _EllipticFunction {
  static double RF3(double x, double y, double z) {
    // Carlson, eqs 2.2 - 2.7
    num tolRF = pow(3 * _practicalEpsilon * 0.01, 1 / 8.0);
    double A0 = (x + y + z) / 3,
        An = A0,
        Q =
            max<double>(
              max<double>((A0 - x).abs(), (A0 - y).abs()),
              (A0 - z).abs(),
            ) /
            tolRF,
        x0 = x,
        y0 = y,
        z0 = z,
        mul = 1;
    while (Q >= mul * (An).abs()) {
      // Max 6 trips
      double lam =
          sqrt(x0) * sqrt(y0) + sqrt(y0) * sqrt(z0) + sqrt(z0) * sqrt(x0);
      An = (An + lam) / 4;
      x0 = (x0 + lam) / 4;
      y0 = (y0 + lam) / 4;
      z0 = (z0 + lam) / 4;
      mul *= 4;
    }
    double X = (A0 - x) / (mul * An),
        Y = (A0 - y) / (mul * An),
        Z = -(X + Y),
        E2 = X * Y - Z * Z,
        E3 = X * Y * Z;

    // https://dlmf.nist.gov/19.36.E1
    // Polynomial is
    // (1 - E2/10 + E3/14 + E2^2/24 - 3*E2*E3/44
    //    - 5*E2^3/208 + 3*E3^2/104 + E2^2*E3/16)
    // convert to Horner form...
    return (E3 * (6930 * E3 + E2 * (15015 * E2 - 16380) + 17160) +
            E2 * ((10010 - 5775 * E2) * E2 - 24024) +
            240240) /
        (240240 * sqrt(An));
  }

  static double RG(double x, double y) {
    // Carlson, eqs 2.36 - 2.39
    double tolRG0 = 2.7 * sqrt((_practicalEpsilon * 0.01));
    double x0 = sqrt(max<double>(x, y)),
        y0 = sqrt(min<double>(x, y)),
        xn = x0,
        yn = y0,
        s = 0,
        mul = 0.25;
    while ((xn - yn).abs() > tolRG0 * xn) {
      // Max 4 trips
      double t = (xn + yn) / 2;
      yn = sqrt(xn * yn);
      xn = t;
      mul *= 2;
      t = xn - yn;
      s += mul * t * t;
    }
    return (_GeoMath.sq((x0 + y0) / 2) - s) * _GeoMath.pi() / (2 * (xn + yn));
  }

  static double RD(double x, double y, double z) {
    // Carlson, eqs 2.28 - 2.34
    num tolRD = pow(0.2 * (_practicalEpsilon * 0.01), 1 / 8.0);
    double A0 = (x + y + 3 * z) / 5,
        An = A0,
        Q =
            max<double>(max<double>(A0 - x.abs(), A0 - y.abs()), A0 - z.abs()) /
            tolRD,
        x0 = x,
        y0 = y,
        z0 = z,
        mul = 1,
        s = 0;
    while (Q >= mul * An.abs()) {
      // Max 7 trips
      double lam =
          sqrt(x0) * sqrt(y0) + sqrt(y0) * sqrt(z0) + sqrt(z0) * sqrt(x0);
      s += 1 / (mul * sqrt(z0) * (z0 + lam));
      An = (An + lam) / 4;
      x0 = (x0 + lam) / 4;
      y0 = (y0 + lam) / 4;
      z0 = (z0 + lam) / 4;
      mul *= 4;
    }
    double X = (A0 - x) / (mul * An),
        Y = (A0 - y) / (mul * An),
        Z = -(X + Y) / 3,
        E2 = X * Y - 6 * Z * Z,
        E3 = (3 * X * Y - 8 * Z * Z) * Z,
        E4 = 3 * (X * Y - Z * Z) * Z * Z,
        E5 = X * Y * Z * Z * Z;
    // https://dlmf.nist.gov/19.36.E2
    // Polynomial is
    // (1 - 3*E2/14 + E3/6 + 9*E2^2/88 - 3*E4/22 - 9*E2*E3/52 + 3*E5/26
    //    - E2^3/16 + 3*E3^2/40 + 3*E2*E4/20 + 45*E2^2*E3/272
    //    - 9*(E3*E4+E2*E5)/68)
    return ((471240 - 540540 * E2) * E5 +
                (612612 * E2 - 540540 * E3 - 556920) * E4 +
                E3 * (306306 * E3 + E2 * (675675 * E2 - 706860) + 680680) +
                E2 * ((417690 - 255255 * E2) * E2 - 875160) +
                4084080) /
            (4084080 * mul * An * sqrt(An)) +
        3 * s;
  }
}
