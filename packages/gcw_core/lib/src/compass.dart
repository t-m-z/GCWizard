/// Kompassrose: die 32 Himmelsrichtungen mit ihrer Peilung in Grad.
library;

final class CompassPoint {
  /// Textschlüssel der Abkürzung, etwa „NO“.
  final String symbolKey;

  /// Textschlüssel des Namens, etwa „Nordost“.
  final String nameKey;
  final double degrees;

  const CompassPoint(this.symbolKey, this.nameKey, this.degrees);
}

/// Im Uhrzeigersinn ab Norden, je 11,25° weiter.
const List<CompassPoint> compassRose = [
  CompassPoint('compass.n', 'compass.n_name', 0.0),
  CompassPoint('compass.nbe', 'compass.nbe_name', 11.25),
  CompassPoint('compass.nne', 'compass.nne_name', 22.5),
  CompassPoint('compass.nebn', 'compass.nebn_name', 33.75),
  CompassPoint('compass.ne', 'compass.ne_name', 45.0),
  CompassPoint('compass.nebe', 'compass.nebe_name', 56.25),
  CompassPoint('compass.ene', 'compass.ene_name', 67.5),
  CompassPoint('compass.ebn', 'compass.ebn_name', 78.75),
  CompassPoint('compass.e', 'compass.e_name', 90.0),
  CompassPoint('compass.ebs', 'compass.ebs_name', 101.25),
  CompassPoint('compass.ese', 'compass.ese_name', 112.5),
  CompassPoint('compass.sebe', 'compass.sebe_name', 123.75),
  CompassPoint('compass.se', 'compass.se_name', 135.0),
  CompassPoint('compass.sebs', 'compass.sebs_name', 146.25),
  CompassPoint('compass.sse', 'compass.sse_name', 157.5),
  CompassPoint('compass.sbe', 'compass.sbe_name', 168.75),
  CompassPoint('compass.s', 'compass.s_name', 180.0),
  CompassPoint('compass.sbw', 'compass.sbw_name', 191.25),
  CompassPoint('compass.ssw', 'compass.ssw_name', 202.5),
  CompassPoint('compass.swbs', 'compass.swbs_name', 213.75),
  CompassPoint('compass.sw', 'compass.sw_name', 225.0),
  CompassPoint('compass.swbw', 'compass.swbw_name', 236.25),
  CompassPoint('compass.wsw', 'compass.wsw_name', 247.5),
  CompassPoint('compass.wbs', 'compass.wbs_name', 258.75),
  CompassPoint('compass.w', 'compass.w_name', 270.0),
  CompassPoint('compass.wbn', 'compass.wbn_name', 281.25),
  CompassPoint('compass.wnw', 'compass.wnw_name', 292.5),
  CompassPoint('compass.nwbw', 'compass.nwbw_name', 303.75),
  CompassPoint('compass.nw', 'compass.nw_name', 315.0),
  CompassPoint('compass.nwbn', 'compass.nwbn_name', 326.25),
  CompassPoint('compass.nnw', 'compass.nnw_name', 337.5),
  CompassPoint('compass.nbw', 'compass.nbw_name', 348.75),
];

/// Himmelsrichtung, die genau auf [degrees] liegt; `null` dazwischen.
/// 405° und -315° sind wie 45° Nordost.
CompassPoint? compassPointAt(double degrees) {
  if (!degrees.isFinite) return null;
  final turned = degrees % 360;
  for (final point in compassRose) {
    if (point.degrees == turned) return point;
  }
  return null;
}
