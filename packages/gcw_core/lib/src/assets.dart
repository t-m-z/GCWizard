/// Asset-Port des Kerns (T6, TOOL-019).
///
/// Der Kern weiß nicht, ob Assets aus dem Bundle, dem Dateisystem oder einem
/// Test stammen. Tools bekommen die Quelle über `RunContext.assets`.
library;

abstract interface class AssetSource {
  Future<String> loadString(String path);
}

/// Test-/Vorschauquelle ohne Plattform.
final class InMemoryAssetSource implements AssetSource {
  final Map<String, String> files;
  const InMemoryAssetSource([this.files = const {}]);

  @override
  Future<String> loadString(String path) async {
    final value = files[path];
    if (value == null) throw StateError('asset not found: $path');
    return value;
  }
}
