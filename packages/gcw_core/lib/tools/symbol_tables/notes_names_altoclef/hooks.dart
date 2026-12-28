/// Notennamen: nach Vorzeichen, dann Nummer (BODY-010).
library;

import '../../../src/symbols.dart';
import '../_common/sorts.dart';

const symbolTableHooks = SymbolTableHooks(sortHook: sortNoteNames);
