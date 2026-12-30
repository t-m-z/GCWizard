/// Multitool: Modell (mehrere Decoder gleichzeitig, wie im Bestand).
library;

import '../../../src/ellipsoid.dart';

typedef MultiToolModel = ({
  String input,
  String key,
  String decoders,
  Ellipsoid ellipsoid,
});
