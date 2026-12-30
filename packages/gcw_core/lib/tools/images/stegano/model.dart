/// LSB-Steganografie: geprüfte Eingabe.
library;

import '../../../src/files.dart';

/// [message] gibt es nur beim Verstecken.
typedef SteganoModel = ({FileValue file, String message, String key});
