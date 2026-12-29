/// Klappentelegraf von Niclas Edelcrantz (Schweden, 1795): geprüfte Eingabe.
library;

import '../../../domain/optical_telegraphs/telegraph_book.dart';

/// Text oder Zeichen, je nach Richtung.
typedef EdelcrantzModel = ({String input, TelegraphBook book, bool night});
