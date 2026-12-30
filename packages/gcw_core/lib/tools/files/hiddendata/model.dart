/// Versteckte Daten: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// [secret] und [text] werden beim Verstecken an [file] gehängt.
typedef HiddenDataModel = ({FileValue file, FileValue? secret, String text});
