/*
    Dart port of C++ implementation of
    ======================
    GeographicLib
    ======================

 * \file AuxLatitude.hpp
 * \brief Header for the GeographicLib::AuxLatitude class
 *
 * This file is an implementation of the methods described in
 * - C. F. F. Karney,
 *   <a href="https://doi.org/10.1080/00396265.2023.2217604">
 *   On auxiliary latitudes,</a>
 *   Survey Review (2023);
 *   preprint
 *   <a href="https://arxiv.org/abs/2212.05818">arXiv:2212.05818</a>.
 * .
 * Copyright (c) Charles Karney (2022-2023) <karney@alum.mit.edu> and licensed
 * under the MIT/X11 License.  For more information, see
 * https://geographiclib.sourceforge.io/
*/

part of '../geographic_lib.dart';

/// Nur die exakte Umrechnung der Hilfsbreiten, die Loxodromen brauchen. Die
/// Reihenentwicklung der Vorlage und die flächentreue Breite fehlen.
class _AuxLatitude {
  static const int numit_ = 1000;
  late final double tol_, bmin_, bmax_; // Static consts for Newton's method
  late final double _a, _b, _f, _fm1, _e2, _e2m1, _e12, _e12p1, _e, _e1;

  static const _GEOGRAPHIC = 0;
  static const _PARAMETRIC = 1;
  static const _RECTIFYING = 3;
  static const _CONFORMAL = 4;
  static const _PHI = _GEOGRAPHIC;
  static const _MU = _RECTIFYING;
  static const _CHI = _CONFORMAL;

  _AuxLatitude(double a, double f) {
    tol_ = sqrt(_practicalEpsilon);
    bmin_ = _log2(double.minPositive);
    bmax_ = _log2(double.maxFinite);

    _a = a;
    _f = f;
    _b = _a * (1 - _f);
    _fm1 = 1 - _f;
    _e2 = _f * (2 - _f);
    _e2m1 = _fm1 * _fm1;
    _e12 = _e2 / (1 - _e2);
    _e12p1 = 1 / _e2m1;
    _e = sqrt(_e2.abs());
    _e1 = sqrt(_e12.abs());
  }

  _AuxAngle Convert(int auxin, int auxout, _AuxAngle zeta) {
    if (auxin == auxout) return zeta;
    return ToAuxiliary(auxout, FromAuxiliary(auxin, zeta).auxAngle).auxAngle;
  }

  _AuxAngleDiff Parametric(_AuxAngle phi, [double? diff]) {
    if (diff != null) diff = _fm1;
    return _AuxAngleDiff(_AuxAngle(phi.y() * _fm1, phi.x()), diff);
  }

  _AuxAngleDiff Rectifying(_AuxAngle phi, [double? diff]) {
    _AuxAngle beta = Parametric(phi).auxAngle.normalized();
    double sbeta = beta.y().abs(), cbeta = beta.x().abs();
    double a = 1,
        b = _fm1,
        ka = _e2,
        kb = -_e12,
        ka1 = _e2m1,
        kb1 = _e12p1,
        smu,
        cmu,
        mr;
    if (_f < 0) {
      var _h = a;
      a = b;
      b = _h;
      _h = ka;
      ka = kb;
      kb = _h;
      _h = ka1;
      ka1 = kb1;
      kb1 = _h;
      _h = sbeta;
      sbeta = cbeta;
      cbeta = _h;
      // swap(a, b); swap(ka, kb); swap(ka1, kb1); swap(sbeta, cbeta);
    }
    // now a,b = larger/smaller semiaxis
    // beta now measured from larger semiaxis
    // kb,ka = modulus-squared for distance from beta = 0,pi/2
    // NB kb <= 0; 0 <= ka <= 1
    // sa = b*E(beta,sqrt(kb)), sb = a*E(beta',sqrt(ka))
    //    1 - ka * (1 - sb2) = 1 -ka + ka*sb2
    double sb2 = sbeta * sbeta,
        cb2 = cbeta * cbeta,
        db2 = 1 - kb * sb2,
        da2 = ka1 + ka * sb2,
            // DLMF Eq. 19.25.9
            sa =
            b *
            sbeta *
            (_EllipticFunction.RF3(cb2, db2, 1) -
                kb * sb2 * _EllipticFunction.RD(cb2, db2, 1) / 3),
            // DLMF Eq. 19.25.10 with complementary angles
            sb =
            a *
            cbeta *
            (ka1 * _EllipticFunction.RF3(sb2, da2, 1) +
                ka * ka1 * cb2 * _EllipticFunction.RD(sb2, 1, da2) / 3 +
                ka * sbeta / sqrt(da2));
    // sa + sb  = 2*EllipticFunction::RG(a*a, b*b) = a*E(e) = b*E(i*e')
    // mr = a*E(e)*(2/pi) = b*E(i*e')*(2/pi)
    mr = (2 * (sa + sb)) / _GeoMath.pi();
    smu = sin(sa / mr);
    cmu = sin(sb / mr);
    if (_f < 0) {
      var _h = smu;
      smu = cmu;
      cmu = _h;
      _h = a;
      a = b;
      b = _h;
      // swap(smu, cmu); swap(a, b);
    }
    // mu is normalized
    _AuxAngle mu = _AuxAngle(smu, cmu).copyquadrant(phi);
    if (diff != null) {
      double cphi = phi.normalized().x(), tphi = phi.tan();
      if (!tphi.isInfinite) {
        cmu = mu.x();
        cbeta = beta.x();
        diff = _fm1 * b / mr * _GeoMath.sq(cbeta / cmu) * (cbeta / cphi);
      } else {
        diff = _fm1 * mr / a;
      }
    }
    return _AuxAngleDiff(mu, diff);
  }

  double RectifyingRadius() {
    return _EllipticFunction.RG(_GeoMath.sq(_a), _GeoMath.sq(_b)) *
        4 /
        _GeoMath.pi();
  }

  // the function sqrt(1 + tphi^2), convert tan to sec
  static double sc(double tphi) {
    return _GeoMath.hypot(1.0, tphi);
  }

  // the function tphi / sqrt(1 + tphi^2), convert tan to sin
  static double sn(double tphi) {
    return tphi.isInfinite ? _copySign(1.0, tphi) : tphi / sc(tphi);
  }

  double atanhee(double tphi) {
    double s = _f <= 0 ? sn(tphi) : sn(_fm1 * tphi);
    return _f == 0
        ? s
        :
          // atanh(e * sphi) = asinh(e' * sbeta)
          (_f < 0 ? atan(_e * s) : _asinh(_e1 * s)) / _e;
  }

  _AuxAngleDiff Conformal(_AuxAngle phi, double? diff) {
    double tphi = phi.tan().abs(), tchi = tphi;
    if (!(!tphi.isFinite || tphi == 0 || _f == 0)) {
      double scphi = sc(tphi),
          sig = _sinh(_e2 * atanhee(tphi)),
          scsig = sc(sig);
      if (_f <= 0) {
        tchi = tphi * scsig - sig * scphi;
      } else {
        // The general expression for tchi is
        //   tphi * scsig - sig * scphi
        // This involves cancellation if f > 0, so change to
        //   (tphi - sig) * (tphi + sig) / (tphi * scsig + sig * scphi)
        // To control overflow, write as (sigtphi = sig / tphi)
        //   (tphi - sig) * (1 + sigtphi) / (scsig + sigtphi * scphi)
        double sigtphi = sig / tphi, tphimsig;
        if (sig < tphi / 2) {
          tphimsig = tphi - sig;
        } else {
          // Still have possibly dangerous cancellation in tphi - sig.
          //
          // Write tphi - sig = (1 - e) * Dg(1, e)
          //   Dg(x, y) = (g(x) - g(y)) / (x - y)
          //   g(x) = sinh(x * atanh(sphi * x))
          // Note sinh(atanh(sphi)) = tphi
          // Turn the crank on divided differences, substitute
          //   sphi = tphi/sc(tphi)
          //   atanh(x) = asinh(x/sqrt(1-x^2))
          double em1 =
                  _e2m1 / (1 + _e), // 1 - e
              atanhs =
                  _asinh(tphi), // atanh(sphi)
              scbeta =
                  sc(_fm1 * tphi), // sec(beta)
              scphibeta =
                  sc(tphi) / scbeta, // sec(phi)/sec(beta)
              atanhes =
                  _asinh(_e * tphi / scbeta), // atanh(e * sphi)
              t1 = (atanhs - _e * atanhes) / 2,
              t2 = _asinh(em1 * (tphi * scphibeta)) / em1,
              Dg =
                  _cosh((atanhs + _e * atanhes) / 2) *
                  (_sinh(t1) / t1) *
                  ((atanhs + atanhes) / 2 + (1 + _e) / 2 * t2);
          tphimsig = em1 * Dg; // tphi - sig
        }
        tchi = tphimsig * (1 + sigtphi) / (scsig + sigtphi * scphi);
      }
    }
    _AuxAngle chi = _AuxAngle(tchi).copyquadrant(phi);
    if (diff != null) {
      if (!tphi.isInfinite) {
        double cchi = chi.normalized().x(),
            cphi = phi.normalized().x(),
            cbeta = Parametric(phi).auxAngle.normalized().x();
        diff = _e2m1 * (cbeta / cchi) * (cbeta / cphi);
      } else {
        double ss = _f > 0 ? _sinh(_e * _asinh(_e1)) : _sinh(-_e * atan(_e));
        diff = _f > 0 ? 1 / (sc(ss) + ss) : sc(ss) - ss;
      }
    }
    return _AuxAngleDiff(chi, diff);
  }

  _AuxAngleDiff ToAuxiliary(int auxout, _AuxAngle phi, [double? diff]) {
    switch (auxout) {
      case _GEOGRAPHIC:
        if (diff != null) {
          diff = 1;
        }
        return _AuxAngleDiff(phi, diff);
      case _PARAMETRIC:
        return Parametric(phi, diff);
      case _RECTIFYING:
        return Rectifying(phi, diff);
      case _CONFORMAL:
        return Conformal(phi, diff);
      default:
        if (diff != null) {
          diff = double.nan;
        }
        return _AuxAngleDiff(_AuxAngle.NaN(), diff);
    }
  }

  _AuxAngleNiter FromAuxiliary(int auxin, _AuxAngle zeta, [int? niter]) {
    int n = 0;
    if (niter != null) {
      niter = n;
    }
    double tphi = _fm1;
    switch (auxin) {
      case _GEOGRAPHIC:
        return _AuxAngleNiter(zeta, niter);
      case _PARAMETRIC:
        return _AuxAngleNiter(_AuxAngle(zeta.y() / _fm1, zeta.x()), niter);
      case _RECTIFYING:
        tphi *= sqrt(_fm1);
        break;
      case _CONFORMAL:
        tphi *= _fm1;
        break;
      default:
        return _AuxAngleNiter(_AuxAngle.NaN(), niter);
    }

    // Drop through to solution by Newton's method
    double tzeta = zeta.tan().abs(), ltzeta = _log2(tzeta);
    if (!ltzeta.isFinite) {
      return _AuxAngleNiter(zeta, niter);
    }
    tphi = tzeta / tphi;
    double ltphi = _log2(tphi),
        bmin = min<double>(ltphi, bmin_),
        bmax = max<double>(ltphi, bmax_);
    for (int sign = 0, osign = 0, ntrip = 0; n < numit_;) {
      ++n;
      double diff = double.nan;
      var x = ToAuxiliary(auxin, _AuxAngle(tphi), diff);
      _AuxAngle zeta1 = x.auxAngle;
      diff = x.diff!;
      double tzeta1 = zeta1.tan(), ltzeta1 = _log2(tzeta1);
      // Convert derivative from dtan(zeta)/dtan(phi) to
      // dlog(tan(zeta))/dlog(tan(phi))
      diff *= tphi / tzeta1;
      osign = sign;
      if (tzeta1 == tzeta) {
        break;
      } else {
        if (tzeta1 > tzeta) {
          sign = 1;
          bmax = ltphi;
        } else {
          sign = -1;
          bmin = ltphi;
        }
      }
      double dltphi = -(ltzeta1 - ltzeta) / diff;
      ltphi += dltphi;
      tphi = _exp2(ltphi);
      if (!(dltphi.abs() >= tol_)) {
        ++n;
        // Final Newton iteration without the logs

        var x = ToAuxiliary(auxin, _AuxAngle(tphi), diff);
        zeta1 = x.auxAngle;
        diff = x.diff!;
        tphi -= (zeta1.tan() - tzeta) / diff;
        break;
      }
      if ((sign * osign < 0 && n - ntrip > 2) ||
          ltphi >= bmax ||
          ltphi <= bmin) {
        sign = 0;
        ntrip = n;
        ltphi = (bmin + bmax) / 2;
        tphi = _exp2(ltphi);
      }
    }
    if (niter != null) {
      niter = n;
    }
    return _AuxAngleNiter(_AuxAngle(tphi).copyquadrant(zeta), niter);
  }
}

class _AuxAngleDiff {
  final _AuxAngle auxAngle;
  final double? diff;

  _AuxAngleDiff(this.auxAngle, [this.diff]);
}

class _AuxAngleNiter {
  final _AuxAngle auxAngle;
  final int? niter;

  _AuxAngleNiter(this.auxAngle, [this.niter]);
}
