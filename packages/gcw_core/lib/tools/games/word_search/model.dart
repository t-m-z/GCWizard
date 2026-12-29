/// Wörter in einem Buchstabengitter suchen: geprüfte Eingabe.
library;

import 'logic/word_grid.dart';

typedef WordSearchModel = ({
  WordGrid grid,
  List<String> words,
  Set<SearchDirection> directions,
  bool reverse,
  GapMode gaps,
});
