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
  // The flight ends on the ground, startHeight below the start.


  angle = angle * pi / 180;

  // vertical velocity for a flight of the given duration
  double verticalVelocity(double duration) => acceleration * duration / 2 - startHeight / duration;

  switch (dataMode) {
    case BALLISTICS_DATA_MODE.ANGLE_DURATION_TO_DISTANCE_VELOCITY:
      velocity = verticalVelocity(duration) / sin(angle);
      break;
    case BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION:
      break;
    case BALLISTICS_DATA_MODE.ANGLE_DISTANCE_TO_DURATION_VELOCITY:
      velocity = distance / cos(angle) * sqrt(acceleration / 2 / (startHeight + distance * tan(angle)));
      break;
    case BALLISTICS_DATA_MODE.DURATION_DISTANCE_TO_ANGLE_VELOCITY:
      var vertical = verticalVelocity(duration);
      var horizontal = distance / duration;
      angle = atan2(vertical, horizontal);
      velocity = sqrt(vertical * vertical + horizontal * horizontal);
      break;
    case BALLISTICS_DATA_MODE.DURATION_VELOCITY_TO_ANGLE_DISTANCE:
      angle = asin(verticalVelocity(duration) / velocity);
      break;
    case BALLISTICS_DATA_MODE.VELOCITY_DISTANCE_TO_ANGLE_DURATION:
      // quadratic equation for tan(angle), the smaller angle of two
      var drop = acceleration * distance * distance / 2 / velocity / velocity;
      var root = sqrt(distance * distance - 4 * drop * (drop - startHeight));
      angle = distance == 0 ? 0 : atan((distance - root) / 2 / drop);
      break;
  }
  double v0x = velocity * cos(angle);
  double v0y = velocity * sin(angle);

  double maxHeight = startHeight + (v0y > 0 ? v0y * v0y / 2 / acceleration : 0);
  double landingSpeed = sqrt(v0y * v0y + 2 * acceleration * startHeight);
  double time = v0y / acceleration + landingSpeed / acceleration;
  distance = time * v0x;
  double maxSpeed = sqrt(landingSpeed * landingSpeed + v0x * v0x);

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

  double Vyo = V0 * sin(Winkel / 180 * pi); // Vy Start
  double Vxo = V0 * cos(Winkel / 180 * pi); // Vx Start

  if (a == 0 || rho == 0 || Masse == 0) {
    return OutputBallistics(Time: 0.0, maxHeight: 0.0, Distance: 0.0, maxSpeed: 0.0, Speed: 0.0, Angle: 0.0);
  }

  a = (a * a * pi) / 4;
  double k = rho * cw * a / 2;
  if (k == 0) {
    return calculateBallisticsNoDrag(
        dataMode: BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION,
        velocity: V0, angle: Winkel, acceleration: g, startHeight: startHeight, duration: 0, distance: 0);
  }

  double Voo = sqrt(Masse * g / k); // V unendlich
  double scale = Voo * Voo / g;
  double rising = max(0, Vyo);
  double Tu = Voo / g * atan(rising / Voo); // Zeit bis Scheitel
  double H = startHeight + scale / 2 * log(1 + pow(rising / Voo, 2)); // Height at Scheitelpunkt

  // Vertical speed at the start of the fall and on the ground, in units of Voo
  double start = max(0, -Vyo) / Voo;
  double end = sqrt(1 + (start * start - 1) * exp(-2 * H / scale));
  double T = Tu + Voo / g * (log((1 + end) / (1 + start)) + H / scale); // Time
  double W = scale * log(1 + Vxo * T / scale); // Width

  double landingX = Vxo / (1 + Vxo * T / scale);
  double landingY = Voo * end;
  double maxSpeed = max(V0, sqrt(landingX * landingX + landingY * landingY));

  return OutputBallistics(Time: T, maxHeight: H, Distance: W, maxSpeed: maxSpeed, Speed: V0, Angle: 0.0);
}
