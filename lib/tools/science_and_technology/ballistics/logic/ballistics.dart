import 'dart:math';

part 'package:gc_wizard/tools/science_and_technology/ballistics/logic/ballistics_datatypes.dart';

OutputBallistics calculateBallisticsNoDrag({
  required BALLISTICS_DATA_MODE dataMode,
  required double velocity,
  required double angle,
  required double acceleration,
  required double startHeight,
  required double duration,
  required double distance,
}) {
  // https://de.wikipedia.org/wiki/Wurfparabel
  // http://www.dsemmler.de/Software/OnlineApps/SchieferWurf.php

  double time = 0.0;
  double height = 0.0;
  double maxSpeed = 0.0;
  double maxHeight = 0.0;

  angle = angle * pi / 180;

  switch (dataMode) {
    case BALLISTICS_DATA_MODE.ANGLE_DURATION_TO_DISTANCE_VELOCITY:
      velocity = acceleration * duration / 2 / sin(angle);
      distance = velocity * cos(angle) * duration;
      break;
    case BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION:
      duration = velocity * 2 * sin(angle) / acceleration;
      distance = velocity * cos(angle) * duration;
      break;
    case BALLISTICS_DATA_MODE.ANGLE_DISTANCE_TO_DURATION_VELOCITY:
      velocity = sqrt(distance * acceleration / 2 / sin(angle) / cos(angle));
      duration = distance / velocity / cos(angle);
      break;
    case BALLISTICS_DATA_MODE.DURATION_DISTANCE_TO_ANGLE_VELOCITY:
      angle = atan(acceleration * duration * duration / distance / 2);
      velocity = distance / duration / cos(angle);
      break;
    case BALLISTICS_DATA_MODE.DURATION_VELOCITY_TO_ANGLE_DISTANCE:
      angle = asin(duration * acceleration / velocity / 2);
      distance = duration * velocity * cos(angle);
      break;
    case BALLISTICS_DATA_MODE.VELOCITY_DISTANCE_TO_ANGLE_DURATION:
      angle = asin(distance * acceleration / velocity / velocity) / 2;
      duration = distance / velocity / cos(angle);
      break;
  }
  double v0x = velocity * cos(angle);
  double v0y = velocity * sin(angle);

  height = v0y * v0y / 2 / acceleration;
  maxHeight = startHeight + height;
  time = sqrt(2 * height / acceleration) + sqrt(2 * maxHeight / acceleration);
  distance = time * v0x;
  maxSpeed = sqrt(2 * acceleration * maxHeight + v0x * v0x);

  return OutputBallistics(
      Time: time,
      maxHeight: maxHeight,
      Distance: distance,
      maxSpeed: maxSpeed,
      Speed: velocity,
      Angle: angle * 180 / pi);
}

OutputBallistics calculateBallisticsNewton(
    {required double V0,
    required double Winkel,
    required double g,
    required double startHeight,
    required double Masse,
    required double a,
    required double cw,
    required double rho,
    required BALLISTICS_DATA_MODE dataMode}) {
// Newton    https://matheplanet.com/default3.html?call=article.php%3fsid=735&ref=http://www.google.ch/search%3fhlX=de%2526qX=Schiefer+wurf+F+%253D+k+*+v%255E2%2526metaX=
// https://www.geogebra.org/m/tEypsSwj#material/UCbRqoGb

// Source code from Thomas KoenigDickbauch" Bornhaupt from his software "Mopsos"
// procedure TGC_Wurf.OnButtonCalcClick(Sender: TObject);
// // http://www.matheplanet.com/matheplanet/nuke/html/article.php?sid=735
// //const
// //   g = 9.81;
// //   g = 9.80620;
// //   rho = 1.293;
// var
//    V0, Winkel: double;
//    Masse, A, Cw: double;
//    T, H, W: double;
//    k: double;
//    g: double;
//    rho: double;
//
//    Voo: double; // V-Undendlich
//    Vxo: double; // Vx Start
//    Vyo: double; // Vx Start
//    Tu: double; // Zeit bis Scheitel
//
//    // iteratinswerte
//    T1, T2, Tm: double;
//    H1, H2, Hm: double;
//
//    function XofT(T: double): double;
//    begin
//       result := Voo * Voo / g * ln(1 + Vxo * g * t / Voo / Voo);
//    end;
//
//    function YofTup(T: double): double;
//    begin
//       result := Voo * Voo / g * (ln(cos(g * (Tu - T) / Voo)) - ln(cos(g * Tu / Voo)));
//    end;
//
//    function YofTdown(T: double): double;
//    begin
//       result := Voo * Voo / g * (-g * (T - Tu) / Voo - ln((1 + exp(-2 * g * (T - Tu) / Voo)) / 2 * cos(g * Tu / Voo)));
//    end;
//
// begin
//    DecimalSeparator := '.';
//    ThousandSeparator := #0;
//    try
//       V0 := StrToFloatDef(Edits[0].Text, 0);
//       Winkel := StrToFloatDef(Edits[1].Text, 0);
//       G:=StrToFloatDef(Edits[2].Text, 9.81);
//
//       Vyo := V0 * sin(Winkel / 180 * pi);
//       Vxo := V0 * cos(Winkel / 180 * pi);
//       if Checkboxs[0].Check then begin
//
//          Masse := StrToFloatDef(Edits[3].Text, 0) / 1000;
//          Cw := StrToFloatDef(Edits[4].Text, 0);
//          A := power(StrToFloatDef(Edits[5].Text, 0) / 2, 2) * Pi;
//          rho := StrToFloatDef(Edits[6].Text, 1.293);
//
//          k := 1 / 2 * rho * cW * A;
//
//          Voo := sqrt(Masse * g / k);
//          Tu := Voo / g * arctan(Vyo / Voo);
//
//          H := YofTup(Tu);
//          T := Tu;
//          T1 := Tu;
//          T2 := Tu * 1.5;
//          H1 := YofTdown(T1);
//          H2 := YofTdown(T2);
//          while H2 > 0 do begin
//             T1 := T2;
//             H1 := H2;
//             T2 := T2 + Tu / 2;
//             H2 := YofTdown(T2);
//          end;
//
//          repeat
//             Tm := (T1 + T2)/2;
//             Hm := YofTdown(Tm);
//             if Hm > 0 then begin
//                T1 := Tm;
//             end
//             else begin
//                T2 := Tm;
//             end;
//          until abs(Hm) < 0.01;
//          T := (T1 + T2) / 2;
//          W := XofT(T);
//       end
//       else begin
//
//          Tu := Vyo / g;
//
//          H := -1 / 2 * g * tu * tu + Vyo * tu;
//          T := 2 * Vyo / g;
//          W := Vxo * T;
//
//       end;
//       Edits[7].Text := Format('%.1f s', [round(T * 10) / 10]);
//       Edits[8].Text := Format('%.1f m', [round(H * 10) / 10]);
//       Edits[9].Text := Format('%.1f m', [round(W * 10) / 10]);
//    except
//       AppErrorBox(Texte[136]);
//    end;
// end;

  double maxSpeed = -1.0;

  double T = 0.0; // Time
  double H = 0.0; // Height
  double W = 0.0; // Width,
  double k = 0.0;
  double Voo = 0.0; // V unendlich
  double Vxo = 0.0; // Vx Start
  double Vyo = 0.0; // Vx Start
  double Tu = 0.0; // Zeit bis Scheitel

  // iterationswerte
  double T1, T2, Tm, H2, Hm;

  double XofT(double T) {
    return Voo * Voo / g * log(1 + Vxo * g * T / (Voo * Voo));
  }

  double YofTup(double T) {
    return Voo * Voo / g * log(cos(g * (Tu - T) / Voo) / cos(g * Tu / Voo));
  }

  double YofTdown(double T) {
   return Voo * Voo / g * (-g * (T - Tu) / Voo - log((1 + exp(-2 * g * (T - Tu) / Voo)) / 2 * cos(g * Tu / Voo)));
  }

  Vyo = V0 * sin(Winkel / 180 * pi);
  Vxo = V0 * cos(Winkel / 180 * pi);

  if (a == 0 || rho == 0 || Masse == 0) {
    return OutputBallistics(Time: 0.0, maxHeight: 0.0, Distance: 0.0, maxSpeed: 0.0, Speed: 0.0, Angle: 0.0);
  }

  a = (a * a * pi) / 4;
  k = rho * cw * a / 2;

  Voo = sqrt(Masse * g / k);
  Tu = Voo / g * atan(Vyo / Voo); // Time of Scheitelpunkt

  H = YofTup(Tu); // Height at Scheitelpunkt

  T = Tu;
  T1 = Tu;
  T2 = Tu * 1.5;
  H2 = YofTdown(T2);
  while (H2 > 0) {
    T1 = T2;
    T2 += Tu / 2;
    H2 = YofTdown(T2);
  }

  do {
    Tm = (T1 + T2) / 2;
    Hm = YofTdown(Tm);
    if (Hm > 0) {
      T1 = Tm;
    } else {
      T2 = Tm;
    }
  } while (Hm.abs() > 0.01);
  T = (T1 + T2) / 2;
  W = XofT(T);

  return OutputBallistics(Time: T, maxHeight: H, Distance: W, maxSpeed: maxSpeed, Speed: V0, Angle: 0.0);
}

/// Schiefer Wurf mit Stokes'scher (linearer) Reibung: F_R = -k * v
///
/// Reibungskoeffizient: k   = 0.5 * cw * rho * A   (als lineare Konstante, kg/s)
/// Zeitkonstante:       tau = m / k
/// Grenzgeschwindigkeit vT  = g * tau
///
/// Analytische Lösung von  m*x'' = -k*x'  und  m*y'' = -k*y' - m*g :
///   x(t)  = vx0 * tau * (1 - e^(-t/tau))
///   y(t)  = h0 + tau * (vy0 + vT) * (1 - e^(-t/tau)) - vT * t
///   vx(t) = vx0 * e^(-t/tau)
///   vy(t) = (vy0 + vT) * e^(-t/tau) - vT
///
/// Ist k = 0, wird automatisch der Wurf im Vakuum gerechnet.
///
/// Eingaben je nach [dataMode]:
///   ANGLE_VELOCITY_TO_DISTANCE_DURATION : Winkel, V0
///   ANGLE_DURATION_TO_DISTANCE_VELOCITY : Winkel, duration
///   ANGLE_DISTANCE_TO_DURATION_VELOCITY : Winkel, distance
///   DURATION_DISTANCE_TO_ANGLE_VELOCITY : duration, distance
///   DURATION_VELOCITY_TO_ANGLE_DISTANCE : duration, V0
///   VELOCITY_DISTANCE_TO_ANGLE_DURATION : V0, distance  (liefert die flache Bahn)
///
/// Ausgabe: Time = Flugdauer [s], Distance = Wurfweite [m], maxHeight [m],
///          Speed = Abwurfgeschwindigkeit [m/s], maxSpeed = max. Geschwindigkeit
///          entlang der Bahn [m/s], Angle = Abwurfwinkel [°].
/// Ist eine Aufgabe nicht lösbar, sind alle Werte NaN.
OutputBallistics calculateBallisticsStokes(
    {required double V0,
      required double Winkel,
      required double g,
      required double startHeight,
      required double Masse,
      required double a,
      required double cw,
      required double rho,
      required BALLISTICS_DATA_MODE dataMode,
      double duration = 0.0,
      double distance = 0.0}) {
  final double k = 0.5 * cw * rho * a;
  final _Model model = _Model(
    g: g,
    h0: startHeight,
    tau: (k > 0 && Masse > 0) ? Masse / k : double.infinity,
  );

  const double deg = pi / 180.0;
  double v0 = double.nan;
  double alpha = double.nan; // rad

  switch (dataMode) {
    case BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION:
      v0 = V0;
      alpha = Winkel * deg;
      break;

    case BALLISTICS_DATA_MODE.ANGLE_DURATION_TO_DISTANCE_VELOCITY:
      alpha = Winkel * deg;
      v0 = _solve((v) => model.fly(v, alpha).time - duration, 0.0, 10.0);
      break;

    case BALLISTICS_DATA_MODE.ANGLE_DISTANCE_TO_DURATION_VELOCITY:
      alpha = Winkel * deg;
      v0 = _solve((v) => model.fly(v, alpha).distance - distance, 0.0, 10.0);
      break;

    case BALLISTICS_DATA_MODE.DURATION_DISTANCE_TO_ANGLE_VELOCITY:
      {
        // geschlossen lösbar: x(T) = D und y(T) = 0 nach vx0, vy0 auflösen
        if (duration <= 0) return _invalid();
        double vx0, vy0;
        if (model.drag) {
          final double c = model.tau * (1 - exp(-duration / model.tau));
          final double vT = g * model.tau;
          vx0 = distance / c;
          vy0 = (vT * duration - startHeight) / c - vT;
        } else {
          vx0 = distance / duration;
          vy0 = (0.5 * g * duration * duration - startHeight) / duration;
        }
        v0 = sqrt(vx0 * vx0 + vy0 * vy0);
        alpha = atan2(vy0, vx0);
      }
      break;

    case BALLISTICS_DATA_MODE.DURATION_VELOCITY_TO_ANGLE_DISTANCE:
    // Flugdauer wächst monoton mit dem Winkel (-90° … +90°)
      v0 = V0;
      alpha = _bisect((al) => model.fly(V0, al).time - duration, -pi / 2, pi / 2);
      break;

    case BALLISTICS_DATA_MODE.VELOCITY_DISTANCE_TO_ANGLE_DURATION:
    // Weite ist nicht monoton im Winkel: Optimum suchen, dann flache Lösung
      {
        v0 = V0;
        final double alphaOpt = _goldenMax((al) => model.fly(V0, al).distance, -pi / 2, pi / 2);
        alpha = _bisect((al) => model.fly(V0, al).distance - distance, -pi / 2, alphaOpt);
      }
      break;
  }

  if (v0.isNaN || alpha.isNaN || v0 < 0) return _invalid();

  final _Flight f = model.fly(v0, alpha);
  return OutputBallistics(
    Time: f.time,
    Distance: f.distance,
    maxHeight: f.maxHeight,
    Speed: v0,
    maxSpeed: f.maxSpeed,
    Angle: alpha / deg,
  );
}

// ---------------------------------------------------------------------------

class _Flight {
  final double time, distance, maxHeight, maxSpeed;
  _Flight(this.time, this.distance, this.maxHeight, this.maxSpeed);
}

class _Model {
  final double g, h0, tau; // tau = infinity -> keine Reibung
  _Model({required this.g, required this.h0, required this.tau});

  bool get drag => tau.isFinite;

  double x(double t, double vx0) => drag ? vx0 * tau * (1 - exp(-t / tau)) : vx0 * t;

  double y(double t, double vy0) => drag
      ? h0 + tau * (vy0 + g * tau) * (1 - exp(-t / tau)) - g * tau * t
      : h0 + vy0 * t - 0.5 * g * t * t;

  double vx(double t, double vx0) => drag ? vx0 * exp(-t / tau) : vx0;

  double vy(double t, double vy0) => drag ? (vy0 + g * tau) * exp(-t / tau) - g * tau : vy0 - g * t;

  double peakTime(double vy0) {
    if (vy0 <= 0) return 0.0;
    return drag ? tau * log(1 + vy0 / (g * tau)) : vy0 / g;
  }

  _Flight fly(double v0, double alpha) {
    final double vx0 = v0 * cos(alpha);
    final double vy0 = v0 * sin(alpha);

    final double tPeak = peakTime(vy0);
    final double maxHeight = y(tPeak, vy0);

    // Aufschlagzeit y(t) = 0 per Bisektion
    double tLand = 0.0;
    if (maxHeight > 0) {
      double hi = max(tPeak, 1e-3);
      int guard = 0;
      while (y(hi, vy0) > 0 && guard++ < 200) {
        hi *= 2;
      }
      tLand = _bisect((t) => y(t, vy0), tPeak, hi);
    }

    double speed(double t) => sqrt(pow(vx(t, vx0), 2) + pow(vy(t, vy0), 2));
    double maxSpeed = max(v0, speed(tLand));
    const int steps = 500;
    for (int i = 1; i < steps; i++) {
      maxSpeed = max(maxSpeed, speed(tLand * i / steps));
    }

    return _Flight(tLand, x(tLand, vx0), maxHeight, maxSpeed);
  }
}

/// Nullstelle von f auf [lo, hi] (Vorzeichenwechsel vorausgesetzt), sonst NaN.
double _bisect(double Function(double) f, double lo, double hi) {
  double flo = f(lo);
  final double fhi = f(hi);
  if (flo == 0) return lo;
  if (fhi == 0) return hi;
  if (flo.sign == fhi.sign) return double.nan;
  for (int i = 0; i < 200; i++) {
    final double mid = 0.5 * (lo + hi);
    final double fmid = f(mid);
    if (fmid.sign == flo.sign) {
      lo = mid;
      flo = fmid;
    } else {
      hi = mid;
    }
    if ((hi - lo).abs() < 1e-12) break;
  }
  return 0.5 * (lo + hi);
}

/// Sucht von [lo] aus ein Intervall mit Vorzeichenwechsel (hi wird verdoppelt)
/// und bestimmt darin die Nullstelle.
double _solve(double Function(double) f, double lo, double hi) {
  final double flo = f(lo);
  for (int i = 0; i < 60; i++) {
    if (f(hi).sign != flo.sign) return _bisect(f, lo, hi);
    hi *= 2;
  }
  return double.nan;
}

/// Maximum einer unimodalen Funktion per Goldenem Schnitt.
double _goldenMax(double Function(double) f, double lo, double hi) {
  const double r = 0.6180339887498949;
  double c = hi - r * (hi - lo);
  double d = lo + r * (hi - lo);
  for (int i = 0; i < 200 && (hi - lo).abs() > 1e-10; i++) {
    if (f(c) > f(d)) {
      hi = d;
    } else {
      lo = c;
    }
    c = hi - r * (hi - lo);
    d = lo + r * (hi - lo);
  }
  return 0.5 * (lo + hi);
}

OutputBallistics _invalid() => OutputBallistics(
  Time: double.nan,
  Distance: double.nan,
  maxHeight: double.nan,
  Speed: double.nan,
  maxSpeed: double.nan,
  Angle: double.nan,
);
