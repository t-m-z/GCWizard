/// Asset-Port des Kerns (T6, TOOL-019).
///
/// Der Kern weiß nicht, ob Assets aus dem Bundle, dem Dateisystem oder einem
/// Test stammen. Tools bekommen die Quelle über `RunContext.assets`.
library;

import 'dart:typed_data';

abstract interface class AssetSource {
  Future<String> loadString(String path);

  /// Rohdaten, zum Beispiel ein Bild-ZIP. Fehlt die Datei, wirft der Aufruf.
  Future<Uint8List> loadBytes(String path);
}

/// Test-/Vorschauquelle ohne Plattform.
final class InMemoryAssetSource implements AssetSource {
  final Map<String, String> files;
  final Map<String, Uint8List> bytes;
  const InMemoryAssetSource([this.files = const {}, this.bytes = const {}]);

  @override
  Future<String> loadString(String path) async {
    final value = files[path];
    if (value == null) throw StateError('asset not found: $path');
    return value;
  }

  @override
  Future<Uint8List> loadBytes(String path) async {
    final value = bytes[path];
    if (value == null) throw StateError('asset not found: $path');
    return value;
  }
}
