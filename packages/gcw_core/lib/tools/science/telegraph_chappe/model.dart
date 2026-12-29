/// Flügeltelegraf von Claude Chappe (Frankreich, 1792): geprüfte Eingabe.
library;

import '../../../domain/optical_telegraphs/display_code.dart';

/// Text oder Zeichen, je nach Richtung. Mit [numbers] stehen Zahlen im Text.
typedef ChappeModel = ({String input, DisplayCode code, bool numbers});
