/// Konstanten: Modell (nur die gewählte ID).
library;

/// `extension type` macht aus einem `String` einen eigenen Typ ohne
/// Laufzeitkosten: Man kann keine beliebige Zeichenkette übergeben, wo eine
/// Konstanten-ID erwartet wird (Dart 3.3+).
extension type const ConstantsModel(String key) {}
