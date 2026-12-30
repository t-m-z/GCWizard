/// Erkennt Bilder am Inhalt, damit die App eine Vorschau zeigen kann.
library;

import '../domain/images/image_file.dart';
import 'files.dart';

/// Ist [file] ein Bild? Name und MIME-Typ zählen nicht, nur der Dateianfang.
bool isPicture(FileValue file) => imageTypeOf(file.bytes) != null;
