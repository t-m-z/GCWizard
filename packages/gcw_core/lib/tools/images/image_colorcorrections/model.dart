/// Farbkorrektur: geprüfte Eingabe.
library;

import '../../../src/files.dart';
import 'logic/adjust.dart';

typedef ImageColorcorrectionsModel = ({
  FileValue file,
  bool preview,
  double edges,
  Adjustment adjustment,
});
