/// Dateien und Bilder im Kern: `FileValue`, `AssetRef`, `AssetStore`
/// (ADR-0052, TOOL-054…, NAV-029, A-37).
///
/// **Die Idee in einem Satz:** Ein Tool bekommt eine Datei als `FileValue`
/// (Name + Bytes). Zwischen Tools und in Tabs wandert aber nie der Inhalt,
/// sondern nur ein kleiner Verweis, der `AssetRef`. Die Bytes liegen im
/// Arbeitsspeicher des Tabs (`AssetStore`) und verschwinden mit ihm.
///
/// | Typ          | Was es ist                          | Wohin darf es?                 |
/// |--------------|-------------------------------------|--------------------------------|
/// | `FileValue`  | Name, Bytes, optional MIME          | in den Lauf (`FieldValues.file`) |
/// | `AssetRef`   | Verweis: ID, Name, MIME, Größe      | Tab-Record, Verlauf, Frame-Werte |
/// | `AssetStore` | RAM-Speicher eines Tabs             | nie auf Platte, nie ins JSON   |
///
/// Alles hier ist flutterfrei (P2): `dart:typed_data` und `dart:convert`
/// reichen. Die Dateiauswahl (Plattform) ist **nicht** Teil des Kerns.
library;

import 'dart:convert';
import 'dart:typed_data';

/// Eine Datei im Arbeitsspeicher.
///
/// `toJson` liefert **nur Metadaten** (Name, Größe, MIME). So kann ein
/// versehentliches `jsonEncode(values)` (Tab, Verlauf, Vergleich zweier
/// `OpenToolAction`) nie den Inhalt in den Speicher schreiben (NAV-029).
/// Der Eingabe-Weg des Servers (`{"name","data"}` in Base64) ist ein anderes
/// Format und wird von `validateValues` gelesen, nicht von `toJson`.
final class FileValue {
  final String name;
  final Uint8List bytes;

  /// Vom Absender behauptet, nicht geprüft (TOOL-057). `null` = unbekannt.
  final String? mime;

  /// Derselbe Ton als WAV, wenn der Host ihn entpackt hat (`src/sound.dart`).
  final Uint8List? wav;

  FileValue(this.name, this.bytes, {this.mime, this.wav});

  int get size => bytes.length;

  /// Endung in Kleinbuchstaben ohne Punkt; leer, wenn der Name keine hat.
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 || dot == name.length - 1
        ? ''
        : name.substring(dot + 1).toLowerCase();
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'size': size,
    if (mime != null) 'mime': mime,
  };

  @override
  String toString() => 'FileValue($name, $size B)';
}

/// Verweis auf eine Datei im `AssetStore` eines Tabs (NAV-029).
///
/// Er ist klein, JSON-fähig und darf gespeichert werden. Nach einem Neustart
/// zeigt er auf nichts mehr: `AssetStore.resolve` liefert `null`, die UI sagt
/// „Datei nicht mehr da“ (kein Fehler-Dialog, NAV-037).
final class AssetRef {
  final String id;
  final String name;
  final String? mime;
  final int size;

  const AssetRef(this.id, {required this.name, required this.size, this.mime});

  Map<String, Object?> toJson() => {
    'asset': id,
    'name': name,
    'size': size,
    if (mime != null) 'mime': mime,
  };

  /// Liest einen `AssetRef` aus einem `AssetRef` oder seiner JSON-Form
  /// (`{"asset": …}`); alles andere ergibt `null`.
  static AssetRef? tryParse(Object? raw) {
    if (raw is AssetRef) return raw;
    if (raw is! Map) return null;
    final id = raw['asset'];
    final name = raw['name'];
    final size = raw['size'];
    final mime = raw['mime'];
    if (id is! String || name is! String || size is! int) return null;
    return AssetRef(
      id,
      name: name,
      size: size,
      mime: mime is String ? mime : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AssetRef &&
      other.id == id &&
      other.name == name &&
      other.size == size &&
      other.mime == mime;

  @override
  int get hashCode => Object.hash(id, name, size, mime);

  @override
  String toString() => 'AssetRef($id, $name, $size B)';
}

/// RAM-Speicher **eines Tabs** für Dateien (A-37, NAV-029).
///
/// - nicht serialisiert, nie auf Platte (NAV-035);
/// - `clear()` beim Schließen des Tabs gibt alles frei (NAV-036);
/// - Verweise gelten nur hier: `namespace` macht die IDs je Speicher
///   verschieden, ein Verweis aus Tab A löst sich in Tab B **nicht** auf.
final class AssetStore {
  /// [namespace] muss je Speicher und je Prozesslauf verschieden sein (die App
  /// nimmt `newId()`); sonst könnte ein alter Verweis nach einem Neustart auf
  /// eine neue, fremde Datei zeigen.
  AssetStore({this.namespace = 'a'});

  final String namespace;
  final Map<String, FileValue> _files = {};
  int _next = 0;

  int get count => _files.length;

  /// Summe der Bytes aller Dateien (für Anzeige und Tests).
  int get totalBytes => _files.values.fold(0, (sum, f) => sum + f.size);

  /// Legt die Datei ab und liefert den Verweis.
  AssetRef put(FileValue file) {
    final id = '$namespace-${_next++}';
    _files[id] = file;
    return AssetRef(id, name: file.name, size: file.size, mime: file.mime);
  }

  /// Die Datei zum Verweis oder `null` (fremder Speicher, freigegeben,
  /// Neustart). Name und Größe müssen passen: Ein veralteter Verweis löst sich
  /// nie in eine **andere** Datei auf.
  FileValue? resolve(AssetRef ref) {
    final file = _files[ref.id];
    if (file == null || file.name != ref.name || file.size != ref.size) {
      return null;
    }
    return file;
  }

  void release(String id) => _files.remove(id);

  /// Gibt alles frei (Tab schließen).
  void clear() => _files.clear();

  /// Werte **nach außen** (Tab-Record, Frame, Verlauf): jede `FileValue`
  /// wird abgelegt und durch ihren `AssetRef` ersetzt. Alles andere bleibt.
  Map<String, Object?> keep(Map<String, Object?> values) => {
    for (final MapEntry(:key, :value) in values.entries)
      key: value is FileValue ? put(value) : value,
  };

  /// Werte **in den Lauf**: jeder auflösbare `AssetRef` (auch in JSON-Form)
  /// wird zur `FileValue`. Nicht auflösbare bleiben `AssetRef`; die
  /// Feldprüfung meldet sie als `error_file_gone`.
  Map<String, Object?> load(Map<String, Object?> values) => {
    for (final MapEntry(:key, :value) in values.entries) key: _loadOne(value),
  };

  Object? _loadOne(Object? value) {
    final ref = AssetRef.tryParse(value);
    if (ref == null) return value;
    return resolve(ref) ?? ref;
  }

  /// Kopiert die in [values] verwiesenen Dateien aus [from] hierher
  /// („In neuen Tab kopieren“) und liefert die Werte mit neuen Verweisen.
  /// Verweise, die [from] nicht kennt, bleiben unverändert (sie sind dann
  /// auch dort „nicht mehr da“).
  Map<String, Object?> adopt(Map<String, Object?> values, AssetStore from) => {
    for (final MapEntry(:key, :value) in values.entries)
      key: _adoptOne(value, from),
  };

  Object? _adoptOne(Object? value, AssetStore from) {
    final ref = AssetRef.tryParse(value);
    if (ref == null) return value;
    final file = from.resolve(ref);
    return file == null ? ref : put(file);
  }
}

/// Liest die Server-Eingabeform einer Datei: `{"name": …, "data": <Base64>,
/// "mime": …}` (BUILD-029). `null` bei jeder Abweichung (Typ, Base64, Name).
FileValue? fileFromJson(Map<Object?, Object?> json) {
  final name = json['name'];
  final data = json['data'];
  final mime = json['mime'];
  if (name is! String || name.isEmpty || data is! String) return null;
  if (mime != null && mime is! String) return null;
  try {
    return FileValue(
      name,
      Uint8List.fromList(base64Decode(data)),
      mime: mime as String?,
    );
  } on FormatException {
    return null;
  }
}

/// Ausgabeform für JSON (Server): Metadaten plus Base64 der Bytes.
Map<String, Object?> fileToJson(String? name, String? mime, Uint8List bytes) =>
    {
      'name': ?name,
      'mime': ?mime,
      'size': bytes.length,
      'data': base64Encode(bytes),
    };
