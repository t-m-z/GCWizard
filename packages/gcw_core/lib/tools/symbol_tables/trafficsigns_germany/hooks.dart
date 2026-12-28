/// Verkehrszeichen: nach Nummer, Unternummer und Variante (BODY-010).
library;

import '../../../src/symbols.dart';
import '../_common/sorts.dart';

const symbolTableHooks = SymbolTableHooks(sortHook: sortGermanTrafficSigns);
