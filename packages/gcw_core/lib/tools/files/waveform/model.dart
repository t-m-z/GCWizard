/// Wellenform einer Tondatei: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// [threshold]: ab wie viel Prozent zwischen leise und laut ein Ton gilt.
/// [dot]: Länge eines Punktes in Millisekunden, 0 heißt selbst bestimmen.
typedef WaveformModel = ({FileValue file, int threshold, int dot});
