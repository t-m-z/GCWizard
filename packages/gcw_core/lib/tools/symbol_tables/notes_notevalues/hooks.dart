/// Notenwerte: erst ohne Punkt, dann große Werte zuerst (BODY-010).
library;

import '../../../src/symbols.dart';
import '../_common/sorts.dart';

const symbolTableHooks = SymbolTableHooks(sortHook: sortNoteValues);
